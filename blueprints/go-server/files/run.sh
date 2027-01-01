#!/usr/bin/env bash
#
# Run APPNAME locally: clone, ./run.sh, done.
# Extra arguments go to the server, e.g. ./run.sh -data /tmp/scratch
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

command -v go >/dev/null || { echo "This needs Go: https://go.dev/dl/" >&2; exit 1; }

if [ ! -f .env ]; then
  cp .env.example .env
  chmod 600 .env
  echo "Created .env from .env.example"
fi
set -a
# shellcheck disable=SC1091
. ./.env
set +a

exec go run ./cmd/APPNAME -config config.toml -data data -dev "$@"
