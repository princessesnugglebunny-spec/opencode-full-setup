package dev.revx.template.shell

import android.content.Context

/**
 * Picks the least-privileged runner that is actually available.
 *
 * Root is preferred only when already granted; Shizuku next; the app itself
 * otherwise.
 */
class PrivilegeSelector(context: Context) {
    private val shizuku = ShizukuRunner(context)

    /** Best available runner for the current device state. */
    fun best(): CommandRunner = when {
        RootRunner.granted() -> RootRunner
        ShizukuRunner.isGranted() -> shizuku
        else -> AppRunner
    }

    /** The Shizuku runner, exposed so the UI can request permission. */
    fun shizukuRunner(): ShizukuRunner = shizuku
}
