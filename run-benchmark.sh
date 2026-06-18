#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
OUT_DIR="$SCRIPT_DIR/results"
mkdir -p "$OUT_DIR"

ITERATIONS=100

measure_cold_start() {
  local name=$1 cmd=$2 port=$3 total=0

  echo "=== $name ($ITERATIONS iterations) ==="
  for i in $(seq 1 "$ITERATIONS"); do
    eval "$cmd &"
    local pid=$!
    local start
    start=$(perl -MTime::HiRes=time -e 'printf "%.6f\n", time')

    local ok=0
    for _ in $(seq 1 200); do
      if curl -sf "http://127.0.0.1:${port}/health" >/dev/null 2>&1; then
        ok=1; break
      fi
      sleep 0.001
    done

    local end
    end=$(perl -MTime::HiRes=time -e 'printf "%.6f\n", time')
    kill "$pid" 2>/dev/null; wait "$pid" 2>/dev/null || true

    if [ "$ok" = "1" ]; then
      local ms
      ms=$(echo "($end - $start) * 1000" | bc)
      total=$(echo "$total + $ms" | bc)
      [ "$((i % 25))" = "0" ] && echo "  $i/$ITERATIONS: ${ms}ms"
    else
      echo "  $i: TIMEOUT"
    fi
    sleep 0.05
  done

  local avg
  avg=$(echo "scale=2; $total / $ITERATIONS" | bc)
  echo "  avg: ${avg}ms"
  echo "$avg" > "$OUT_DIR/${name}.avg.txt"
}

# Build Go
if [ ! -f "$SCRIPT_DIR/go/cold-start-go" ]; then
  echo "Building Go..."
  (cd "$SCRIPT_DIR/go" && go build -o cold-start-go .)
fi

# Build Rust
if [ ! -f "$SCRIPT_DIR/rust/target/release/cold-start-rust" ]; then
  echo "Building Rust (release)..."
  (cd "$SCRIPT_DIR/rust" && cargo build --release)
fi

measure_cold_start "node" "PORT=3001 node $SCRIPT_DIR/node/server.js" 3001
measure_cold_start "bun"  "PORT=3002 bun $SCRIPT_DIR/bun/server.ts" 3002
measure_cold_start "go"   "PORT=3003 $SCRIPT_DIR/go/cold-start-go" 3003
measure_cold_start "rust" "PORT=3004 $SCRIPT_DIR/rust/target/release/cold-start-rust" 3004

echo ""
echo "=== Results ==="
for lang in node bun go rust; do
  echo "$lang: $(cat "$OUT_DIR/$lang.avg.txt")ms avg"
done
