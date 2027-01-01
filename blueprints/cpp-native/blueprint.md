# cpp-native

Games, graphics and audio: **C++ written like C**. Read the
[common rules](../common/rules.md) first, then the part that applies:

- [games.md](games.md): games and graphics experiments
- [audio.md](audio.md): plugins, synths, anything with an audio thread

## The language

C++20, used as a slightly nicer C. **If C++ has a feature and Odin has an
equivalent, it's allowed.** These are strong defaults, not dogma: break one for a
good reason, and say why in a comment.

**Use:** plain structs and free functions, `enum`, designated initialisers,
function overloading, templates for simple containers, operators on maths types.

**Don't use:** classes with behaviour, member functions, inheritance, virtual
functions, constructors or destructors that do work, RAII, exceptions, RTTI, STL
containers, smart pointers, other operator overloading, or macros that fake
missing language features (such as `defer`).

**Libraries are different.** Use whatever a library's API needs, but keep it in
one `.cpp` behind a small C-style header, so its classes don't spread. If it needs
exceptions or RTTI, turn them on for that file alone.

## Memory

- **Arenas, not RAII.** Allocate into one; free by resetting the whole thing.
- Usually two: one for the whole run, and a scratch one reset every frame.
- `src/mem.h` has the arena, `Array` and `Slice`. It is ours: change it to suit.
- Allocations are zeroed, so make zero a sensible starting value.

## Code

- **Roll our own for simple things**: containers, file readers, widgets. A library
  for what is truly hard, such as physics or codecs. Ask first.
- Vendor libraries in `third_party/`, at a known version, with their licence. A
  fresh clone should build without hunting for anything.
- Linux first. Keep what touches the OS in a thin layer, so that Windows stays
  possible.
- A library meant to be shared, or a big program, puts a short prefix on its
  public names (`dw_`, `mb_`).
- **Seeded randomness only**, with a separate stream for each thing that uses it.
  Never `rand()` or the clock.

## Building

- CMake, kept flat and simple, behind **`./build_and_run.sh`**, which is all
  anyone needs to type. Arguments go to the program.
- **One translation unit:** `main.cpp` includes the other `.cpp` files, apart from
  third-party code. Builds are fast, and there are few headers to keep in step.
  A big program can list its files in `CMakeLists.txt` instead.
- **Agents build with `./check.sh`.** `build_and_run.sh` opens a window on the
  user's desktop.

## Checking

- `src/tests.cpp`, if it exists, is a plain program that returns non-zero when
  something is wrong. No test framework. Keep the logic apart from the window and
  the sound, so it can be tested without either.
- Never take the keyboard, mouse or speakers without asking: run windows on a
  private display (`xvfb-run`), and capture only our own window.
- Stop a test run by its process ID, never by name: the user may have the
  program open.

## CI

Use these toolchain steps in both jobs of the workflow, in place of the Go ones,
and add the packages that the project needs:

```yaml
      - name: Install the build tools
        run: |
          SUDO=; [ "$(id -u)" = 0 ] || SUDO=sudo
          $SUDO apt-get update -qq
          $SUDO apt-get install -y -qq --no-install-recommends \
            build-essential cmake ninja-build pkg-config
```
