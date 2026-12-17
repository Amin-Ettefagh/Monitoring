$ErrorActionPreference = "Continue"
Set-Location (Split-Path $PSScriptRoot -Parent)
$apiPort = if ($env:API_PORT) { $env:API_PORT } else { "28000" }
$nginxPort = if ($env:NGINX_PORT) { $env:NGINX_PORT } else { "28081" }
Write-Host "=== compose ps ==="
docker compose ps
Write-Host "=== API health ==="
try { Invoke-RestMethod "http://127.0.0.1:$apiPort/health" | ConvertTo-Json -Depth 5 } catch { Write-Host $_ }
Write-Host "=== Nginx health ==="
try { Invoke-RestMethod "http://127.0.0.1:$nginxPort/health" | ConvertTo-Json -Depth 5 } catch { Write-Host $_ }
