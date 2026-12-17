#!/usr/bin/env sh
set -e
cd "$(dirname "$0")/.."
docker compose ps
curl -fsSI "http://127.0.0.1:23001/" | head -n 1
docker exec molab-uptime-kuma node extra/healthcheck.js