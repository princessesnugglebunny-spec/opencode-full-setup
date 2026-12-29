package dev.revx.template.shell;

// Runs inside the Shizuku UserService process (uid 2000 shell, or 0 when
// Shizuku itself runs as root).
interface IShellService {
    // Returns the exit code; stdout/stderr lines are appended to out/err.
    int exec(in String[] commands, out List<String> stdout, out List<String> stderr) = 1;
    void destroy() = 16777114; // reserved transaction code Shizuku calls on unbind
}
