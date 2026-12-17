#!/usr/bin/env sh
set -e
cd "$(dirname "$0")/.."
test -f .env || cp .env.example .env
docker network inspect molab_demo_net >/dev/null
docker network inspect molab_prometheus_net >/dev/null 2>&1 || docker network create molab_prometheus_net
docker compose up -d
docker compose ps
echo "Grafana UI: http://127.0.0.1:23000"