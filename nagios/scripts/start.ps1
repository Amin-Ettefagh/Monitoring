$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
if (-not (Test-Path ".env")) { Copy-Item ".env.example" ".env"; Write-Host "Created .env from .env.example" }
$nets = docker network ls --format "{{.Name}}"
if ($nets -notcontains "molab_demo_net") { throw "Network molab_demo_net not found. Start shared-demo-app first." }
if (Test-Path "docker-compose.lab.yml") { Copy-Item "docker-compose.lab.yml" "docker-compose.yml" -Force }
$composeFile = if (Test-Path "docker-compose.lab.yml") { "docker-compose.lab.yml" } else { "docker-compose.yml" }
docker compose -f $composeFile --env-file .env up -d
docker compose -f $composeFile --env-file .env ps
docker exec molab-nagios htpasswd -cb /opt/nagios/etc/htpasswd.users amin "154@Amin" | Out-Null
docker exec molab-nagios sed -i "s/nagiosadmin/amin/g" /opt/nagios/etc/cgi.cfg | Out-Null
Write-Host "Nagios UI: http://127.0.0.1:28087/nagios/"
Write-Host "Login: amin / (see .env NAGIOSADMIN_PASS)"
