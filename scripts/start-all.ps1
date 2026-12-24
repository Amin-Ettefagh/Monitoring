# MOLAB — clean start of all stacks on free lab ports
$ErrorActionPreference = "Continue"
$Root = Split-Path $PSScriptRoot -Parent
Set-Location $Root

function Start-Stack($name) {
  $dir = Join-Path $Root $name
  if (-not (Test-Path (Join-Path $dir "docker-compose.yml"))) {
    Write-Host "[SKIP] $name (no compose)"
    return
  }
  if ((Test-Path (Join-Path $dir ".env.example")) -and -not (Test-Path (Join-Path $dir ".env"))) {
    Copy-Item (Join-Path $dir ".env.example") (Join-Path $dir ".env")
  }
  Write-Host "`n==== START $name ===="
  Push-Location $dir
  docker compose up -d 2>&1 | Tee-Object -Variable out | Out-Null
  $out | Select-Object -Last 8
  Pop-Location
}

Write-Host "Wave 0: demo network"
Start-Stack "shared-demo-app"

Write-Host "Wave 1: prometheus (creates molab_prometheus_net)"
Start-Stack "prometheus"

Write-Host "Wave 2: independent + blackbox/exporters/zabbix/tracing/uptime/influx/nagios/dozzle/netdata"
@(
  "blackbox-exporter",
  "exporters",
  "zabbix",
  "jaeger",
  "zipkin",
  "uptime-kuma",
  "influxdb",
  "nagios",
  "dozzle",
  "netdata"
) | ForEach-Object { Start-Stack $_ }

Write-Host "Wave 3: grafana/loki/vm/thanos/tempo (need prometheus/demo/grafana nets)"
@("grafana", "loki", "victoriametrics", "thanos", "tempo") | ForEach-Object { Start-Stack $_ }

Write-Host "Wave 4: otel (needs jaeger)"
Start-Stack "opentelemetry"

Write-Host "Wave 5: heavy + APM/errors"
@("elastic-stack", "signoz", "uptrace", "sentry", "skywalking") | ForEach-Object { Start-Stack $_ }

Write-Host "`n==== DEMO LOGIN + DASHBOARD ===="
& (Join-Path $PSScriptRoot "setup-demo.ps1")

Write-Host "`n==== STATUS ===="
docker ps --filter "name=molab-" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
