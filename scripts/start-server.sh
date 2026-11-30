#!/usr/bin/env bash
#
# start-server.sh — Download dependencies and start the DRITE telemetry server.
#
# Usage:
#   ./scripts/start-server.sh [-h|--help]
#
# Environment variables (all optional):
#   PORT                 HTTP server port, 1-65535 (default: 8080)
#   DRITE_AUTH_TOKEN     Shared bearer credential (default: drite-demo-token)
#   DRITE_CPU_THRESHOLD  Initial CPU alert threshold, >0 and <=100 (default: 90)
#
# Dashboard:
#   Once running, open http://localhost:<PORT> in your browser.
#
# Can be invoked from any directory; it automatically changes to the repo root.

set -euo pipefail

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  sed -n '3,16p' "$0" | sed 's/^# \{0,1\}//'
  exit 0
fi

cd "$(dirname "$0")/.."

echo "Downloading Go module dependencies..."
go mod download

export PORT="${PORT:-8080}"
export DRITE_AUTH_TOKEN="${DRITE_AUTH_TOKEN:-drite-demo-token}"
export DRITE_CPU_THRESHOLD="${DRITE_CPU_THRESHOLD:-90}"

echo "Starting DRITE server on http://localhost:${PORT} (CPU threshold: ${DRITE_CPU_THRESHOLD}%)..."
exec go run ./cmd/drite
