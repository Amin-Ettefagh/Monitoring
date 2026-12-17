$ErrorActionPreference = "Continue"
Set-Location (Split-Path $PSScriptRoot -Parent)
docker compose ps
try {
  docker exec molab-influxdb influx ping
} catch { Write-Host $_ }
try {
  Invoke-RestMethod -Uri "http://127.0.0.1:8086/health" -TimeoutSec 10 | ConvertTo-Json
} catch { Write-Host $_ }