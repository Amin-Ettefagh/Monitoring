$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
$ts = Get-Date -Format "yyyyMMdd-HHmmss"
$dir = Join-Path (Get-Location) "data\backups\$ts"
New-Item -ItemType Directory -Force -Path $dir | Out-Null
docker compose config | Out-File (Join-Path $dir "compose-rendered.yml") -Encoding utf8
Write-Host "Jaeger all-in-one uses in-memory storage; config snapshot: $dir"