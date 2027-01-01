# go-server

A web app, API or service: one Go binary with its pages inside, SQLite beside it,
deployed with Docker Compose. Read the [common rules](../common/rules.md) and the
[Go rules](../go-common/rules.md) first.

## Shape

```
cmd/APPNAME/           main
internal/config/       config.toml and the environment
internal/store/        SQLite: schema, migrations, every query
internal/web/          routes, handlers, templates/, static/
config.toml            settings, checked in
.env.example           the few things that differ per environment
run.sh                 run it locally
Dockerfile, compose.yaml, redeploy.sh
```

## Pages

- **HTML rendered on the server**, with `html/template`, and one real URL per
  page. Links and the back button work without any effort.
- **Plain JavaScript, only where it's needed**, as native ES modules, one job per
  file. **No React or anything like it, no npm, no TypeScript, no bundler, no
  build step.**
- A real library for a hard job (three.js, a notation renderer) is fine. Vendor
  it in `static/vendor/` with its version and licence, not from a CDN.
- Plain CSS, with colours and type as variables in one file. No CSS framework.
- **Live updates**, if the page needs them: Server-Sent Events that only say
  *what changed*; the page then fetches that piece of HTML again. One way to
  render each thing. Use a websocket only if the browser has a lot to say back.
- `-dev` reads templates and static files from disk, so a refresh shows a change.

## Data

- **SQLite for data, plain files for big things** (audio, images), all under one
  data directory given by `-data`. Backing up is copying that directory.
- Table names are singular: `message`, not `messages`.
- Migrations are a list in `internal/store`, applied in order at startup. Add to
  the end; never edit one that has been released.
- All SQL lives in `internal/store`. Turn on WAL, foreign keys and a busy timeout.

## Server

- `GET /healthz` returns 200 when it is working. Compose uses it.
- Set timeouts on the `http.Server`, and shut down cleanly on SIGTERM.
- Starting up must not need the internet.
- Log with `slog` to stderr. Never log a secret.
- If only Steve uses it, one password and a signed cookie is enough. Don't build
  user accounts until they're needed.

## Config, here

`config.toml` is the same everywhere and is built into the image. Docker Compose
passes `.env`, which holds secrets and the odd per-environment value.
Don't add a variable for what Compose already handles: the published port
(`ports:`) and where the data lives (`volumes:`).

## Deploying

Built from a checkout on the server with `./redeploy.sh`. The data is a bind
mount in `/srv/APPNAME`, so it survives rebuilds. Agents write the files and the
commands; **Steve runs them on the server**.

## CI

The workflows are already set up for Go.
