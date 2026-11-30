#!/usr/bin/env bash
#
# verify.sh — Run DRITE's test suite, static analysis, and benchmarks.
#
# Usage:
#   ./scripts/verify.sh [--no-bench] [-h|--help]
#
# Options:
#   --no-bench   Skip Go benchmarks (runs only tests with -race and go vet).
#   -h, --help   Show this help message and exit.
#
# Can be invoked from any directory; it automatically changes to the repo root.

set -euo pipefail

RUN_BENCH=true

for arg in "$@"; do
  case "$arg" in
    --no-bench)
      RUN_BENCH=false
      ;;
    -h|--help)
      sed -n '3,13p' "$0" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *)
      echo "Error: unknown option '$arg'" >&2
      echo "Run '$0 --help' for usage." >&2
      exit 1
      ;;
  esac
done

cd "$(dirname "$0")/.."

echo "==> Running tests with race detector (go test -race ./...)..."
go test -race ./...

echo "==> Running static analysis (go vet ./...)..."
go vet ./...

if [[ "$RUN_BENCH" == true ]]; then
  echo "==> Running benchmarks (go test -run '^$' -bench . -benchmem ./...)..."
  go test -run '^$' -bench . -benchmem ./...
fi

echo "==> All verification checks passed."
