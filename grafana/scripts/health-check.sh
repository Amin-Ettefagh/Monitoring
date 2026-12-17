#!/usr/bin/env sh
set -e
cd "$(dirname "$0")/.."
docker compose ps
curl -fsS "http://127.0.0.1:23000/api/health"
echo