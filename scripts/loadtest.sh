#!/usr/bin/env bash
#
# loadtest.sh — Run the DRITE WebSocket load test against a running server.
#
# Note: The DRITE server must already be running (e.g. via ./scripts/start-server.sh).
#       Exits non-zero if connections fail or expected deliveries are incomplete.
#
# Usage:
#   ./scripts/loadtest.sh [--raw] [agents] [dashboards] [duration] [interval]
#   ./scripts/loadtest.sh [-h|--help]
#
# Options:
#   --raw       Print raw JSON output from cmd/loadtest instead of formatted summary
#
# Arguments (all optional):
#   agents      Number of synthetic agents (default: 10)
#   dashboards  Number of dashboard subscribers (default: 2)
#   duration    Measurement duration, e.g. 10s, 30s (default: 10s)
#   interval    Send interval per agent, e.g. 100ms, 1s (default: 100ms)
#
# Environment variables:
#   DRITE_URL         Server HTTP URL (default: http://localhost:8080)
#   DRITE_AUTH_TOKEN  Bearer token matching the running server (default: drite-demo-token)
#
# Can be invoked from any directory; it automatically changes to the repo root.

set -euo pipefail

RAW_OUTPUT=false
if [[ "${1:-}" == "--raw" ]]; then
  RAW_OUTPUT=true
  shift
fi

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  sed -n '3,24p' "$0" | sed 's/^# \{0,1\}//'
  exit 0
fi

AGENTS="${1:-10}"
DASHBOARDS="${2:-2}"
DURATION="${3:-10s}"
INTERVAL="${4:-100ms}"
SERVER_URL="${DRITE_URL:-http://localhost:8080}"

export DRITE_AUTH_TOKEN="${DRITE_AUTH_TOKEN:-drite-demo-token}"

cd "$(dirname "$0")/.."

echo "==> Starting DRITE load test against ${SERVER_URL}..."
echo "    Agents: ${AGENTS} | Dashboards: ${DASHBOARDS} | Duration: ${DURATION} | Interval: ${INTERVAL}"

if [[ "$RAW_OUTPUT" == true ]]; then
  exec go run ./cmd/loadtest \
    -url "$SERVER_URL" \
    -agents "$AGENTS" \
    -dashboards "$DASHBOARDS" \
    -duration "$DURATION" \
    -interval "$INTERVAL"
fi

OUTPUT="$(go run ./cmd/loadtest \
  -url "$SERVER_URL" \
  -agents "$AGENTS" \
  -dashboards "$DASHBOARDS" \
  -duration "$DURATION" \
  -interval "$INTERVAL")"

if command -v python3 >/dev/null 2>&1; then
  python3 -c '
import json, sys

raw = sys.stdin.read().strip()
try:
    d = json.loads(raw)
except Exception:
    print(raw)
    sys.exit(0)

print("")
print("=== DRITE Load Test Summary ===")
print("  Agents / Dashboards : %s / %s" % (d.get("agents"), d.get("dashboards")))
print("  Elapsed             : %.2f s" % d.get("elapsed_seconds", 0))
print("  Connection Errors   : %s" % d.get("connection_errors"))
print("")
print("  Throughput & Deliveries:")
print("    Sent Metrics      : %s (%.2f msg/s)" % (d.get("sent_metrics"), d.get("sent_per_second", 0)))
print("    Deliveries        : %s / %s (received / expected)" % (d.get("received_deliveries"), d.get("expected_deliveries")))
print("    Latency Samples   : %s (limit: %s)" % (d.get("latency_sample_count"), d.get("latency_sample_limit")))
print("")
print("  Server-to-Subscriber Latency:")
print("    p50               : %.3f ms" % d.get("server_to_subscriber_p50_ms", 0))
print("    p95               : %.3f ms" % d.get("server_to_subscriber_p95_ms", 0))
print("    p99               : %.3f ms" % d.get("server_to_subscriber_p99_ms", 0))
' <<< "$OUTPUT"
else
  echo "$OUTPUT"
fi
