#!/usr/bin/env bash
#
# Build the release downloads into dist/. CI runs this for a release; run it
# yourself to try the builds without making one.
# Usage: scripts/build.sh [version]
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

VERSION="${1:-$(git describe --tags --always --dirty 2>/dev/null || echo dev)}"

mkdir -p dist
rm -f dist/APPNAME_* dist/checksums.txt
for arch in amd64 arm64; do
  name="APPNAME_${VERSION}_linux_${arch}"
  stage=$(mktemp -d)
  CGO_ENABLED=0 GOOS=linux GOARCH=$arch go build -trimpath \
    -ldflags "-s -w -X main.version=$VERSION" -o "$stage/APPNAME" ./cmd/APPNAME
  for f in README.md LICENSE config.toml; do
    if [ -f "$f" ]; then cp "$f" "$stage/"; fi
  done
  tar -C "$stage" --owner=0 --group=0 -czf "dist/$name.tar.gz" .
  rm -r "$stage"
done
(cd dist && sha256sum APPNAME_*.tar.gz > checksums.txt)
ls -lh dist
