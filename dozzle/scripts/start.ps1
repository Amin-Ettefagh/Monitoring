Set-Location (Split-Path $PSScriptRoot -Parent)
if (-not (Test-Path ".env")) { Copy-Item ".env.example" ".env" }
docker compose up -d
Write-Host "Dozzle: http://127.0.0.1:28089"
