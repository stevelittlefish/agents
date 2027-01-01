#!/usr/bin/env bash
#
# Build APPNAME and run it. Extra arguments go to the program.
#   BUILD_TYPE=Debug ./build_and_run.sh
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

BUILD_TYPE="${BUILD_TYPE:-Release}"
BUILD_DIR="build/${BUILD_TYPE,,}"

cmake -S . -B "$BUILD_DIR" -G Ninja -DCMAKE_BUILD_TYPE="$BUILD_TYPE" >/dev/null
cmake --build "$BUILD_DIR"
exec "$BUILD_DIR/APPNAME" "$@"
