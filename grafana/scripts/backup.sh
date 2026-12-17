#!/usr/bin/env sh
set -e
cd "$(dirname "$0")/.."
stamp=$(date +%Y%m%d-%H%M%S)
mkdir -p backups
docker run --rm -v molab_grafana_data:/data -v "$(pwd)/backups:/backup" alpine:3.21.2 \
  tar czf "/backup/grafana-data-${stamp}.tgz" -C /data .
echo "Backup: backups/grafana-data-${stamp}.tgz"