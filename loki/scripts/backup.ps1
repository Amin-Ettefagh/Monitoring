$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
$ts = Get-Date -Format "yyyyMMdd-HHmmss"
$dir = Join-Path (Split-Path $PSScriptRoot -Parent) "data\backups\$ts"
New-Item -ItemType Directory -Force -Path $dir | Out-Null
docker run --rm -v molab_loki_data:/data -v "${dir}:/backup" alpine:3.21.0 tar czf /backup/loki-data.tgz -C /data .
Copy-Item -Recurse configs (Join-Path $dir "configs")
Write-Host "Backup written to $dir"