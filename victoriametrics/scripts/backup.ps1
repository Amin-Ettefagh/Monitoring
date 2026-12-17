$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
$ts = Get-Date -Format "yyyyMMdd-HHmmss"
$dir = Join-Path (Get-Location) "data\backups\$ts"
New-Item -ItemType Directory -Force -Path $dir | Out-Null
docker run --rm -v molab_vm_data:/data -v "${dir}:/backup" alpine:3.21.0 tar czf /backup/vm-data.tgz -C /data .
Write-Host "Backup written to $dir"