package dev.revx.template.shell

import android.app.Activity
import android.os.Bundle
import android.view.ViewGroup
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import rikka.shizuku.Shizuku

/** Minimal UI: pick a privilege and run `id`. */
class MainActivity : Activity() {
    private lateinit var output: TextView
    private lateinit var selector: PrivilegeSelector

    private val permissionListener =
        Shizuku.OnRequestPermissionResultListener { requestCode, grantResult ->
            if (requestCode == REQUEST_CODE) {
                runOnUiThread { output.text = "Shizuku permission result: $grantResult" }
            }
        }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        RootRunner.init()
        selector = PrivilegeSelector(this)

        val layout = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(64, 64, 64, 64)
        }
        val run = Button(this).apply { text = "Run id" }
        val grant = Button(this).apply { text = "Grant Shizuku" }
        output = TextView(this).apply { text = "ready" }
        run.setOnClickListener { execute("id") }
        grant.setOnClickListener { requestShizuku() }
        layout.addView(run, ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT)
        layout.addView(grant, ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT)
        layout.addView(output, ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT)
        setContentView(layout)
    }

    override fun onStart() {
        super.onStart()
        Shizuku.addRequestPermissionResultListener(permissionListener)
    }

    override fun onStop() {
        super.onStop()
        Shizuku.removeRequestPermissionResultListener(permissionListener)
    }

    /** Explain the current Shizuku state, or ask for the permission. */
    private fun requestShizuku() {
        when {
            !ShizukuRunner.isAvailable() -> output.text = "Shizuku is not running"
            ShizukuRunner.isGranted() -> output.text = "Shizuku already granted"
            Shizuku.shouldShowRequestPermissionRationale() ->
                output.text = "Shizuku permission denied permanently; enable it in the Shizuku app"
            else -> Shizuku.requestPermission(REQUEST_CODE)
        }
    }

    /** Run one command off the main thread and show the chosen privilege. */
    private fun execute(command: String) {
        output.text = "running..."
        Thread {
            val runner = selector.best()
            val result = runner.exec(command)
            val text = "${runner.privilege.label}: exit=${result.code}\n" +
                (result.out + result.err).joinToString("\n")
            runOnUiThread { output.text = text }
        }.start()
    }

    companion object {
        const val REQUEST_CODE = 0x5EED
    }
}
