# Install jaeger — MOLAB Lab (English)

> Persian twin: [`installation.md`](./installation.md) · Master guide: [`docs/en/INSTALLATION-MASTER-GUIDE.md`](../../docs/en/INSTALLATION-MASTER-GUIDE.md) · Credentials: [`ACCESS.example.md`](../../ACCESS.example.md)

## 1) Intro

All-in-one tracing with in-memory storage; `tracegen` sends sample data. OTLP on remapped lab host ports (to avoid colliding with OTel Collector).



## 2) Prerequisites

| Resource | Lab value |
| --- | --- |
| RAM | limit 512M (+64M tracegen) |
| Ports | `16686`, `14317`, `14318`, `14268` |
| Network | `molab_demo_net`; creates `molab_jaeger_net` |

## 3) Pinned images

| Service | Image |
| --- | --- |
| jaeger | jaegertracing/all-in-one:1.62.0 |
| tracegen | jaegertracing/jaeger-tracegen:1.62.0 |

## 4) `.env`

```powershell
cd jaeger
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| JAEGER_UI_PORT | 16686 |
| JAEGER_OTLP_GRPC_PORT | 14317 |
| JAEGER_OTLP_HTTP_PORT | 14318 |
| TRACEGEN_OTLP_ENDPOINT | http://molab-jaeger:4317 |
| DEMO_NETWORK | molab_demo_net |

## 5) Start / Stop / Health

```text
start.ps1 / health-check.ps1 / stop.ps1 / backup.ps1
```

```powershell
cd ..\shared-demo-app
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 }

cd ..\jaeger
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
```

## 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Jaeger UI | http://127.0.0.1:16686 | — | no auth |
| OTLP gRPC/HTTP | 127.0.0.1:14317 / 14318 | — | — |
| HTTP collector | 127.0.0.1:14268 | — | — |

## 7) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:16686/ -UseBasicParsing
```

## 8) Troubleshooting

| Issue | Fix |
| --- | --- |
| Empty traces after restart | In-memory storage — expected |
| Port 4317 conflict | Use host 14317/24417, not 4317 |

## 9) Backup

`.\scripts\backup.ps1` (mostly configs; traces are in RAM)

## 10) Definition of Done

- [ ] UI opens
- [ ] At least one service with spans in UI

**Lab-only credentials** — change passwords before any non-lab use.
