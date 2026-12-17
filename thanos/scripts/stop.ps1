$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
$composeFile = if (Test-Path "docker-compose.lab.yml") { "docker-compose.lab.yml" } else { "docker-compose.yml" }
docker compose -f $composeFile --env-file .env down
# Also tear down optional full stack if present
if (Test-Path "docker-compose.full.yml") { docker compose -f docker-compose.full.yml down --remove-orphans 2>$null }
Write-Host "molab-thanos stopped."
