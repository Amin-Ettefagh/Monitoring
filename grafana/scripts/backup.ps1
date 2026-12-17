$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$outDir = Join-Path (Get-Location) "backups"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null
$archive = Join-Path $outDir "grafana-data-$stamp.tgz"
docker run --rm -v molab_grafana_data:/data -v "${outDir}:/backup" alpine:3.21.2 tar czf "/backup/grafana-data-$stamp.tgz" -C /data .
Write-Host "Backup volume archive: $archive"
$cfg = Join-Path $outDir "grafana-configs-$stamp.zip"
if (Get-Command Compress-Archive -ErrorAction SilentlyContinue) {
  Compress-Archive -Path "configs" -DestinationPath $cfg -Force
  Write-Host "Backup configs zip: $cfg"
}