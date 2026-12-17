$ErrorActionPreference = "Stop"
$port = "9411"
Set-Location (Split-Path $PSScriptRoot -Parent)
if (Test-Path ".env") {
  $p = (Get-Content .env | Where-Object { $_ -match '^ZIPKIN_HTTP_PORT=' }) -replace 'ZIPKIN_HTTP_PORT=', ''
  if ($p) { $port = $p.Trim() }
}
$ts = [DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds() * 1000
$traceId = ("{0:x}" -f (Get-Random -Maximum 0xfffffffffffff)).PadLeft(32, '0').Substring(0, 32)
$spanId = ("{0:x}" -f (Get-Random -Maximum 0xffffffffffff)).PadLeft(16, '0').Substring(0, 16)
$body = @(
  @{
    traceId = $traceId
    id = $spanId
    name = "molab-zipkin-demo"
    timestamp = $ts
    duration = 125000
    localEndpoint = @{ serviceName = "molab-zipkin-curl" }
    tags = @{ lab = "molab"; source = "send-demo-trace.ps1" }
  }
) | ConvertTo-Json -Compress
Invoke-RestMethod -Method Post -Uri "http://127.0.0.1:$port/api/v2/spans" -ContentType "application/json" -Body "[$body]"
Write-Host "Posted demo span traceId=$traceId — open http://127.0.0.1:$port"