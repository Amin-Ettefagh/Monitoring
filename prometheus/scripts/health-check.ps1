$ErrorActionPreference = "Continue"
Set-Location (Split-Path $PSScriptRoot -Parent)
docker compose ps
@("http://127.0.0.1:29090/-/healthy","http://127.0.0.1:29093/-/healthy","http://127.0.0.1:29115/metrics","http://127.0.0.1:28082/healthz") | ForEach-Object {
  try { $r = Invoke-WebRequest $_ -UseBasicParsing -TimeoutSec 10; "OK $_ status=$($r.StatusCode)" } catch { "FAIL $_ : $($_.Exception.Message)" }
}
try {
  $t = Invoke-RestMethod "http://127.0.0.1:29090/api/v1/targets"
  $t.data.activeTargets | Select-Object health, @{n='job';e={$_.labels.job}}, @{n='instance';e={$_.labels.instance}} | Format-Table -AutoSize
} catch { $_ }
