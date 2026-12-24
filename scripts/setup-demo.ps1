# Apply lab demo login amin / 154@Amin and Grafana showcase dashboard.
$ErrorActionPreference = "Continue"
$Root = Split-Path $PSScriptRoot -Parent
$User = "amin"
$Pass = "154@Amin"
$Email = "amin@molab.local"

function Wait-Url($url, $seconds = 60) {
  $deadline = (Get-Date).AddSeconds($seconds)
  while ((Get-Date) -lt $deadline) {
    try {
      Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 5 | Out-Null
      return $true
    } catch {
      $code = $_.Exception.Response.StatusCode.value__
      if ($code -in 200, 301, 302, 401, 403) { return $true }
      Start-Sleep -Seconds 2
    }
  }
  return $false
}

Write-Host "==== Grafana login + home dashboard ===="
Wait-Url "http://127.0.0.1:23000/api/health" 90 | Out-Null
$grafanaOk = $false
foreach ($pair in @(
    @{ u = $User; p = $Pass },
    @{ u = "admin"; p = "Molab_Graf_9x!Qp72" },
    @{ u = "admin"; p = $Pass },
    @{ u = "amin"; p = "Molab_Graf_9x!Qp72" }
  )) {
  $b64 = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("$($pair.u):$($pair.p)"))
  $headers = @{ Authorization = "Basic $b64" }
  try {
    $me = Invoke-RestMethod -Uri "http://127.0.0.1:23000/api/user" -Headers $headers -TimeoutSec 10
    if ($me.login -ne $User) {
      Invoke-RestMethod -Uri "http://127.0.0.1:23000/api/user" -Method PUT -Headers $headers -ContentType "application/json" -Body (@{ login = $User; email = $Email; name = "Amin" } | ConvertTo-Json) | Out-Null
    }
    Invoke-RestMethod -Uri "http://127.0.0.1:23000/api/user/password" -Method PUT -Headers $headers -ContentType "application/json" -Body (@{ oldPassword = $pair.p; newPassword = $Pass; confirmNew = $Pass } | ConvertTo-Json) | Out-Null
    $b64n = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("${User}:${Pass}"))
    $hn = @{ Authorization = "Basic $b64n" }
    Invoke-RestMethod -Uri "http://127.0.0.1:23000/api/org/preferences" -Method PUT -Headers $hn -ContentType "application/json" -Body '{"homeDashboardUID":"molab-demo-showcase","theme":"dark"}' | Out-Null
    Write-Host "Grafana login set to $User"
    $grafanaOk = $true
    break
  } catch {
    continue
  }
}
if (-not $grafanaOk) {
  docker exec molab-grafana grafana cli admin reset-admin-password $Pass | Out-Null
  $b64 = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("admin:${Pass}"))
  $headers = @{ Authorization = "Basic $b64" }
  try {
    Invoke-RestMethod -Uri "http://127.0.0.1:23000/api/user" -Method PUT -Headers $headers -ContentType "application/json" -Body (@{ login = $User; email = $Email; name = "Amin" } | ConvertTo-Json) | Out-Null
    Write-Host "Grafana admin renamed to $User"
  } catch {
    Write-Host "Grafana rename skipped: $($_.Exception.Message)"
  }
}

Write-Host "==== Zabbix user amin ===="
Wait-Url "http://127.0.0.1:28080" 90 | Out-Null
function Invoke-Zbx($method, $params, $auth = $null) {
  $body = @{ jsonrpc = "2.0"; method = $method; params = $params; id = 1 }
  if ($auth) { $body.auth = $auth }
  $json = $body | ConvertTo-Json -Depth 20 -Compress
  $resp = Invoke-RestMethod -Uri "http://127.0.0.1:28080/api_jsonrpc.php" -Method Post -ContentType "application/json" -Body $json
  if ($resp.error) { throw ($resp.error | ConvertTo-Json -Compress) }
  return $resp.result
}
$zauth = $null
foreach ($cred in @(
    @{ u = $User; p = $Pass },
    @{ u = "Admin"; p = "zabbix" },
    @{ u = "Admin"; p = "Molab_Secure_9x!Qp72" }
  )) {
  try { $zauth = Invoke-Zbx "user.login" @{ username = $cred.u; password = $cred.p }; Write-Host "Zabbix login OK as $($cred.u)"; break } catch { Start-Sleep -Seconds 1 }
}
if ($zauth) {
  try {
    # Lab password contains "Amin"; disable the username-in-password rule only.
    Invoke-Zbx "authentication.update" @{ passwd_check_rules = 7 } $zauth | Out-Null
    $existing = Invoke-Zbx "user.get" @{ output = @("userid", "username"); filter = @{ username = @($User) } } $zauth
    if (-not $existing) {
      Invoke-Zbx "user.create" @{
        username = $User
        name     = "Amin"
        surname  = "Lab"
        passwd   = $Pass
        roleid   = "3"
        usrgrps  = @(@{ usrgrpid = "7" })
      } $zauth | Out-Null
      Write-Host "Zabbix user $User created"
    } else {
      $uid = $existing[0].userid
      try { Invoke-Zbx "user.update" @{ userid = $uid; passwd = $Pass } $zauth | Out-Null } catch { Write-Host "Zabbix password update: $($_.Exception.Message)" }
      Write-Host "Zabbix user $User already exists"
    }
  } catch {
    Write-Host "Zabbix user setup failed: $($_.Exception.Message)"
  }
} else {
  Write-Host "Zabbix login failed — account may be temporarily locked; retry setup-demo.ps1"
}

