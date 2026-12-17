$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
if (-not (Test-Path ".env")) { Copy-Item ".env.example" ".env" }
docker compose up -d
docker compose ps
Write-Host "Sentry UI (GlitchTip): http://127.0.0.1:28088"
