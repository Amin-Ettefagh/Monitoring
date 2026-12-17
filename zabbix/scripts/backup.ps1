$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$outDir = Join-Path (Get-Location) "backups"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null
$dest = Join-Path $outDir "zabbix-pg-$stamp.sql"
docker compose exec -T zabbix-postgres pg_dump -U zabbix zabbix | Set-Content -Path $dest -Encoding utf8
Write-Host "Backup: $dest"
