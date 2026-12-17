$ErrorActionPreference = "Continue"
Set-Location (Split-Path $PSScriptRoot -Parent)
Write-Host "=== compose ps ==="
docker compose ps
Write-Host "=== API health ==="
try {
  $r = Invoke-RestMethod -Uri "http://127.0.0.1:23000/api/health" -TimeoutSec 15
  Write-Host ("database={0} version={1}" -f $r.database, $r.version)
} catch {
  Write-Host $_
}
Write-Host "=== datasource (admin) ==="
if (Test-Path ".env") {
  Get-Content ".env" | ForEach-Object {
    if ($_ -match '^\s*GRAFANA_ADMIN_PASSWORD=(.+)$') { $script:gp = $Matches[1].Trim() }
    if ($_ -match '^\s*GRAFANA_ADMIN_USER=(.+)$') { $script:gu = $Matches[1].Trim() }
  }
}
$gu = if ($gu) { $gu } else { "admin" }
if ($gp) {
  $pair = "{0}:{1}" -f $gu, $gp
  $b64 = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes($pair))
  $headers = @{ Authorization = "Basic $b64" }
  try {
    $ds = Invoke-RestMethod -Uri "http://127.0.0.1:23000/api/datasources/uid/molab-prometheus" -Headers $headers -TimeoutSec 15
    Write-Host ("Datasource: {0} url={1}" -f $ds.name, $ds.url)
  } catch {
    Write-Host $_
  }
} else {
  Write-Host "Skip datasource check (no password in .env)"
}