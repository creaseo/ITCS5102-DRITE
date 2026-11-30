# DRITE Helper Scripts

All scripts in this directory can be run from **any directory** (project root, inside `scripts/`, etc.)—each script automatically resolves the repository root.

Pass `-h` or `--help` to any script to print its usage.

## 1. Start the Server (`start-server.sh`)

Downloads Go module dependencies and starts the DRITE server.

```bash
./scripts/start-server.sh
```

**Environment variables (optional):**

| Variable | Default | Description |
| --- | --- | --- |
| `PORT` | `8080` | HTTP server port |
| `DRITE_AUTH_TOKEN` | `drite-demo-token` | Shared bearer token |
| `DRITE_CPU_THRESHOLD` | `90` | Initial CPU alert threshold (%) |

Open the dashboard at [http://localhost:8080](http://localhost:8080).

## 2. Start a Synthetic Agent (`start-agent.sh`)

Connects a synthetic telemetry agent to the running server.

```bash
./scripts/start-agent.sh <agent-name> [cpu]
```

- `agent-name` (**required**): Agent identifier passed to `-id`.
- `cpu` (optional, default `90`): Fixed CPU percentage passed to `-cpu` (`-1` for random values, or `0`–`100`).

**Examples:**

```bash
./scripts/start-agent.sh node-01       # uses default cpu=90
./scripts/start-agent.sh node-01 95    # custom cpu=95
```

## 2b. Start Multiple Synthetic Agents (`start-agents.sh`)

Builds the agent binary once and launches `count` agents in parallel, each with a random fixed CPU between `50` and `95`%. Press `Ctrl+C` to stop all spawned agents cleanly.

```bash
./scripts/start-agents.sh <count> [name-prefix]
```

- `count` (**required**): Positive integer number of agents to start.
- `name-prefix` (optional, default `node`): Prefix for generated IDs (`node-01`, `node-02`, ...).

**Examples:**

```bash
./scripts/start-agents.sh 5          # starts node-01..node-05 with random CPU 50–95%
./scripts/start-agents.sh 3 worker   # starts worker-01..worker-03
```

## 3. Run Tests, Vet, and Benchmarks (`verify.sh`)

Runs `go test -race ./...`, `go vet ./...`, and `go test -run '^$' -bench . -benchmem ./...`.

```bash
./scripts/verify.sh
./scripts/verify.sh --no-bench   # skip benchmarks for a faster check
```

## 4. Run the Load Test (`loadtest.sh`)

Runs `go run ./cmd/loadtest` against a **running** DRITE server (start the server in another terminal first).

```bash
./scripts/loadtest.sh [--raw] [agents] [dashboards] [duration] [interval]
```

**Options:** `--raw` prints the raw JSON output instead of the formatted summary.

**Defaults:** `agents=10`, `dashboards=2`, `duration=10s`, `interval=100ms`.

**Environment variables (optional):**

| Variable | Default | Description |
| --- | --- | --- |
| `DRITE_URL` | `http://localhost:8080` | Target server HTTP URL |
| `DRITE_AUTH_TOKEN` | `drite-demo-token` | Bearer token matching the server |

**Examples:**

```bash
./scripts/loadtest.sh                  # defaults: 10 agents, 2 dashboards, 10s, 100ms
./scripts/loadtest.sh 25 4 15s 50ms    # custom workload
```
