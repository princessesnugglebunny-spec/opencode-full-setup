package dev.revx.template.dual

/**
 * Framework-neutral decisions shared by both entrypoints.
 *
 * Keep target resolution and policy here so the modern and legacy adapters
 * cannot drift apart.
 */
object HookPlan {
    const val TARGET_PACKAGE = "com.example.target"
    const val TARGET_ACTIVITY = "com.example.target.MainActivity"
    const val PREFS_GROUP = "settings"

    /** True only for the target package and its main process. */
    fun shouldHook(packageName: String, processName: String): Boolean =
        packageName == TARGET_PACKAGE && processName == TARGET_PACKAGE

    /** Stable log prefix for both frameworks. */
    fun message(stage: String): String = "RevXDual $stage"
}

/** Settings adapter: remote preferences on modern, XSharedPreferences on legacy. */
interface Settings {
    fun enabled(): Boolean
}
