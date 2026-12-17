$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$out = Join-Path (Get-Location) "backups"
New-Item -ItemType Directory -Force -Path $out | Out-Null
$dest = Join-Path $out "demo-pg-$stamp.sql"
docker compose exec -T postgres pg_dump -U $env:POSTGRES_USER $env:POSTGRES_DB | Set-Content -Path $dest -Encoding utf8
Write-Host "Backup written to $dest"
