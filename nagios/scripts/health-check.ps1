$ErrorActionPreference = "Continue"
Set-Location (Split-Path $PSScriptRoot -Parent)
Write-Host "=== compose ps ==="
docker compose ps
Write-Host "=== Nagios UI HTTP ==="
$user = "nagiosadmin"
$pass = "Molab_Nagios_9x!Qp72"
if (Test-Path ".env") {
  Get-Content ".env" | ForEach-Object {
    if ($_ -match '^\s*NAGIOSADMIN_USER=(.+)$') { $user = $Matches[1].Trim() }
    if ($_ -match '^\s*NAGIOSADMIN_PASS=(.+)$') { $pass = $Matches[1].Trim() }
  }
}
$pair = "{0}:{1}" -f $user, $pass
$b64 = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes($pair))
try {
  $r = Invoke-WebRequest -Uri "http://127.0.0.1:28087/nagios/" -Headers @{ Authorization = "Basic $b64" } -UseBasicParsing -TimeoutSec 20
  Write-Host ("StatusCode={0} Length={1}" -f $r.StatusCode, $r.RawContentLength)
} catch {
  Write-Host $_
}
Write-Host "=== container health ==="
docker inspect --format "{{.State.Health.Status}}" molab-nagios 2>&1
