#!/usr/bin/env sh
set -e
cd "$(dirname "$0")/.."
stamp=$(date +%Y%m%d-%H%M%S)
mkdir -p backups
docker run --rm -v molab_uptime_kuma_data:/data -v "$(pwd)/backups:/backup" alpine:3.21.2 \
  tar czf "/backup/uptime-kuma-data-${stamp}.tgz" -C /data .
echo "Backup: backups/uptime-kuma-data-${stamp}.tgz"