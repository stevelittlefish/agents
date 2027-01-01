#!/usr/bin/env bash
#
# Format, lint and test. Work that doesn't pass this isn't finished.
# Tests that need real hardware are marked #[ignore], so they don't run here.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

cargo fmt --check
cargo clippy --all-targets -- -D warnings
cargo test

echo "OK"
