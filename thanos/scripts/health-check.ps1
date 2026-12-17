$ErrorActionPreference = "Continue"
Set-Location (Split-Path $PSScriptRoot -Parent)

$composeFile = if (Test-Path "docker-compose.lab.yml") { "docker-compose.lab.yml" } else { "docker-compose.yml" }
Write-Host "=== compose ps ($composeFile) ==="
docker compose -f $composeFile ps

$checks = @(
  @{ Name = "Thanos Query"; Url = "http://127.0.0.1:29091/-/healthy" },
  @{ Name = "Thanos Sidecar HTTP"; Url = "http://127.0.0.1:29095/-/healthy" }
)

foreach ($c in $checks) {
  Write-Host "=== $($c.Name) ==="
  try {
    $r = Invoke-WebRequest -Uri $c.Url -UseBasicParsing -TimeoutSec 15
    Write-Host "HTTP $($r.StatusCode)"
  } catch {
    Write-Host $_
  }
}

Write-Host "=== PromQL via Thanos Query (up) ==="
try {
  $q = Invoke-RestMethod -Uri "http://127.0.0.1:29091/api/v1/query?query=up" -TimeoutSec 20
  $n = @($q.data.result).Count
  Write-Host "series count: $n"
} catch {
  Write-Host $_
}

Write-Host "=== stores ==="
try {
  (Invoke-WebRequest "http://127.0.0.1:29091/api/v1/stores" -UseBasicParsing -TimeoutSec 15).Content
} catch {
  Write-Host $_
}
