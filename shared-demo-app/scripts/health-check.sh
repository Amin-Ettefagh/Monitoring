#!/usr/bin/env sh
set -eu
cd "$(dirname "$0")/.."
echo "=== compose ps ==="
docker compose ps
echo "=== API health ==="
curl -fsS "http://127.0.0.1:${API_PORT:-28000}/health" | tee /tmp/demo-health.json || true
echo
echo "=== Nginx health ==="
curl -fsS "http://127.0.0.1:${NGINX_PORT:-28081}/health" || true
echo
echo "=== Metrics sample ==="
curl -fsS "http://127.0.0.1:${API_PORT:-28000}/metrics" | head -n 20 || true
