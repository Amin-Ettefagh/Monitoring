$ErrorActionPreference = "Continue"
Set-Location (Split-Path $PSScriptRoot -Parent)
Write-Host "=== compose ps ==="
docker compose ps

Write-Host "=== postgres-exporter /metrics ==="
try {
  $r = Invoke-WebRequest -Uri "http://127.0.0.1:29187/metrics" -UseBasicParsing -TimeoutSec 10
  Write-Host "postgres-exporter status: $($r.StatusCode)"
  if ($r.Content -match "pg_up") { Write-Host "pg_up present" }
} catch {
  Write-Host $_
}

Write-Host "=== redis-exporter /metrics ==="
try {
  $r = Invoke-WebRequest -Uri "http://127.0.0.1:29121/metrics" -UseBasicParsing -TimeoutSec 10
  Write-Host "redis-exporter status: $($r.StatusCode)"
  if ($r.Content -match "redis_up") { Write-Host "redis_up present" }
} catch {
  Write-Host $_
}
