# Games and graphics

On top of the [cpp-native blueprint](blueprint.md).

## Which stack

| Making | Use |
|---|---|
| A prototype, an experiment, a graphics study | **raylib**. A window, meshes and shaders in a few lines, and its GLSL carries over |
| A real game | **SDL3 and our own Vulkan 1.3 renderer**. No engine |
| A small 2D game | **SDL3**, drawing in software or with its renderer |

- SDL3 is vendored and linked statically. Vulkan is loaded with `volk`, and
  memory handled by VMA.
- **Start the renderer from the last one**, not from nothing:
  `~/git/baby_danmaku/src/vkx`. Copy it in; projects don't share code.
- Physics, if it's needed: Jolt, kept inside `physics.cpp` behind a plain
  `physics.h`.

## Rules

- Shaders are separate GLSL files in `shaders/`, compiled to SPIR-V by the build
  (raylib loads them directly).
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
