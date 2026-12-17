$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$outDir = Join-Path (Get-Location) "backups"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null
$archive = Join-Path $outDir "prometheus-tsdb-$stamp.tar"
docker run --rm -v molab_prometheus_data:/data:ro -v molab_alertmanager_data:/am:ro -v "${outDir}:/backup" alpine:3.21.2 sh -c "tar -cf /backup/prometheus-tsdb-$stamp.tar -C /data . && tar -rf /backup/prometheus-tsdb-$stamp.tar -C /am ."
Write-Host "Backup: $archive"