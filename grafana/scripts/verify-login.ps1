$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
$gu = "admin"
$gp = $null
Get-Content ".env" | ForEach-Object {
  if ($_ -match '^\s*GRAFANA_ADMIN_USER=(.+)$') { $gu = $Matches[1].Trim() }
  if ($_ -match '^\s*GRAFANA_ADMIN_PASSWORD=(.+)$') { $gp = $Matches[1].Trim() }
}
if (-not $gp) { throw "GRAFANA_ADMIN_PASSWORD not set in .env" }
$pair = "{0}:{1}" -f $gu, $gp
$b64 = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes($pair))
$headers = @{ Authorization = "Basic $b64" }
$user = Invoke-RestMethod -Uri "http://127.0.0.1:23000/api/user" -Headers $headers -TimeoutSec 20
Write-Host ("Logged in as {0} (id={1})" -f $user.login, $user.id)
$search = Invoke-RestMethod -Uri "http://127.0.0.1:23000/api/search?type=dash-db&folderIds=0" -Headers $headers
Write-Host ("Dashboard count (root/search): {0}" -f $search.Count)