package dev.revx.template.dual

import android.os.Bundle
import android.util.Log
import io.github.libxposed.api.XposedModule
import io.github.libxposed.api.XposedModuleInterface.ModuleLoadedParam
import io.github.libxposed.api.XposedModuleInterface.PackageReadyParam

/**
 * Modern adapter. Loaded by NPatch/Vector/LSPosed when `targetApiVersion`
 * is at least 101 and this entry is declared in java_init.list.
 */
class ModernEntry : XposedModule() {
    private var processName: String? = null

    override fun onModuleLoaded(param: ModuleLoadedParam) {
        processName = param.processName
    }

    override fun onPackageReady(param: PackageReadyParam) {
        if (!HookPlan.shouldHook(param.packageName, processName ?: param.packageName)) return

        val settings = object : Settings {
            override fun enabled(): Boolean =
                getRemotePreferences(HookPlan.PREFS_GROUP).getBoolean("enabled", true)
        }

        runCatching {
            val activity = param.classLoader.loadClass(HookPlan.TARGET_ACTIVITY)
            val onCreate = activity.getDeclaredMethod("onCreate", Bundle::class.java)
            hook(onCreate).intercept { chain ->
                if (!settings.enabled()) return@intercept chain.proceed()
                log(Log.INFO, TAG, HookPlan.message("modern before"))
                val result = chain.proceed()
                log(Log.INFO, TAG, HookPlan.message("modern after"))
                result
            }
        }.onFailure { log(Log.ERROR, TAG, "modern hook failed", it) }
    }

    companion object {
        const val TAG = "RevXDual"
    }
}
