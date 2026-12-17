$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
$nets = docker network ls --format "{{.Name}}"
if ($nets -notcontains "molab_demo_net") { throw "Start shared-demo-app first (molab_demo_net missing)" }
docker compose up -d
docker compose ps
Write-Host "Prometheus: http://127.0.0.1:29090"
Write-Host "Alertmanager: http://127.0.0.1:29093"
Write-Host "cAdvisor: http://127.0.0.1:28082"
Write-Host "Blackbox: http://127.0.0.1:29115"
