package dev.revx.template.moduleapp

import android.content.Context

/** Local settings owned by the module app. */
class SettingsStore(context: Context) {
    private val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    var enabled: Boolean
        get() = prefs.getBoolean(KEY_ENABLED, true)
        set(value) {
            prefs.edit().putBoolean(KEY_ENABLED, value).apply()
        }

    companion object {
        const val PREFS = "settings"
        const val KEY_ENABLED = "enabled"
    }
}
