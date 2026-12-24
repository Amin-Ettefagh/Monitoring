$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
if (-not (Test-Path ".env")) { throw ".env missing — run start.ps1 first." }

Get-Content ".env" | ForEach-Object {
  if ($_ -match '^\s*([^#=]+)=(.*)$') {
    $k = $Matches[1].Trim()
    $v = $Matches[2].Trim()
    if ($k) { Set-Item -Path "Env:$k" -Value $v }
  }
}

$port = if ($env:UPTIME_KUMA_PORT) { $env:UPTIME_KUMA_PORT } else { "23001" }
$env:KUMA_URL = "http://127.0.0.1:$port"
if ($env:KUMA_ADMIN_USER -and -not $env:UPTIME_KUMA_ADMIN_USER) { $env:UPTIME_KUMA_ADMIN_USER = $env:KUMA_ADMIN_USER }
if ($env:KUMA_ADMIN_PASSWORD -and -not $env:UPTIME_KUMA_ADMIN_PASSWORD) { $env:UPTIME_KUMA_ADMIN_PASSWORD = $env:KUMA_ADMIN_PASSWORD }

Write-Host "Waiting for Uptime Kuma on $($env:KUMA_URL) ..."
$ready = $false
for ($i = 0; $i -lt 40; $i++) {
  try {
    Invoke-WebRequest -Uri "$($env:KUMA_URL)/" -UseBasicParsing -TimeoutSec 5 | Out-Null
    $ready = $true
    break
  } catch {
    Start-Sleep -Seconds 2
  }
}
if (-not $ready) { throw "Uptime Kuma not reachable on $port" }

$py = Get-Command python -ErrorAction SilentlyContinue
if (-not $py) { $py = Get-Command py -ErrorAction SilentlyContinue }
if (-not $py) { throw "Python not found — install Python 3 or run bootstrap_kuma.py manually." }

$scriptPath = Join-Path $PSScriptRoot "bootstrap_kuma.py"
if ($py.Name -eq "py") {
  & py -3 $scriptPath
} else {
  & python $scriptPath
}
Write-Host "Bootstrap finished."