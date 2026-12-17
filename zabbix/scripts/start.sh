#!/usr/bin/env sh
set -eu
cd "$(dirname "$0")/.."
[ -f .env ] || cp .env.example .env
docker network inspect molab_demo_net >/dev/null
docker compose up -d
docker compose ps