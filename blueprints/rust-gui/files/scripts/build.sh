#!/usr/bin/env bash
#
# Build the release download into dist/. CI runs this for a release; run it
# yourself to try the build without making one.
# Usage: scripts/build.sh [version]
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

CARGO_VERSION=$(sed -n 's/^version = "\(.*\)"$/\1/p' Cargo.toml | head -1)
VERSION="${1:-v$CARGO_VERSION}"
if [ "${VERSION#v}" != "$CARGO_VERSION" ]; then
  echo "Error: building $VERSION, but Cargo.toml says $CARGO_VERSION" >&2
  exit 1
fi

cargo build --release --locked

mkdir -p dist
rm -f dist/APPNAME_* dist/checksums.txt
stage=$(mktemp -d)
cp target/release/APPNAME "$stage/"
for f in README.md LICENSE; do
  if [ -f "$f" ]; then cp "$f" "$stage/"; fi
done
tar -C "$stage" --owner=0 --group=0 -czf "dist/APPNAME_${VERSION}_linux_$(uname -m).tar.gz" .
rm -r "$stage"
(cd dist && sha256sum APPNAME_*.tar.gz > checksums.txt)
ls -lh dist
