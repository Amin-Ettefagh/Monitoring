$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$outDir = Join-Path (Get-Location) "backups"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null
$dest = Join-Path $outDir "blackbox-config-$stamp.zip"
Compress-Archive -Path "configs", "docker-compose.yml", ".env.example" -DestinationPath $dest -Force
Write-Host "Backup (config only — stateless): $dest"