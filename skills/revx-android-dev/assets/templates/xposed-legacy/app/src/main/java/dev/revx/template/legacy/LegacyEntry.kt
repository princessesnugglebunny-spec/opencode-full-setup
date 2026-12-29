package dev.revx.template.legacy

import android.os.Bundle
import de.robv.android.xposed.IXposedHookLoadPackage
import de.robv.android.xposed.XC_MethodHook
import de.robv.android.xposed.XposedBridge
import de.robv.android.xposed.XposedHelpers
import de.robv.android.xposed.callbacks.XC_LoadPackage

/**
 * Legacy XposedBridge entry for the RevXADev template.
 *
 * Uses hookAllMethods so a parameter-list change across Android versions does
 * not break installation. Every failure is logged instead of thrown.
 */
class LegacyEntry : IXposedHookLoadPackage {
    override fun handleLoadPackage(lpparam: XC_LoadPackage.LoadPackageParam) {
        if (lpparam.packageName != TARGET || lpparam.processName != TARGET) return
        runCatching {
            val activity = XposedHelpers.findClass(TARGET_ACTIVITY, lpparam.classLoader)
            XposedBridge.hookAllMethods(activity, "onCreate", object : XC_MethodHook() {
                override fun beforeHookedMethod(param: MethodHookParam) {
                    if (param.args.firstOrNull() is Bundle) {
                        XposedBridge.log("$TAG onCreate before")
                    }
                }

                override fun afterHookedMethod(param: MethodHookParam) {
                    XposedBridge.log("$TAG onCreate after")
                }
            })
        }.onFailure { XposedBridge.log("$TAG hook failed: $it") }
    }

    companion object {
        const val TAG = "RevXLegacy"
        const val TARGET = "com.example.target"
        const val TARGET_ACTIVITY = "com.example.target.MainActivity"
    }
}
