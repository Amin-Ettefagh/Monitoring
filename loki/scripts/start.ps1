$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
if (-not (Test-Path ".env")) { Copy-Item ".env.example" ".env" }
$nets = docker network ls --format "{{.Name}}"
if ($nets -notcontains "molab_demo_net") {
  throw "Network molab_demo_net not found. Start shared-demo-app first."
}
docker compose up -d
docker compose ps
$port = (Get-Content .env | Where-Object { $_ -match '^LOKI_HTTP_PORT=' }) -replace 'LOKI_HTTP_PORT=', ''
if (-not $port) { $port = "23100" }
Write-Host "Loki API: http://127.0.0.1:$port/ready"
Write-Host "Query: http://127.0.0.1:$port/loki/api/v1/labels"