$ErrorActionPreference = "Continue"
Set-Location (Split-Path $PSScriptRoot -Parent)
Write-Host "=== compose ps ==="
docker compose ps
Write-Host "=== HTTP homepage ==="
try {
  $r = Invoke-WebRequest -Uri "http://127.0.0.1:23001/" -UseBasicParsing -TimeoutSec 15
  Write-Host ("StatusCode={0}" -f $r.StatusCode)
} catch {
  Write-Host $_
}
Write-Host "=== container healthcheck.js ==="
docker exec molab-uptime-kuma node extra/healthcheck.js 2>&1