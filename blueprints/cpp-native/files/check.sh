#!/usr/bin/env bash
#
# Build with warnings as errors, and run the tests. Opens no window. Work that
# doesn't pass this isn't finished.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

cmake -S . -B build/check -G Ninja -DCMAKE_BUILD_TYPE=Debug \
  -DCMAKE_COMPILE_WARNING_AS_ERROR=ON >/dev/null
cmake --build build/check
ctest --test-dir build/check --output-on-failure

echo "OK"
