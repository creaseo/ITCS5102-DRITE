#!/usr/bin/env bash
#
# start-agent.sh — Start a synthetic DRITE telemetry agent.
#
# Note: The DRITE server must already be running (e.g. via ./scripts/start-server.sh).
#       This agent generates synthetic metrics; it does not measure host resources.
#
# Usage:
#   ./scripts/start-agent.sh <agent-name> [cpu]
#   ./scripts/start-agent.sh [-h|--help]
#
# Arguments:
#   agent-name  Required agent identifier (passed to -id)
#   cpu         Optional CPU percentage, -1 for random or 0-100 (default: 90)
#
# Environment variables (optional):
#   DRITE_AUTH_TOKEN  Bearer token matching the running server (default: drite-demo-token)
#
# Can be invoked from any directory; it automatically changes to the repo root.

set -euo pipefail

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  sed -n '3,19p' "$0" | sed 's/^# \{0,1\}//'
  exit 0
fi

if [[ $# -lt 1 || -z "${1:-}" ]]; then
  echo "Error: agent name is required." >&2
  echo "Usage: $0 <agent-name> [cpu]" >&2
  exit 1
fi

AGENT_NAME="$1"
CPU_THRESHOLD="${2:-90}"

cd "$(dirname "$0")/.."

echo "Starting DRITE agent '${AGENT_NAME}' with CPU=${CPU_THRESHOLD}%..."
exec go run ./cmd/agent -id "$AGENT_NAME" -cpu "$CPU_THRESHOLD"
