#!/usr/bin/env sh
set -eu
cd "$(dirname "$0")/.."
docker compose ps
curl -fsS http://127.0.0.1:28080/ >/dev/null && echo WEB_OK
docker exec molab-zabbix-agent zabbix_agent2 -t agent.ping || true