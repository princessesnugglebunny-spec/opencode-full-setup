package dev.revx.template.shell

/** Privilege level a command runner operates at, ordered from weakest to strongest. */
enum class Privilege(val rank: Int, val label: String) {
    APP(0, "app"),
    SHIZUKU(1, "shizuku"),
    ROOT(2, "root"),
}

/** Exit code plus captured output from one shell invocation. */
data class ShellResult(val code: Int, val out: List<String>, val err: List<String>) {
    /** True when the command exited successfully. */
    val ok: Boolean get() = code == 0
}

/** One way to run shell commands, at a known privilege level. */
interface CommandRunner {
    /** The privilege this runner executes with. */
    val privilege: Privilege

    /** Run the commands as one shell script and return the captured result. */
    fun exec(vararg commands: String): ShellResult
}
