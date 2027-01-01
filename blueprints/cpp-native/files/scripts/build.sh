#!/usr/bin/env bash
#
# Build the release download into dist/. CI runs this for a release; run it
# yourself to try the build without making one.
# Usage: scripts/build.sh [version]
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

VERSION="${1:-$(git describe --tags --always --dirty 2>/dev/null || echo dev)}"

cmake -S . -B build/dist -G Ninja -DCMAKE_BUILD_TYPE=Release -DAPP_VERSION="$VERSION"
cmake --build build/dist

mkdir -p dist
rm -f dist/APPNAME_* dist/checksums.txt
stage=$(mktemp -d)
cp build/dist/APPNAME "$stage/"
strip "$stage/APPNAME"
# Whatever the program loads while running has to go in the download too.
for f in README.md LICENSE assets; do
  if [ -e "$f" ]; then cp -r "$f" "$stage/"; fi
done
tar -C "$stage" --owner=0 --group=0 -czf "dist/APPNAME_${VERSION}_linux_$(uname -m).tar.gz" .
rm -r "$stage"
(cd dist && sha256sum APPNAME_*.tar.gz > checksums.txt)
ls -lh dist
