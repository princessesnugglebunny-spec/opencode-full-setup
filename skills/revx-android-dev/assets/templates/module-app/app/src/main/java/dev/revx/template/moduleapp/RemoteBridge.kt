package dev.revx.template.moduleapp

import io.github.libxposed.service.XposedService
import io.github.libxposed.service.XposedServiceHelper

/**
 * Bridge from the module app to the Xposed framework's remote preferences.
 *
 * The service binder is delivered by the framework; registration must happen
 * once, before the UI needs the status.
 */
object RemoteBridge : XposedServiceHelper.OnServiceListener {
    @Volatile
    private var service: XposedService? = null

    @Volatile
    var status: String = "not connected"
        private set

    private var started = false

    fun start() {
        if (started) return
        started = true
        XposedServiceHelper.registerListener(this)
    }

    override fun onServiceBind(service: XposedService) {
        this.service = service
        status = "connected to ${service.frameworkName} ${service.frameworkVersion}"
    }

    override fun onServiceDied(service: XposedService) {
        if (this.service === service) this.service = null
        status = "service died"
    }

    /** Push one setting to the hooked process; false when no framework is bound. */
    fun push(key: String, value: Boolean): Boolean {
        val bound = service ?: return false
        return runCatching {
            bound.getRemotePreferences(SettingsStore.PREFS)
                .edit()
                .putBoolean(key, value)
                .commit()
        }.getOrDefault(false)
    }
}
