$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
Invoke-RestMethod -Uri "http://127.0.0.1:16686/" -TimeoutSec 10 | Out-Null
$svc = Invoke-RestMethod -Uri "http://127.0.0.1:16686/api/services" -TimeoutSec 10
Write-Host "services: $($svc.data -join ', ')"
docker compose ps