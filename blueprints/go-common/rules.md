# Go rules

For [go-server](../go-server/blueprint.md) and [go-cli](../go-cli/blueprint.md),
on top of the [common rules](../common/rules.md).

- **Current Go, one module.** `go run ./cmd/APPNAME` on a fresh clone just works.
- **Standard library first:** `net/http` and its router, `html/template`,
  `log/slog`, `flag`, `embed`, `testing`. No web frameworks, ORMs, CLI frameworks
  or assertion libraries.
- **Agreed dependencies**, when needed:
  - `github.com/BurntSushi/toml` for config
  - `modernc.org/sqlite` for SQLite. It is pure Go. Don't use `mattn/go-sqlite3`.

  Anything else needs a reason, and asking first.
- **No cgo.** `CGO_ENABLED=0` gives one static binary that runs anywhere.
- **Everything the program needs is inside the binary**, with `embed`.

## Layout

```
cmd/APPNAME/main.go    flags, config, wiring, and nothing else
internal/<thing>/      one package per job, named for what it does
scripts/build.sh       the release downloads
check.sh               gofmt, vet, tests
```

- No `pkg/`, `utils`, `helpers` or `models`. Put a type beside the code that uses
  it.
- A package that has a rule worth knowing says so in its package comment.
- The parts that decide things take data and return data. Files, network and
  database stay at the edges, which keeps the tests simple.

## Style

- Structs and functions. An interface only when there are two real
  implementations, declared where it is used.
- Wrap errors with what was being done: `fmt.Errorf("reading %s: %w", path, err)`.
  No `panic` for things that can happen.
- **Empty is not zero.** "Not given" is a nil pointer, never `0` or `-1`.
- Every goroutine has a way to stop, through a `context.Context`.
- Table tests with the standard library. Tests that need a real service, a GPU or
  money go behind a build tag (`//go:build live`), so `check.sh` never runs them.

## Config

`internal/config` is the only code that reads settings or the environment. It
starts from defaults, reads `config.toml`, refuses unknown keys, takes the few
environment variables, then checks the result:

```go
md, err := toml.DecodeFile(path, cfg)
if err != nil {
	return nil, fmt.Errorf("reading %s: %w", path, err)
}
if extra := md.Undecoded(); len(extra) > 0 {
	return nil, fmt.Errorf("%s: unknown settings: %v (secrets go in .env, not here)", path, extra)
}
cfg.Server.Password = getenv("APPNAME_PASSWORD") // the field is tagged toml:"-"
```

Pass `getenv` in as a function, so tests don't touch the real environment.

## Version

`var version = "dev"` in `main`, set from the tag by `scripts/build.sh`.
