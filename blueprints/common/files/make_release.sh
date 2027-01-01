#!/usr/bin/env bash
#
# Make a release of APPNAME.
# Usage: ./make_release.sh [-y] <version> <message>
# Example: ./make_release.sh v0.1.0 "First release"
#
# Checks the code, tags the current commit, and pushes it with the tag. CI then
# builds the downloads and publishes them as a release, with the message as its
# notes. To build without releasing: scripts/build.sh
#
# -y asks nothing. Anything that would have been a "continue anyway?" then stops
# the release instead.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

# The project's web page, for the links at the end. Worked out for GitHub; set it
# here for Gitea, whose web address may not match the remote.
WEB_URL=""

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

error() {
  echo -e "${RED}Error: $1${NC}" >&2
  exit 1
}

ASSUME_YES=false
ARGS=()
for arg in "$@"; do
  case "$arg" in
    -y|--yes) ASSUME_YES=true ;;
    *) ARGS+=("$arg") ;;
  esac
done

ask() {
  local reply
  [ -t 0 ] || error "there is no terminal to ask on: use -y"
  read -p "$1 (y/N): " -r reply
  [[ $reply =~ ^[Yy]$ ]] || { echo "Aborted."; exit 1; }
}

warn() {
  echo -e "${YELLOW}Warning: $1${NC}"
  if $ASSUME_YES; then error "not continuing with -y"; fi
  ask "Continue anyway?"
}

git fetch --quiet --tags origin || error "could not fetch from origin"
LATEST=$(git tag -l 'v*' | sort -V | tail -1)

if [ ${#ARGS[@]} -ne 2 ]; then
  echo "Usage: $0 [-y] <version> <message>"
  echo "Latest release: ${LATEST:-none yet}"
  echo "Example: $0 v0.1.0 \"First release\""
  exit 1
fi
VERSION=${ARGS[0]}
MESSAGE=${ARGS[1]}

[[ $VERSION =~ ^v[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$ ]] ||
  error "the version must look like v1.2.3 or v1.2.3-rc1"
[ -n "$MESSAGE" ] || error "the message is empty"
if git rev-parse -q --verify "refs/tags/$VERSION" >/dev/null; then
  error "$VERSION already exists (latest is $LATEST)"
fi

# Rust keeps the version in a file as well, and the two must agree.
if [ -f Cargo.toml ]; then
  CARGO_VERSION=$(sed -n 's/^version = "\(.*\)"$/\1/p' Cargo.toml | head -1)
  [ "${VERSION#v}" = "$CARGO_VERSION" ] ||
    error "Cargo.toml says $CARGO_VERSION. Change it, run cargo build, commit both files, then try again"
fi

BRANCH=$(git branch --show-current)
[ -n "$BRANCH" ] || error "you are not on a branch"
if [ "$BRANCH" != main ]; then
  warn "you are on '$BRANCH', not 'main'"
fi
if [ -n "$(git status --porcelain)" ]; then
  git status --short
  warn "you have uncommitted changes, and they won't be in the release"
fi

echo "Checking the code..."
./check.sh

echo ""
echo -e "${GREEN}=== Release ===${NC}"
echo "Version:  $VERSION (latest is ${LATEST:-none yet})"
echo "Message:  $MESSAGE"
echo "Commit:   $(git log -1 --format='%h %s')"
UNPUSHED=$(git rev-list --count "origin/$BRANCH..HEAD" 2>/dev/null || echo all)
if [ "$UNPUSHED" != 0 ]; then
  echo "Pushes:   $UNPUSHED unpushed commits on $BRANCH, along with the tag"
fi
echo ""
if ! $ASSUME_YES; then ask "Create and push this release?"; fi

git tag -a "$VERSION" -m "$MESSAGE"
# Both or neither.
if ! git push --atomic origin "HEAD:refs/heads/$BRANCH" "refs/tags/$VERSION"; then
  git tag -d "$VERSION" >/dev/null
  error "the push failed, so nothing was released"
fi

if [ -z "$WEB_URL" ]; then
  WEB_URL=$(git remote get-url origin |
    sed -nE 's#^(git@github\.com:|ssh://git@github\.com/|https://github\.com/)(.+)$#https://github.com/\2#p' |
    sed 's/\.git$//')
fi

echo ""
echo -e "${GREEN}Pushed $VERSION. CI is building it.${NC}"
if [ -n "$WEB_URL" ]; then
  echo "Progress: $WEB_URL/actions"
  echo "Release:  $WEB_URL/releases/tag/$VERSION"
fi
