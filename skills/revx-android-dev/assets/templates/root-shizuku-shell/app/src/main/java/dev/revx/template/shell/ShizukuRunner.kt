package dev.revx.template.shell

import android.content.ComponentName
import android.content.Context
import android.content.ServiceConnection
import android.content.pm.PackageManager
import android.os.IBinder
import rikka.shizuku.Shizuku
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit

/**
 * Shizuku runner using a UserService: the service process runs with shell uid
 * (2000) or root uid (0) when Shizuku itself runs as root.
 *
 * Requires the ShizukuProvider in the manifest and the user's permission grant.
 * Never call [exec] on the main thread: [connect] waits for a Binder callback.
 */
class ShizukuRunner(private val context: Context) : CommandRunner {
    @Volatile
    private var service: IShellService? = null

    @Volatile
    private var connection: ServiceConnection? = null

    override val privilege: Privilege
        get() = if (Shizuku.getUid() == 0) Privilege.ROOT else Privilege.SHIZUKU

    private val args: Shizuku.UserServiceArgs by lazy {
        Shizuku.UserServiceArgs(ComponentName(context, ShellUserService::class.java))
            .daemon(false)
            .processNameSuffix("shell")
            .tag("revx-shell")
            .version(1)
    }

    /** Bind the UserService, waiting up to [timeoutMs] for it to connect. */
    fun connect(timeoutMs: Long = 5_000): Boolean {
        service?.let { if (it.asBinder().pingBinder()) return true }
        if (!isGranted()) return false
        val latch = CountDownLatch(1)
        val conn = object : ServiceConnection {
            override fun onServiceConnected(name: ComponentName?, binder: IBinder?) {
                if (binder != null && binder.pingBinder()) {
                    service = IShellService.Stub.asInterface(binder)
                }
                latch.countDown()
            }

            override fun onServiceDisconnected(name: ComponentName?) {
                service = null
            }
        }
        connection = conn
        Shizuku.bindUserService(args, conn)
        if (!latch.await(timeoutMs, TimeUnit.MILLISECONDS)) return false
        return service != null
    }

    /** Unbind the UserService and drop the cached binder. */
    fun disconnect() {
        connection?.let { runCatching { Shizuku.unbindUserService(args, it, true) } }
        connection = null
        service = null
    }

    /** Run through the bound service, connecting on demand. */
    override fun exec(vararg commands: String): ShellResult {
        val connected = service ?: run {
            connect()
            service
        }
        val bound = connected
            ?: return ShellResult(-1, emptyList(), listOf("shizuku user service unavailable"))
        val out = mutableListOf<String>()
        val err = mutableListOf<String>()
        val code = bound.exec(arrayOf(*commands), out, err)
        return ShellResult(code, out, err)
    }

    companion object {
        /** True when the Shizuku server is reachable. */
        fun isAvailable(): Boolean = runCatching { Shizuku.pingBinder() }.getOrDefault(false)

        /** True when the app already holds the Shizuku permission. */
        fun isGranted(): Boolean = isAvailable() && !Shizuku.isPreV11() &&
            Shizuku.checkSelfPermission() == PackageManager.PERMISSION_GRANTED
    }
}
