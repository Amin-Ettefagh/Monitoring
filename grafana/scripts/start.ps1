$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
if (-not (Test-Path ".env")) {
  Copy-Item ".env.example" ".env"
  Write-Host "Created .env from .env.example — set GRAFANA_ADMIN_PASSWORD."
}
$nets = docker network ls --format "{{.Name}}"
if ($nets -notcontains "molab_demo_net") {
  throw "Network molab_demo_net not found. Start shared-demo-app first."
}
$promNet = "molab_prometheus_net"
Get-Content ".env" | ForEach-Object {
  if ($_ -match '^\s*PROMETHEUS_NETWORK=(.+)$') { $promNet = $Matches[1].Trim() }
}
if ($nets -notcontains $promNet) {
  Write-Host "Creating $promNet (attach Prometheus stack when ready)."
  docker network create $promNet | Out-Null
}
docker compose up -d
docker compose ps
Write-Host "Grafana UI: http://127.0.0.1:23000"