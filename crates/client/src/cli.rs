//! Helpers for running a command-line tool tern finds on this Mac, such as
//! `git`, `docker` or `t3`.

use std::path::Path;

/// What a failed command said, from its error output or else its output.
pub fn error_text(stderr: &[u8], stdout: &[u8]) -> String {
    let stderr = String::from_utf8_lossy(stderr);
    let text = if stderr.trim().is_empty() {
        String::from_utf8_lossy(stdout)
    } else {
        stderr
    };
    text.trim().to_owned()
}

/// Whether `path` is a file this user can run.
pub fn is_executable(path: &Path) -> bool {
    use std::os::unix::fs::PermissionsExt as _;
    path.metadata()
        .is_ok_and(|meta| meta.is_file() && meta.permissions().mode() & 0o111 != 0)
}

/// Why a chosen CLI cannot run.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum CheckError {
    Missing,
    NotExecutable,
    /// What running it said.
    Failed(String),
}
