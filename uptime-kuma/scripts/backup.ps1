$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$outDir = Join-Path (Get-Location) "backups"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null
$archive = Join-Path $outDir "uptime-kuma-data-$stamp.tgz"
docker run --rm -v molab_uptime_kuma_data:/data -v "${outDir}:/backup" alpine:3.21.2 tar czf "/backup/uptime-kuma-data-$stamp.tgz" -C /data .
Write-Host "Backup: $archive"