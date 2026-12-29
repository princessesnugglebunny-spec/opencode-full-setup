package dev.revx.template.shell

import kotlin.system.exitProcess

/**
 * Runs in the process Shizuku starts, with shell or root uid.
 *
 * Keep it small: it is the privileged half of the app and anything it does is
 * done with shell/root authority.
 */
class ShellUserService : IShellService.Stub() {
    /** Run the commands with `sh` and capture stdout/stderr separately. */
    override fun exec(
        commands: Array<out String>,
        out: MutableList<String>,
        err: MutableList<String>,
    ): Int {
        val process = ProcessBuilder("sh").redirectErrorStream(false).start()
        process.outputStream.bufferedWriter().use { writer ->
            commands.forEach { writer.write(it); writer.newLine() }
            writer.write("exit\n")
        }
        val stdout = Thread {
            process.inputStream.bufferedReader().forEachLine { out.add(it) }
        }.apply { start() }
        process.errorStream.bufferedReader().forEachLine { err.add(it) }
        stdout.join()
        return process.waitFor()
    }

    /** Called by Shizuku on unbind; end this privileged process cleanly. */
    override fun destroy() {
        exitProcess(0)
    }
}
