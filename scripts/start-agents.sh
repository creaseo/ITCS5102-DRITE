#!/usr/bin/env bash
#
# start-agents.sh — Start N synthetic DRITE telemetry agents with random CPU (50–95%).
#
# Note: The DRITE server must already be running (e.g. via ./scripts/start-server.sh).
#       Press Ctrl+C to stop all spawned agents cleanly.
#
# Usage:
#   ./scripts/start-agents.sh <count> [name-prefix]
#   ./scripts/start-agents.sh [-h|--help]
#
# Arguments:
#   count        Required positive integer: number of agents to start
#   name-prefix  Optional prefix for agent IDs (default: node -> node-01, node-02, ...)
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

if [[ $# -lt 1 || ! "${1:-}" =~ ^[1-9][0-9]*$ ]]; then
  echo "Error: a positive integer <count> is required." >&2
  echo "Usage: $0 <count> [name-prefix]" >&2
  exit 1
fi

COUNT="$1"
PREFIX="${2:-node}"

cd "$(dirname "$0")/.."

TMP_BIN="$(mktemp "${TMPDIR:-/tmp}/drite-agent.XXXXXX")"
PIDS=()

cleanup() {
  local exit_code=$?
  if [[ ${#PIDS[@]} -gt 0 ]]; then
    echo ""
    echo "==> Stopping ${#PIDS[@]} agent(s)..."
    kill "${PIDS[@]}" 2>/dev/null || true
    wait "${PIDS[@]}" 2>/dev/null || true
  fi
  rm -f "$TMP_BIN"
  exit "$exit_code"
}
trap cleanup INT TERM EXIT

echo "==> Building agent binary once..."
go build -o "$TMP_BIN" ./cmd/agent

echo "==> Starting ${COUNT} agent(s) with random CPU in [50, 95]%..."
for ((i = 1; i <= COUNT; i++)); do
  AGENT_ID="$(printf "%s-%02d" "$PREFIX" "$i")"
  CPU=$((50 + RANDOM % 46))
  "$TMP_BIN" -id "$AGENT_ID" -cpu "$CPU" &
  PID=$!
  PIDS+=("$PID")
  echo "    Started ${AGENT_ID} (CPU=${CPU}%, PID=${PID})"
done

echo "==> All ${COUNT} agent(s) running. Press Ctrl+C to stop."
wait
