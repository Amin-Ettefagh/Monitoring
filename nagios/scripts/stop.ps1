$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
$composeFile = if (Test-Path "docker-compose.lab.yml") { "docker-compose.lab.yml" } else { "docker-compose.yml" }
docker compose -f $composeFile --env-file .env down
Write-Host "molab-nagios stopped."
