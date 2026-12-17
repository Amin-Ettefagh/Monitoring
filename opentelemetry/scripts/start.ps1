$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
if (-not (Test-Path ".env")) { Copy-Item ".env.example" ".env" }
if ((docker network ls --format "{{.Name}}") -notcontains "molab_demo_net") {
  throw "Network molab_demo_net not found. Start shared-demo-app first."
}
$jaeger = docker ps --format "{{.Names}}" | Where-Object { $_ -eq "molab-jaeger" }
if (-not $jaeger) {
  Write-Warning "molab-jaeger is not running; collector will start but Jaeger export may fail until Jaeger is up."
}
docker compose up -d
docker compose ps
Write-Host "OTLP gRPC: 127.0.0.1:4317 | HTTP: 127.0.0.1:4318"