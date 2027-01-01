#!/usr/bin/env bash
#
# Build APPNAME from this checkout and install it for the current user: the
# program goes in ~/opt/APPNAME, with a link to it in ~/.local/bin.
# Run it again to update.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

DEST="$HOME/opt/APPNAME"
LINK="$HOME/.local/bin/APPNAME"

command -v go >/dev/null || { echo "This needs Go to build: https://go.dev/dl/" >&2; exit 1; }

# Don't replace a program that only happens to have the same name.
if [ -e "$LINK" ] && [ "$(readlink "$LINK")" != "$DEST/APPNAME" ]; then
  echo "Error: $LINK is something else. Move it away, then run this again." >&2
  exit 1
fi

VERSION=$(git describe --tags --always --dirty 2>/dev/null || echo dev)
mkdir -p "$DEST" "$(dirname "$LINK")"

# Build beside the old one and swap, which also works while it is running.
CGO_ENABLED=0 go build -trimpath -ldflags "-s -w -X main.version=$VERSION" \
  -o "$DEST/APPNAME.new" ./cmd/APPNAME
mv -f "$DEST/APPNAME.new" "$DEST/APPNAME"
ln -sfn "$DEST/APPNAME" "$LINK"

echo "Installed $VERSION in $DEST, linked from $LINK"
case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) echo "$HOME/.local/bin is not on your PATH, so add it to run APPNAME by name" ;;
esac