Write-Host "==== Nagios amin ===="
try {
  docker exec molab-nagios htpasswd -cb /opt/nagios/etc/htpasswd.users $User $Pass | Out-Null
  docker exec molab-nagios sed -i "s/nagiosadmin/$User/g" /opt/nagios/etc/cgi.cfg | Out-Null
  Write-Host "Nagios login set to $User"
} catch {
  Write-Host "Nagios setup failed: $($_.Exception.Message)"
}

Write-Host "==== InfluxDB user amin ===="
try {
  docker exec molab-influxdb influx user list --token molab-influx-lab-token-change-me-32chars | Out-String | Write-Host
  $list = docker exec molab-influxdb influx user list --token molab-influx-lab-token-change-me-32chars
  if ($list -notmatch "\bamin\b") {
    docker exec molab-influxdb influx user create --name amin --password $Pass --org molab --token molab-influx-lab-token-change-me-32chars | Out-Null
    Write-Host "Influx user amin created"
  } else {
    docker exec molab-influxdb influx user password --name amin --password $Pass --token molab-influx-lab-token-change-me-32chars | Out-Null
    Write-Host "Influx user amin password updated"
  }
} catch {
  Write-Host "Influx setup failed: $($_.Exception.Message)"
}

Write-Host "==== Uptime Kuma ===="
Wait-Url "http://127.0.0.1:23001" 60 | Out-Null
$env:KUMA_URL = "http://127.0.0.1:23001"
$env:KUMA_ADMIN_USER = $User
$env:KUMA_ADMIN_PASSWORD = $Pass
$env:UPTIME_KUMA_ADMIN_USER = $User
$env:UPTIME_KUMA_ADMIN_PASSWORD = $Pass
python (Join-Path $Root "uptime-kuma\scripts\bootstrap_kuma.py")

Write-Host "==== SigNoz ===="
Wait-Url "http://127.0.0.1:23301/api/v1/health" 90 | Out-Null
try {
  Invoke-RestMethod -Uri "http://127.0.0.1:23301/api/v1/register" -Method POST -ContentType "application/json" -Body (@{ name = "Amin"; orgName = "MOLAB"; email = $Email; password = $Pass } | ConvertTo-Json) | Out-Null
  Write-Host "SigNoz registered $Email"
} catch {
  try {
    Invoke-RestMethod -Uri "http://127.0.0.1:23301/api/v1/login" -Method POST -ContentType "application/json" -Body (@{ email = $Email; password = $Pass } | ConvertTo-Json) | Out-Null
    Write-Host "SigNoz login OK"
  } catch {
    Write-Host "SigNoz auth: $($_.Exception.Message)"
  }
}

Write-Host "==== GlitchTip ===="
Wait-Url "http://127.0.0.1:28088/api/0/" 60 | Out-Null
docker exec molab-sentry-web ./manage.py migrate --noinput | Out-Null
docker exec -e DJANGO_SUPERUSER_PASSWORD=$Pass molab-sentry-web ./manage.py createsuperuser --noinput --email $Email 2>&1 | Out-Host
docker exec molab-sentry-web ./manage.py shell -c "from django.contrib.auth import get_user_model; U=get_user_model(); u=U.objects.filter(email='$Email').first();
print('user', bool(u))
if u:
    u.set_password('$Pass'); u.is_superuser=True; u.is_staff=True; u.save(); print('password set')" 2>&1 | Out-Host
docker exec molab-sentry-web ./manage.py shell -c "from apps.organizations_ext.models import Organization; from apps.users.models import User; u=User.objects.get(email='$Email'); org, created = Organization.objects.get_or_create(slug='molab', defaults={'name':'MOLAB'});
if hasattr(org, 'add_user'):
    org.add_user(u)
print('org', org.slug)" 2>&1 | Out-Host

Write-Host "==== RabbitMQ UI user ===="
try {
  docker exec molab-demo-rabbitmq rabbitmqctl add_user $User $Pass 2>$null
  docker exec molab-demo-rabbitmq rabbitmqctl set_user_tags $User administrator | Out-Null
  docker exec molab-demo-rabbitmq rabbitmqctl set_permissions -p / $User ".*" ".*" ".*" | Out-Null
  docker exec molab-demo-rabbitmq rabbitmqctl change_password $User $Pass | Out-Null
  Write-Host "RabbitMQ user $User ready"
} catch {
  Write-Host "RabbitMQ user: $($_.Exception.Message)"
}

Write-Host "==== Verify ===="
try {
  $b64 = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("${User}:${Pass}"))
  $u = Invoke-RestMethod -Uri "http://127.0.0.1:23000/api/user" -Headers @{ Authorization = "Basic $b64" }
  Write-Host "Grafana user=$($u.login)"
} catch { Write-Host "Grafana verify failed" }
try {
  $dash = Invoke-RestMethod -Uri "http://127.0.0.1:23000/api/dashboards/uid/molab-demo-showcase" -Headers @{ Authorization = "Basic $b64" }
  Write-Host "Dashboard $($dash.dashboard.title)"
} catch { Write-Host "Dashboard verify failed" }

Write-Host "Setup complete. Demo dashboard: http://127.0.0.1:23000/d/molab-demo-showcase"
Write-Host "Login: $User / $Pass"
