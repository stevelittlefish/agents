# Rules for every project

These add to the global instructions, which cover commit messages, SSH and
`TODO.md`.

## Working

- **Commit straight to `main`, often, and push each time.** No branches or pull
  requests unless asked. Fix mistakes in a follow-up commit.
- **Run `./check.sh` before every commit.** Work that fails it isn't finished.
- **Keep the docs true.** When something changes, update `README.md`, `AGENTS.md`
  and the comments it makes wrong, in the same commit.
- **Write things down in the repo**, in `AGENTS.md` or `docs/`, not in an agent's
  private memory. Record decisions with the date and the reason.
- **Ask questions one at a time, in plain words.** Look for the answer in the
  code or data first.

## Code

- **Plain functions over plain data.** No class hierarchies or design patterns
  for their own sake. No abstraction for something that happens once.
- **Dependencies are a cost.** Standard library first, then a little of our own
  code. Ask before adding one, and list each in `AGENTS.md` with its reason. Do
  use a library for what shouldn't be hand-rolled, such as a database or a
  complicated protocol.
- **Setup stays trivial:** clone, run one script, done. Anything new that is
  needed gets a working default, or the script sets it up.
- Files end with a single newline.

## Configuration

- **Settings go in `config.toml`**, checked in, with a comment on each.
- **Environment variables are only for what differs between environments**: what
  you would have to override in a Docker Compose file. That means secrets, and
  the odd address or limit that isn't the same locally and deployed.
- **Never use them as feature switches or a second settings system.** If there
  are more than a handful, some belong in `config.toml`.
- Read them in one place, the config code. List every one in `.env.example` with
  a comment. `.env` itself is gitignored.
- **Refuse unknown keys** in `config.toml`, so a typo, or a secret put there by
  mistake, stops the program with a clear message.

## References

`references/` holds other repos, cloned **to read, never to build against**: code
to learn from, a service we talk to, an older version of the same idea.

- `references/pull.sh` clones what is missing and updates the rest. The clones
  are gitignored, so a fresh checkout starts empty: run it first.
- To add one, put its URL in `pull.sh` and a row in `references/README.md` saying
  what it is and **what to look at in it**.
- Don't edit, import or link to anything in there. Check a project's licence
  before copying code out of it.
- Search there before guessing how something works.

## Releases

Pushing a `vX.Y.Z` tag makes CI check, build and publish a release, with the
tag's message as its notes. `make_release.sh` is the way to push one:

```sh
./make_release.sh v1.2.0 "What changed"       # asks before pushing
./make_release.sh -y v1.2.0 "What changed"    # asks nothing, for agents
```

- **Only make a release when asked to.**
- `-y` answers yes to the final question. It doesn't wave problems through:
  uncommitted changes, or not being on `main`, stop the release.
- `scripts/build.sh` makes the downloads in `dist/`. CI runs the same script, so
  a build can be tried without releasing.
- **Any other script that asks a question takes `-y` too**, and never waits for
  an answer when there is no terminal.
