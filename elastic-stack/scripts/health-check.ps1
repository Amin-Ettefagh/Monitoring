$ErrorActionPreference = "Stop"
$es = Invoke-WebRequest -Uri "http://127.0.0.1:29200/_cluster/health" -UseBasicParsing
$kb = Invoke-WebRequest -Uri "http://127.0.0.1:25601/api/status" -UseBasicParsing
Write-Host "ES:" $es.StatusCode $es.Content
Write-Host "Kibana:" $kb.StatusCode
docker compose ps