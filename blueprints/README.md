# Blueprints

Starting points for new projects: how Steve likes each kind built, and the small
files every one of them needs.

| Blueprint | For | Layers to copy, in order |
|---|---|---|
| [go-server](go-server/blueprint.md) | Web apps, APIs and services. **The default for anything server-like.** | `common`, `go-common`, `go-server` |
| [go-cli](go-cli/blueprint.md) | Command-line tools | `common`, `go-common`, `go-cli` |
| [rust-gui](rust-gui/blueprint.md) | Small desktop programs: launchers, settings tools | `common`, `rust-gui` |
| [cpp-native](cpp-native/blueprint.md) | Games, graphics and audio: C++ written like C | `common`, `cpp-native` |

## Starting a project (for agents)

1. Read [common/rules.md](common/rules.md) and the blueprint. For Go, read
   [go-common/rules.md](go-common/rules.md) too. What the user says wins over
   all of them.
2. In the new repo, copy each layer's `files/`, in the table's order. `-n` never
   replaces a file that is already there:

   ```sh
   B=~/git/agents/blueprints
   for layer in common go-common go-server; do cp -rn "$B/$layer/files/." .; done
   ```

3. Put the program's name in place of `APPNAME`. Use lower case letters, digits,
   `-` and `_` only:

   ```sh
   grep -rlZ --exclude-dir=.git APPNAME . | xargs -0 sed -i 's/APPNAME/the-name/g'
   ```

4. If it will have releases, copy one workflow, depending on where `origin` is,
   and set its toolchain steps as the blueprint says:
   - GitHub: `common/workflows/github.yml` to `.github/workflows/ci.yml`
   - Gitea: `common/workflows/gitea.yml` to `.gitea/workflows/ci.yml`
5. Write the project's `AGENTS.md`: what it is, then the rules from step 1 that
   apply, **copied in and trimmed**, not linked. The project has to make sense on
   a machine without this repo. Add a `CLAUDE.md` containing only `@AGENTS.md`.
6. Write a short `README.md` (what it does, how to run it) and a `TODO.md`.
7. Delete anything copied that the project won't use, such as `references/` or
   the release files. Run `./check.sh` once there is code.

For an existing project, take only the parts asked for, and read what is already
there first.

## Changing a blueprint

Edit it here. Projects already started keep their own copy, so nothing changes in
them. When a project settles on something better, bring it back here.
