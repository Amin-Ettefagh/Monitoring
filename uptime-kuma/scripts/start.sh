#!/usr/bin/env sh
set -e
cd "$(dirname "$0")/.."
test -f .env || cp .env.example .env
docker network inspect molab_demo_net >/dev/null
docker compose up -d
docker compose ps
echo "Uptime Kuma: http://127.0.0.1:23001"