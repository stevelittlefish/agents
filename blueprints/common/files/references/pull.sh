#!/usr/bin/env bash
#
# Clone every reference repository, or update the ones already here.
#
# Nothing in this folder is part of APPNAME. These are read, not built against,
# and they are gitignored: a fresh checkout starts empty and this script fills it.
set -uo pipefail

# One per line: "url", or "url|dir" to choose the folder's name. A url with a
# port, like ssh://git@host:2222/me/thing.git, is taken to be a private server,
# and skipped without failing when it can't be reached.
REPOS=(
)

cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1

declare -A REACHABLE
failed=()
skipped=()

# Open a socket with a short timeout, so being on another network costs a few
# seconds and not a hung SSH connection. Each server is only tried once.
reachable() {
  local host="$1" port="$2"
  if [ -z "${REACHABLE[$host:$port]:-}" ]; then
    if timeout 3 bash -c 'exec 3<>"/dev/tcp/$0/$1"' "$host" "$port" 2>/dev/null; then
      REACHABLE[$host:$port]=yes
    else
      REACHABLE[$host:$port]=no
    fi
  fi
  [ "${REACHABLE[$host:$port]}" = yes ]
}

for entry in ${REPOS[@]+"${REPOS[@]}"}; do
  repo="${entry%%|*}"
  dir="${repo##*/}"
  dir="${dir%.git}"
  [[ $entry == *"|"* ]] && dir="${entry##*|}"

  if [[ $repo =~ ^[a-z]+://([^@/]+@)?([^:/]+):([0-9]+)/ ]] &&
    ! reachable "${BASH_REMATCH[2]}" "${BASH_REMATCH[3]}"; then
    echo "==> Skipping $dir: its server can't be reached from here"
    skipped+=("$dir")
    continue
  fi

  if [ ! -d "$dir" ]; then
    echo "==> Cloning $dir"
    git clone --recurse-submodules "$repo" "$dir" || failed+=("$dir (clone)")
    continue
  fi

  # Edits in here are almost always accidental, but they are still someone's
  # work, so say so and leave them alone.
  if [ -n "$(git -C "$dir" status --porcelain)" ]; then
    echo "==> Skipping $dir: it has local changes"
    failed+=("$dir (has local changes, not updated)")
    continue
  fi

  echo "==> Updating $dir"
  if ! git -C "$dir" pull --ff-only; then
    failed+=("$dir (pull)")
  elif ! git -C "$dir" submodule update --init --recursive; then
    failed+=("$dir (submodules)")
  fi
done

echo
if [ ${#skipped[@]} -gt 0 ]; then
  echo "Skipped, server not reachable: ${skipped[*]}"
fi
# Problems are collected and reported here, so that one doesn't hide the rest.
if [ ${#failed[@]} -gt 0 ]; then
  echo "${#failed[@]} problem(s):"
  printf '  - %s\n' "${failed[@]}"
  exit 1
fi
echo "Done: ${#REPOS[@]} reference repositories known."
