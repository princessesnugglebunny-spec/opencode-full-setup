package dev.revx.template.shell

/** Baseline runner: executes as the app uid with no elevated privilege. */
object AppRunner : CommandRunner {
    override val privilege = Privilege.APP

    /** Run the commands with `sh`, merging stderr into stdout to avoid pipe deadlocks. */
    override fun exec(vararg commands: String): ShellResult {
        val process = ProcessBuilder("sh", "-c", commands.joinToString("\n"))
            .redirectErrorStream(true)
            .start()
        val lines = process.inputStream.bufferedReader().readLines()
        return ShellResult(process.waitFor(), lines, emptyList())
    }
}
