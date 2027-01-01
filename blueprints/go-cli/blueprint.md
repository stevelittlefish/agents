# go-cli

A command-line tool: one static Go binary, used by people, scripts and AI agents.
Read the [common rules](../common/rules.md) and the
[Go rules](../go-common/rules.md) first.

## Shape

```
cmd/APPNAME/main.go    subcommands, flags, help text
internal/<thing>/      the work, with no printing and no os.Exit
install.sh             build it and install it for this user
```

A tiny tool can be a single `main.go` in `cmd/APPNAME`. Split it when it hurts.

## Commands

- Plain `flag`, and a `switch` on the first argument for subcommands. No CLI
  framework.
- **Results go to stdout, everything else to stderr.** Output can be piped.
- Exit 0 when it worked, 1 when it failed, 2 when it was called wrongly.
- `APPNAME version` prints the version.
- If something else will read the output, `-json` gives it as JSON with stable
  names.
- Anything that asks a question takes `-y`, and never waits for an answer when
  stdin isn't a terminal.
- Changing a file: write beside it, then rename over it, so a crash never leaves
  half a file.

## Help and errors

**A small local model should be able to use it from the help alone.**

- `APPNAME help` lists every command with a line on each. `APPNAME help COMMAND`
  has an example to copy.
- Plain words, short sentences.
- **Every error says what to type next**: not "invalid argument", but
  `no card "x12". To see them all: todo list`.

AI agents use tools like this through the command line. Don't add an MCP server.

## Config

Many tools need none. If one does, it is the user's own, so it isn't checked in:
`~/.config/APPNAME/config.toml`, optional, with a default for everything. One
variable, `APPNAME_CONFIG`, points it at another file for testing.

## Installing

`./install.sh` builds to `~/opt/APPNAME` and links it from `~/.local/bin`. Run it
again to update.

## CI

The workflows are already set up for Go.
