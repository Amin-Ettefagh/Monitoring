$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
docker compose ps
docker logs molab-otel-collector --tail 15
Write-Host "Validate config:"
docker exec molab-otel-collector /otelcol-contrib validate --config=/etc/otelcol/config.yaml