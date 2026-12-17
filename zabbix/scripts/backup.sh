#!/usr/bin/env sh
set -eu
cd "$(dirname "$0")/.."
stamp=$(date +%Y%m%d-%H%M%S)
mkdir -p backups
docker compose exec -T zabbix-postgres pg_dump -U zabbix zabbix > "backups/zabbix-pg-$stamp.sql"
echo "Backup backups/zabbix-pg-$stamp.sql"