$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
if (-not (Test-Path ".env")) {
  Copy-Item ".env.example" ".env"
  Write-Host "Created .env from .env.example — change passwords."
}
# Ensure demo network exists
$nets = docker network ls --format "{{.Name}}"
if ($nets -notcontains "molab_demo_net") {
  throw "Network molab_demo_net not found. Start shared-demo-app first."
}
docker compose up -d
docker compose ps
Write-Host "Web UI: http://127.0.0.1:28080"
