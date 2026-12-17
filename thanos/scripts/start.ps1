$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
if (-not (Test-Path ".env")) { Copy-Item ".env.example" ".env"; Write-Host "Created .env from .env.example" }
$nets = docker network ls --format "{{.Name}}"
if ($nets -notcontains "molab_demo_net") { throw "Network molab_demo_net not found. Start shared-demo-app first." }
$composeFile = "docker-compose.full.yml"
if (-not (Test-Path $composeFile)) { throw "Missing $composeFile" }
docker compose -f $composeFile --env-file .env up -d --remove-orphans
docker compose -f $composeFile --env-file .env ps
Write-Host "Thanos Query: http://127.0.0.1:29094 | Prom: http://127.0.0.1:29095 | MinIO: :29000 / console :29001"