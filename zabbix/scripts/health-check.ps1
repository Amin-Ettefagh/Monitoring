$ErrorActionPreference = "Continue"
Set-Location (Split-Path $PSScriptRoot -Parent)
Write-Host "=== compose ps ==="
docker compose ps
Write-Host "=== web HTTP ==="
try {
  $r = Invoke-WebRequest -Uri "http://127.0.0.1:28080/" -UseBasicParsing -TimeoutSec 15
  Write-Host ("StatusCode={0} Length={1}" -f $r.StatusCode, $r.RawContentLength)
} catch {
  Write-Host $_
}
Write-Host "=== agent ping via docker ==="
docker exec molab-zabbix-agent zabbix_agent2 -t agent.ping 2>&1
docker exec molab-zabbix-agent-demo zabbix_agent2 -t agent.ping 2>&1
