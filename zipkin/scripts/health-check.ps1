$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
$h = Invoke-RestMethod -Uri "http://127.0.0.1:9411/health" -TimeoutSec 10
Write-Host "health: $h"
docker compose ps