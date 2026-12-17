$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
$h = Invoke-RestMethod -Uri "http://127.0.0.1:8428/health" -TimeoutSec 10
Write-Host "health: $h"
$q = Invoke-RestMethod -Uri 'http://127.0.0.1:8428/api/v1/query?query=up' -TimeoutSec 10
Write-Host "up series: $($q.data.result.Count)"
docker compose ps