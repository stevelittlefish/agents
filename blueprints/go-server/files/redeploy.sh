#!/usr/bin/env bash
#
# On the server, from the checkout: pull, rebuild, restart, and follow the logs.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

git pull --ff-only
VERSION=$(git describe --tags --always)
export VERSION
docker compose up -d --build
docker compose logs -f
