# Working on tern

Read [CLAUDE.md](CLAUDE.md) for the repository's architecture, upstream porting rules, test data, and Git workflow. The [crate guide](docs/crates.md) describes which crate owns each feature.

## Linux desktop development

See the [README](README.md) for Linux and macOS launch instructions. [CI](.github/workflows/ci.yml) runs Clippy, workspace tests and an Xvfb window check on Ubuntu, and builds both binaries on macOS. Check desktop behavior in a graphical session and record which display backend you exercised.

Build the client with `cargo build --locked -p tern`. Build `tern-server` alongside it when testing the desktop app's local proxy. The server's `--own` mode exercises a separate development path described in the [server guide](docs/server.md).

For a first launch, run the built client with a temporary `HOME`, a `T3CODE_HOME` inside that temporary directory, and `TERN_KEYCHAIN=off`. On Linux, point `XDG_CONFIG_HOME`, `XDG_DATA_HOME` and `XDG_STATE_HOME` inside the same scratch home or unset them for the defaults. Clear inherited `TERN_SERVER` and `TERN_TOKEN` for this launch. Keep the graphical session environment so the window can reach the compositor. Pair with a scratch server and reuse the same temporary directories when checking reconnection. The client keeps server addresses in `server.json` and uses a separate `tokens.json` on Linux. See the [storage implementation](crates/connections/src/saved.rs).

Start with the main window and Korean IME composition in the message field. Then check pairing, reconnection after a restart, and whether Ctrl+C interrupts a command in the integrated terminal. Record the first failing step before changing shared code.
