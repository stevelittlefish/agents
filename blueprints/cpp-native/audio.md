# Audio

On top of the [cpp-native blueprint](blueprint.md).

## The audio thread

- **It never allocates, locks, waits, or reads and writes files.** Everything is
  allocated before it starts.
- Other threads talk to it through lock-free queues, applied at the start of a
  block. The window draws from a snapshot, and never touches live state.
- **Parameters are targets, not jumps.** Smooth them, or they click.
- Keep bad numbers out. One NaN in a filter stays for good, so check what comes
  from the host and what goes back.
- Anything with feedback or resonance gets a safety clip at the output.
- Live and offline use the same processing code.

## Plugins

- **DPF** (DISTRHO Plugin Framework), vendored, building **VST3 and CLAP**. No
  AAX. Subclass its `Plugin` and `UI`, and keep everything below them C-like.
- The window is drawn with NanoVG on OpenGL, with our own widgets.
- **Parameters are frozen once released.** Projects save them by number: never
  reorder, remove or change the meaning of one. New ones go at the end.
- Nothing under the GPL goes in without asking. Record every vendored licence.

## Programs

- ALSA directly, which also works through PipeWire. Our own X11 and OpenGL window.
- Do what Reaper does, when unsure of a convention.

## Checking

- **Say so before running anything that makes a sound.** Render to a file and
  check its peak first.
- Test offline: known input, rendered output, checked for level, silence and NaN.
- Reaper on Linux comes first. Windows and macOS are built by CI.
