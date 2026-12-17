<#
.SYNOPSIS
  Configures Zabbix after first boot via JSON-RPC API:
  - changes Admin password from default
  - creates monitored hosts for agents
  - creates HTTP web scenario for demo API
  - creates a simple trigger action note
#>
param(
  [string]$BaseUrl = "http://127.0.0.1:28080",
  [string]$OldPassword = "zabbix",
  [string]$NewPassword = "Molab_Secure_9x!Qp72",
  [string]$ApiHost = "molab-demo-api",
  [string]$NginxUrl = "http://molab-demo-nginx/health"
)

$ErrorActionPreference = "Stop"
$rpc = "$BaseUrl/api_jsonrpc.php"

function Invoke-Zbx($method, $params, $auth = $null) {
  $body = @{
    jsonrpc = "2.0"
    method  = $method
    params  = $params
    id      = Get-Random
  }
  if ($null -ne $auth) { $body.auth = $auth }
  $json = $body | ConvertTo-Json -Depth 20 -Compress
  $resp = Invoke-RestMethod -Uri $rpc -Method Post -ContentType "application/json" -Body $json
  if ($resp.error) {
    throw ("Zabbix API error in {0}: {1}" -f $method, ($resp.error | ConvertTo-Json -Compress))
  }
  return $resp.result
}

Write-Host "Waiting for Zabbix UI at $BaseUrl ..."
for ($i = 0; $i -lt 60; $i++) {
  try {
    $null = Invoke-WebRequest -Uri $BaseUrl -UseBasicParsing -TimeoutSec 5
    break
  } catch {
    Start-Sleep -Seconds 5
  }
}

Write-Host "Logging in with default credentials..."
try {
  $auth = Invoke-Zbx "user.login" @{ username = "Admin"; password = $OldPassword }
  Write-Host "Default login OK — changing password..."
  $userId = Invoke-Zbx "user.get" @{ output = @("userid"); filter = @{ username = "Admin" } } $auth
  $uid = $userId[0].userid
  # Zabbix 7 requires current_passwd for self-password change; password must not contain Admin/Zabbix
  Invoke-Zbx "user.update" @{ userid = $uid; passwd = $NewPassword; current_passwd = $OldPassword } $auth | Out-Null
  # re-login with new password
  $auth = Invoke-Zbx "user.login" @{ username = "Admin"; password = $NewPassword }
  Write-Host "Admin password updated."
} catch {
  Write-Host "Default password login failed — trying new password..."
  $auth = Invoke-Zbx "user.login" @{ username = "Admin"; password = $NewPassword }
  Write-Host "Logged in with configured password."
}

# Ensure host groups
$groups = Invoke-Zbx "hostgroup.get" @{ output = @("groupid"; "name"); filter = @{ name = @("Linux servers"; "MOLAB Demo") } } $auth
$linuxGroup = ($groups | Where-Object { $_.name -eq "Linux servers" } | Select-Object -First 1)
if (-not $linuxGroup) {
  $created = Invoke-Zbx "hostgroup.create" @{ name = "Linux servers" } $auth
  $linuxGroupId = $created.groupids[0]
} else {
  $linuxGroupId = $linuxGroup.groupid
}
$demoGroup = ($groups | Where-Object { $_.name -eq "MOLAB Demo" } | Select-Object -First 1)
if (-not $demoGroup) {
  $created = Invoke-Zbx "hostgroup.create" @{ name = "MOLAB Demo" } $auth
  $demoGroupId = $created.groupids[0]
} else {
  $demoGroupId = $demoGroup.groupid
}

# Template Linux by Zabbix agent
$tpl = Invoke-Zbx "template.get" @{ output = @("templateid"; "name"); filter = @{ host = @("Linux by Zabbix agent") } } $auth
$templateId = $null
if ($tpl -and $tpl.Count -ge 1) { $templateId = $tpl[0].templateid }

function Ensure-Host($hostName, $dns, $groupIds, $templateIds) {
  $existing = Invoke-Zbx "host.get" @{ output = @("hostid"; "host"); filter = @{ host = @($hostName) } } $auth
  if ($existing -and $existing.Count -ge 1) {
    Write-Host "Host already exists: $hostName ($($existing[0].hostid))"
    return $existing[0].hostid
  }
  $interfaces = @(
    @{
      type  = 1
      main  = 1
      useip = 0
      ip    = ""
      dns   = $dns
      port  = "10050"
    }
  )
  $payload = @{
    host       = $hostName
    name       = $hostName
    interfaces = $interfaces
    groups     = @($groupIds | ForEach-Object { @{ groupid = $_ } })
  }
  if ($templateIds) {
    $payload.templates = @($templateIds | ForEach-Object { @{ templateid = $_ } })
  }
  $created = Invoke-Zbx "host.create" $payload $auth
  Write-Host "Created host $hostName id=$($created.hostids[0])"
  return $created.hostids[0]
}

$agentHostId = Ensure-Host "molab-zabbix-agent" "molab-zabbix-agent" @($linuxGroupId, $demoGroupId) $(if ($templateId) { @($templateId) } else { $null })
$demoHostId = Ensure-Host "molab-demo-host" "molab-zabbix-agent-demo" @($linuxGroupId, $demoGroupId) $(if ($templateId) { @($templateId) } else { $null })

# HTTP agent item / web scenario on demo host for API health
$httptests = Invoke-Zbx "httptest.get" @{ output = @("httptestid"; "name"); filter = @{ name = "Demo API Health" }; hostids = @($demoHostId) } $auth
if (-not $httptests -or $httptests.Count -eq 0) {
  Invoke-Zbx "httptest.create" @{
    name   = "Demo API Health"
    hostid = $demoHostId
    steps  = @(
      @{
        name    = "Check nginx health"
        url     = $NginxUrl
        status_codes = "200"
        no = 1
      }
    )
  } $auth | Out-Null
  Write-Host "Created web scenario: Demo API Health"
} else {
  Write-Host "Web scenario already exists."
}

# Simple trigger on agent.ping unavailable is provided by template.
# Create an extra item: system.cpu.util via template already.

Write-Host "Bootstrap complete."
Write-Host "UI: $BaseUrl"
Write-Host "User: Admin"
Write-Host "Password: (value from .env ZABBIX_ADMIN_PASSWORD)"

