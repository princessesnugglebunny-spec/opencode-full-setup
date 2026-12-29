package dev.revx.template.shell

import com.topjohnwu.superuser.Shell

/** Root runner backed by libsu (Magisk, KernelSU, APatch). */
object RootRunner : CommandRunner {
    override val privilege = Privilege.ROOT

    /** Configure libsu once, from `Application.onCreate` or an activity's `onCreate`. */
    fun init(timeoutSec: Long = 10) {
        Shell.setDefaultBuilder(
            Shell.Builder.create()
                .setFlags(Shell.FLAG_MOUNT_MASTER)
                .setTimeout(timeoutSec)
        )
    }

    /** True only when root was already granted; does not show the su prompt. */
    fun granted(): Boolean = Shell.isAppGrantedRoot() == true

    /** Run as root, or return 126 rather than silently running as the app uid. */
    override fun exec(vararg commands: String): ShellResult {
        if (!Shell.getShell().isRoot) {
            return ShellResult(NO_ROOT, emptyList(), listOf("root not available or denied"))
        }
        val result = Shell.cmd(*commands).exec()
        return ShellResult(result.code, result.out, result.err)
    }

    /** Exit code used when no root shell could be obtained. */
    const val NO_ROOT = 126
}
