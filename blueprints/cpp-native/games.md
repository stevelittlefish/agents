# Games and graphics

On top of the [cpp-native blueprint](blueprint.md).

## Stack

- **SDL3 and our own Vulkan 1.3 renderer**, for prototypes and experiments as well
  as real games. No engine or game framework.
- A small 2D game that needs no shaders can use SDL3 alone.
- SDL3 is vendored and linked statically. Vulkan is loaded with `volk`, and
  memory handled by VMA.
- Physics, if it's needed: Jolt, kept inside `physics.cpp` behind a plain
  `physics.h`.

## Starting point

Don't write the Vulkan code from nothing. **Start from an earlier project, but
don't copy it exactly**: take what this game needs, leave out the rest, and change
it freely. Projects don't share code, so nothing has to stay in step.

If the user names a project to start from, use that one. Otherwise:

- `~/git/graphics-studies/demos/rainy-street/02-vulkan` is the usual base. Read
  `docs/engine.md` in that repo first, for the reasons behind it.
- `~/git/baby_danmaku` is a whole game grown from the same code. Look there for
  how things turned out.

Both have the same two layers, and a new game should too:

- `src/vkx/`: a thin layer over raw Vulkan (instance, swap chain, buffers, images,
  pipelines), which knows nothing about the game.
- `src/gfx/`: the drawing on top of it, such as models, text, camera and lights.

These repos are private, and not on GitHub. If one isn't on this machine, ask the
user for it rather than starting without it.

## Rules

- Shaders are separate GLSL files in `shaders/`, compiled to SPIR-V by the build.
- **The game's rules know nothing about drawing.** They run at a fixed step, from
  a seed and inputs, so they can be tested and replayed with no window.
- State is plain data in big structs and arrays. Refer to things by index, not
  pointer.
- **Assets are made by scripts** in the repo (Python, or Blender's own Python), so
  they can be made again. Large files go in Git LFS.

## Trying things

- `--shots` saves pictures from fixed viewpoints, then exits. Agents use it to
  look at their work.
- Flags jump straight to what is being worked on (`--level 2`, `--section reef`).
- Tests are silent: `SDL_AUDIODRIVER=dummy`.

## Ideas

The story, characters, levels and look are the user's. Ask short, open questions
to help find them, and don't pitch your own unless asked. Technical suggestions
are welcome.
