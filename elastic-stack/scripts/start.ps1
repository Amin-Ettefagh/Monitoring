$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
if (-not (Test-Path ".env")) {
  Copy-Item ".env.example" ".env"
  Write-Host "Created .env from .env.example"
}
$nets = docker network ls --format "{{.Name}}"
if ($nets -notcontains "molab_demo_net") {
  Write-Warning "molab_demo_net not found; core stack works but demo shipper is optional."
}
docker compose up -d
if ($args -contains "-WithShipper") {
  docker compose --profile shipper up -d filebeat
}
docker compose ps
Write-Host "Kibana: http://127.0.0.1:25601"
Write-Host "Elasticsearch: http://127.0.0.1:29200"
Write-Host "Logstash TCP JSON: localhost:25000 | Beats: localhost:25044"