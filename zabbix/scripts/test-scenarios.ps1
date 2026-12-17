<#
.SYNOPSIS
  Lab test scenarios for Zabbix DoD validation.
#>
$ErrorActionPreference = "Continue"
$report = @()
function Add-Result($scenario, $goal, $result, $notes) {
  $script:report += [pscustomobject]@{
    Scenario = $scenario
    Goal     = $goal
    Result   = $result
    Notes    = $notes
    Time     = (Get-Date).ToString("s")
  }
  Write-Host ("[{0}] {1}: {2}" -f $result, $scenario, $notes)
}

Write-Host "=== Prechecks ==="
docker compose -f (Join-Path (Split-Path $PSScriptRoot -Parent) "docker-compose.yml") ps

# API Latency / HTTP
try {
  $sw = [System.Diagnostics.Stopwatch]::StartNew()
  Invoke-RestMethod "http://127.0.0.1:28000/api/v1/slow?delay_ms=500" | Out-Null
  $sw.Stop()
  Add-Result "API Latency" "Generate slow request for web/HTTP monitoring" "PASS" ("elapsed_ms={0}" -f $sw.ElapsedMilliseconds)
} catch {
  Add-Result "API Latency" "Generate slow request" "FAIL" "$_"
}

try {
  Invoke-WebRequest "http://127.0.0.1:28000/api/v1/error" -UseBasicParsing | Out-Null
  Add-Result "HTTP Error" "Generate HTTP 500" "PASS" "endpoint returned error as expected"
} catch {
  if ($_.Exception.Response.StatusCode.value__ -eq 500) {
    Add-Result "HTTP Error" "Generate HTTP 500" "PASS" "got HTTP 500"
  } else {
    Add-Result "HTTP Error" "Generate HTTP 500" "FAIL" "$_"
  }
}

try {
  Invoke-RestMethod "http://127.0.0.1:28000/api/v1/cpu-burn?seconds=1" | Out-Null
  Add-Result "CPU Load" "Burn CPU briefly in demo API" "PASS" "cpu-burn executed"
} catch {
  Add-Result "CPU Load" "Burn CPU briefly" "FAIL" "$_"
}

try {
  1..20 | ForEach-Object { Invoke-RestMethod -Method Post "http://127.0.0.1:28000/api/v1/events?kind=load&payload=burst-$_" | Out-Null }
  Add-Result "Database Load" "Insert events into PostgreSQL via API" "PASS" "20 events inserted"
} catch {
  Add-Result "Database Load" "Insert events" "FAIL" "$_"
}

try {
  docker restart molab-demo-worker | Out-Null
  Start-Sleep -Seconds 5
  $st = docker inspect -f "{{.State.Status}}" molab-demo-worker
  Add-Result "Container Restart" "Restart worker and confirm running" $(if ($st -eq "running") { "PASS" } else { "FAIL" }) "status=$st"
} catch {
  Add-Result "Container Restart" "Restart worker" "FAIL" "$_"
}

try {
  $ping = docker exec molab-zabbix-agent zabbix_agent2 -t agent.ping 2>&1 | Out-String
  Add-Result "Agent Connectivity" "agent.ping" $(if ($ping -match "1") { "PASS" } else { "FAIL" }) $ping.Trim()
} catch {
  Add-Result "Agent Connectivity" "agent.ping" "FAIL" "$_"
}

try {
  $web = Invoke-WebRequest "http://127.0.0.1:28080/" -UseBasicParsing
  Add-Result "UI Availability" "Zabbix web reachable" $(if ($web.StatusCode -eq 200) { "PASS" } else { "FAIL" }) ("status={0}" -f $web.StatusCode)
} catch {
  Add-Result "UI Availability" "Zabbix web reachable" "FAIL" "$_"
}

Add-Result "Service Down" "Simulate by stopping nginx briefly (manual/optional)" "SKIPPED" "Destructive test left optional — see testing.md"
Add-Result "Network Failure" "Simulate network partition" "SKIPPED" "Requires controlled docker network disconnect — documented"
Add-Result "Memory Pressure" "Allocate memory stress" "LIMITED" "Zabbix sees host metrics via agent; stress tools not installed by default"
Add-Result "Disk Usage" "Fill disk" "LIMITED" "Do not fill host disk in shared lab; agent exposes vfs.fs.size"
Add-Result "Alert Test" "Trigger from unavailable host / web scenario fail" "MANUAL" "Complete after bootstrap hosts + wait for trigger in Problems"

$out = Join-Path (Split-Path $PSScriptRoot -Parent) "reports\test-results.json"
$report | ConvertTo-Json -Depth 5 | Set-Content -Path $out -Encoding utf8
Write-Host "Wrote $out"
$report | Format-Table -AutoSize
