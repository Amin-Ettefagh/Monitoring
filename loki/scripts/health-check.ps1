$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
if (-not (Test-Path ".env")) { Copy-Item ".env.example" ".env" }
$port = ((Get-Content .env | Where-Object { $_ -match '^LOKI_HTTP_PORT=' }) -replace 'LOKI_HTTP_PORT=', '').Trim()
if (-not $port) { $port = "23100" }
$ready = Invoke-RestMethod -Uri "http://127.0.0.1:$port/ready" -TimeoutSec 10
$labels = Invoke-RestMethod -Uri "http://127.0.0.1:$port/loki/api/v1/labels" -TimeoutSec 10
Write-Host "ready: $ready"
Write-Host "label count: $($labels.data.Count)"
docker compose ps