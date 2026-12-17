$ErrorActionPreference = "Continue"
Set-Location (Split-Path $PSScriptRoot -Parent)
Write-Host "=== compose ps ==="
docker compose ps
Write-Host "=== blackbox /-/healthy ==="
try {
  $h = Invoke-RestMethod -Uri "http://127.0.0.1:29115/-/healthy" -TimeoutSec 10
  Write-Host "healthy: $h"
} catch {
  Write-Host $_
}
Write-Host "=== probe demo nginx via blackbox ==="
$uri = "http://127.0.0.1:29115/probe?module=http_2xx&target=http%3A%2F%2Fmolab-demo-nginx%2Fhealth"
try {
  $m = Invoke-WebRequest -Uri $uri -UseBasicParsing -TimeoutSec 20
  if ($m.Content -match "probe_success 1") { Write-Host "probe_success=1 (nginx)" } else { Write-Host "probe result unclear" }
} catch {
  Write-Host $_
}