#!/usr/bin/env bash
# Build and run the C++ garden debug selection tests (sarthax#60).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
OUT="${1:-/tmp/test_garden_debug_select}"
g++ -std=c++17 -O2 -Wall -Wextra -I"$ROOT" -I"$ROOT/src/map" \
  "$ROOT/tools/tests/garden-debug-guard/test_garden_debug_select.cpp" \
  -o "$OUT"
"$OUT"
