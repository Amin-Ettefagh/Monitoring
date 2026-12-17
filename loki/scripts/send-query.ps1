param([string]$Query = '{container=~"molab-demo.*"}')
$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
$port = "23100"
if (Test-Path ".env") {
  $p = (Get-Content .env | Where-Object { $_ -match '^LOKI_HTTP_PORT=' }) -replace 'LOKI_HTTP_PORT=', ''
  if ($p) { $port = $p.Trim() }
}
$end = [DateTimeOffset]::UtcNow.ToUnixTimeNanos()
$start = $end - 3600 * 1000000000
$uri = "http://127.0.0.1:$port/loki/api/v1/query_range?query=$([uri]::EscapeDataString($Query))&start=$start&end=$end&limit=20"
Invoke-RestMethod -Uri $uri | ConvertTo-Json -Depth 6