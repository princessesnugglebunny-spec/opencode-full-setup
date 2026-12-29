package dev.revx.template.moduleapp

import android.app.Activity
import android.os.Bundle
import android.view.ViewGroup
import android.widget.LinearLayout
import android.widget.Switch
import android.widget.TextView

/** Minimal settings screen: one toggle, local persistence and a remote push. */
class MainActivity : Activity() {
    private lateinit var store: SettingsStore
    private lateinit var status: TextView
    private lateinit var toggle: Switch

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        store = SettingsStore(this)
        RemoteBridge.start()

        val layout = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(64, 64, 64, 64)
        }
        toggle = Switch(this).apply {
            text = "Hook enabled"
            isChecked = store.enabled
            setOnCheckedChangeListener { _, checked ->
                store.enabled = checked
                val pushed = RemoteBridge.push(SettingsStore.KEY_ENABLED, checked)
                status.text = if (pushed) {
                    "Saved and pushed to the framework"
                } else {
                    "Saved locally; framework service not connected"
                }
            }
        }
        status = TextView(this).apply { text = "Xposed service: ${RemoteBridge.status}" }

        layout.addView(toggle, ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT)
        layout.addView(status, ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT)
        setContentView(layout)
    }

    override fun onResume() {
        super.onResume()
        status.text = "Xposed service: ${RemoteBridge.status}"
    }
}
