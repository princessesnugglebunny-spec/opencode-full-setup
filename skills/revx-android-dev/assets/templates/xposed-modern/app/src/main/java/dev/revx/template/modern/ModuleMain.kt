package dev.revx.template.modern

import android.os.Bundle
import android.util.Log
import io.github.libxposed.api.XposedModule
import io.github.libxposed.api.XposedModuleInterface.PackageReadyParam

/**
 * Modern Xposed entry for the RevXADev template.
 *
 * Hooks the target's launcher activity and logs the call. Replace the target
 * constants with the class and method proved during recon, then keep the
 * guarded installation pattern.
 */
class ModuleMain : XposedModule() {
    override fun onPackageReady(param: PackageReadyParam) {
        if (param.packageName != TARGET_PACKAGE) return
        runCatching { installHooks(param.classLoader) }
            .onFailure { log(Log.ERROR, TAG, "hook installation failed", it) }
    }

    private fun installHooks(classLoader: ClassLoader) {
        val activityClass = classLoader.loadClass(TARGET_ACTIVITY)
        val onCreate = activityClass.getDeclaredMethod("onCreate", Bundle::class.java)

        hook(onCreate).intercept { chain ->
            val prefs = getRemotePreferences(PREFS)
            if (!prefs.getBoolean("enabled", true)) {
                return@intercept chain.proceed()
            }
            log(Log.INFO, TAG, "onCreate before: ${chain.thisObject.javaClass.name}")
            val result = chain.proceed()
            log(Log.INFO, TAG, "onCreate after")
            result
        }
    }

    companion object {
        const val TAG = "RevXModern"
        const val PREFS = "settings"
        const val TARGET_PACKAGE = "com.example.target"
        const val TARGET_ACTIVITY = "com.example.target.MainActivity"
    }
}
