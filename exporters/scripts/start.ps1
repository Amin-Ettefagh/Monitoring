$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
if (-not (Test-Path ".env")) {
  Copy-Item ".env.example" ".env"
  Write-Host "Created .env from .env.example"
}
$nets = docker network ls --format "{{.Name}}"
if ($nets -notcontains "molab_demo_net") {
  throw "Network molab_demo_net not found. Start shared-demo-app first."
}
if ($nets -notcontains "molab_prometheus_net") {
  throw "Network molab_prometheus_net not found. Start prometheus first."
}
docker compose up -d
docker compose ps
Write-Host "Postgres exporter: http://127.0.0.1:29187/metrics"
Write-Host "Redis exporter:    http://127.0.0.1:29121/metrics"
