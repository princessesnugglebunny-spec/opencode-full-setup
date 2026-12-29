package dev.revx.template.dual

import android.os.Bundle
import de.robv.android.xposed.IXposedHookLoadPackage
import de.robv.android.xposed.XC_MethodHook
import de.robv.android.xposed.XSharedPreferences
import de.robv.android.xposed.XposedBridge
import de.robv.android.xposed.XposedHelpers
import de.robv.android.xposed.callbacks.XC_LoadPackage

/**
 * Legacy adapter. Loaded by LSPatch, classic Xposed and the legacy pipeline
 * when assets/xposed_init is present.
 */
class LegacyEntry : IXposedHookLoadPackage {
    override fun handleLoadPackage(lpparam: XC_LoadPackage.LoadPackageParam) {
        if (!HookPlan.shouldHook(lpparam.packageName, lpparam.processName)) return

        val settings = object : Settings {
            private val prefs =
                XSharedPreferences("dev.revx.template.dual", HookPlan.PREFS_GROUP).apply { reload() }

            override fun enabled(): Boolean = prefs.getBoolean("enabled", true)
        }

        runCatching {
            val activity = XposedHelpers.findClass(HookPlan.TARGET_ACTIVITY, lpparam.classLoader)
            XposedBridge.hookAllMethods(activity, "onCreate", object : XC_MethodHook() {
                override fun beforeHookedMethod(param: MethodHookParam) {
                    if (!settings.enabled()) return
                    if (param.args.firstOrNull() is Bundle) {
                        XposedBridge.log(HookPlan.message("legacy before"))
                    }
                }

                override fun afterHookedMethod(param: MethodHookParam) {
                    if (settings.enabled()) XposedBridge.log(HookPlan.message("legacy after"))
                }
            })
        }.onFailure { XposedBridge.log("$TAG legacy hook failed: $it") }
    }

    companion object {
        const val TAG = "RevXDual"
    }
}
