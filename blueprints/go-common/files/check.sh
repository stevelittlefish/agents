#!/usr/bin/env bash
#
# Format, vet and test. Work that doesn't pass this isn't finished.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

# gofmt walks every folder, so pointing it at "." would include the clones in
# references/. go list gives only this module's own packages.
mapfile -t dirs < <(go list -f '{{.Dir}}' ./...)
if [ ${#dirs[@]} -eq 0 ]; then
  echo "No Go packages found" >&2
  exit 1
fi
unformatted=$(gofmt -l "${dirs[@]}")
if [ -n "$unformatted" ]; then
  echo "Not gofmt'd:"
  echo "$unformatted"
  exit 1
fi

go vet ./...
go test ./...

echo "OK"
