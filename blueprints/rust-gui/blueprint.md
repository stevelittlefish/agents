# rust-gui

A small desktop program: a launcher, a settings tool, a window round something
that is a pain in the terminal. One binary, made with
[egui](https://github.com/emilk/egui) through `eframe`. Read the
[common rules](../common/rules.md) first.

If it doesn't need a window, use [go-cli](../go-cli/blueprint.md). If it draws
graphics or makes sound, use [cpp-native](../cpp-native/blueprint.md).

## Shape

```
src/main.rs       the window: state, drawing, handing work to the worker
src/<thing>.rs    the work, knowing nothing about egui
Cargo.toml        the version lives here, and must match the release tag
```

One crate. Split it into a workspace (`core` and `app`) only when something else
needs the core.

## Window

- **eframe with the `glow` (OpenGL) backend**, default features off, with both
  `wayland` and `x11`. That keeps the binary small. No Tauri, Electron, GTK or Qt.
- **Nothing slow in the UI code:** no disk, device or network. A worker thread
  takes jobs from one `mpsc` channel and answers on another, calling
  `ctx.request_repaint()` so the answer is drawn. No async runtime.
- Draw from one plain `App` struct. Buttons set a value or send a job.
- Show errors in the window, in plain words, with what to do about them. Someone
  who starts it from a menu never sees stderr.
- After changing something outside the program, read it back and show what is
  really there.
- It opens ready to use. Good defaults first, settings second.

## Code

- Structs, enums, functions. Traits and generics only when they remove real
  repetition. No macros of our own.
- Errors can be a `String` that reads well to the user. No error-handling crates.
- Don't `unwrap()` anything that can fail outside the program's control.
- `unsafe` only for a system call nothing else offers, in one small function that
  says why it is sound.
- **Crates are dependencies too**, and bring many more with them. `eframe` is
  agreed. `serde`, with `toml` or `serde_json`, is fine when there are files to
  read. Ask about the rest.

## Config

The user's own settings go in `~/.config/APPNAME/config.toml`. The program works
without the file, and writes it when a setting is changed in the window.

## Linux first

Windows builds only if asked for. They cross-compile with mingw.

## CI

Use these toolchain steps in both jobs of the workflow, in place of the Go ones:

```yaml
      - name: Set up Rust
        run: |
          SUDO=; [ "$(id -u)" = 0 ] || SUDO=sudo
          $SUDO apt-get update -qq
          $SUDO apt-get install -y -qq --no-install-recommends \
            build-essential pkg-config libxkbcommon-dev libwayland-dev libgl-dev
          curl -sSf https://sh.rustup.rs |
            sh -s -- -y --profile minimal --component rustfmt,clippy
          echo "$HOME/.cargo/bin" >> "$GITHUB_PATH"
```
