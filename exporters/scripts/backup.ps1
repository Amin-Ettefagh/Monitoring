$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$outDir = Join-Path (Get-Location) "backups"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null
$dest = Join-Path $outDir "exporters-config-$stamp.zip"
Compress-Archive -Path "docker-compose.yml", ".env.example", "docs", "README.md" -DestinationPath $dest -Force
Write-Host "Backup (config only — stateless): $dest"
