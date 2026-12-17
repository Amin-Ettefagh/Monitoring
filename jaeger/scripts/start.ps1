$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
if (-not (Test-Path ".env")) { Copy-Item ".env.example" ".env" }
if ((docker network ls --format "{{.Name}}") -notcontains "molab_demo_net") {
  throw "Network molab_demo_net not found. Start shared-demo-app first."
}
docker compose build trace-generator
docker compose up -d
docker compose ps
Write-Host "Jaeger UI: http://127.0.0.1:16686"