from pathlib import Path

content = """#!/usr/bin/env sh
set -eu
BASE="${DEMO_BASE_URL:-http://nginx}"
echo "loadgen targeting $BASE"
i=0
while true; do
  i=$((i + 1))
  curl -fsS "$BASE/api/v1/ping" >/dev/null || true
  curl -fsS "$BASE/api/v1/stats" >/dev/null || true
  if [ $((i % 5)) -eq 0 ]; then
    curl -fsS -X POST "$BASE/api/v1/events?kind=load&payload=tick-$i" >/dev/null || true
  fi
  if [ $((i % 20)) -eq 0 ]; then
    curl -fsS "$BASE/api/v1/slow?delay_ms=300" >/dev/null || true
  fi
  if [ $((i % 30)) -eq 0 ]; then
    curl -sS "$BASE/api/v1/error" >/dev/null || true
  fi
  sleep 2
done
"""
path = Path(__file__).with_name("loadgen.sh")
path.write_bytes(content.encode("utf-8").replace(b"\r\n", b"\n"))
print(f"wrote {path}")
