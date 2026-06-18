# Cold Start Race Benchmark 2026

Cold start race: **Node.js vs Bun vs Go vs Rust** — from bare HTTP to production Docker.

## What This Measures

Each runtime's HTTP server is started and killed 100 times. Cold start time = time from process spawn to first successful `/health` response.

## Servers

| Runtime | Port | Implementation |
|---------|------|----------------|
| Node.js | 3001 | Built-in `http` module |
| Bun     | 3002 | `Bun.serve()` |
| Go      | 3003 | `net/http` stdlib |
| Rust    | 3004 | Actix-web (release) |

## Running

```bash
./run-benchmark.sh
```

Results in `results/`.

## Visualization

Feeds a Remotion `bar-race` composition in [prod.garbagedestroyer](https://github.com/prodgarbagedestroyer/prod.garbagedestroyer).
