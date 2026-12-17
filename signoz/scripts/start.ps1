$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
if (-not (Test-Path ".env")) { Copy-Item ".env.example" ".env" }
$nets = docker network ls --format "{{.Name}}"
if ($nets -notcontains "molab_demo_net") {
  throw "Network molab_demo_net not found. Start shared-demo-app first."
}
docker compose up -d
docker compose ps
Write-Host "SigNoz UI: http://127.0.0.1:23301"
Write-Host "OTLP gRPC: 127.0.0.1:24317 | HTTP: 127.0.0.1:24318"