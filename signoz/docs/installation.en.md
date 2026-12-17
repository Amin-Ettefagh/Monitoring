# Install signoz — MOLAB Lab (English)

> Persian twin: [`installation.md`](./installation.md) · Master guide: [`docs/en/INSTALLATION-MASTER-GUIDE.md`](../../docs/en/INSTALLATION-MASTER-GUIDE.md) · Credentials: [`ACCESS.example.md`](../../ACCESS.example.md)

## 1) Intro

Unified OpenTelemetry-based APM with ClickHouse; slim lab profile (no hotrod/logspout/loadgen).



## 2) Prerequisites

| Resource | Lab value |
| --- | --- |
| RAM | **~4 GB** |
| Disk | several GB for ClickHouse |
| Ports | UI `23301`; OTLP `24317`/`24318` |
| Network | `molab_demo_net` |
| Cold start | 5–10 minutes |

## 3) Pinned images

| Service | Image |
| --- | --- |
| clickhouse | clickhouse/clickhouse-server:24.8 |
| zookeeper | zookeeper:3.8.4 |
| schema-migrator | signoz/signoz-schema-migrator:0.102.10 |
| query-service | signoz/query-service:0.55.0 |
| frontend | signoz/frontend:0.55.0 |
| otel-collector | signoz/signoz-otel-collector:0.102.10 |
| alertmanager | signoz/alertmanager:0.23.5 |

## 4) `.env`

```powershell
cd signoz
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| SIGNOZ_VERSION | 0.55.0 |
| SIGNOZ_OTELCOL_TAG | 0.102.10 |
| SIGNOZ_ALERTMANAGER_TAG | 0.23.5 |
| SIGNOZ_UI_PORT | 23301 |
| SIGNOZ_OTLP_GRPC_PORT / HTTP | 24317 / 24318 |

## 5) Start / Stop / Health

```text
start.ps1 / stop.ps1 (no separate health-check.ps1 — use smoke)
```

```powershell
cd ..\shared-demo-app
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 }

cd ..\signoz
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
```

## 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| SigNoz UI | http://127.0.0.1:23301 | first UI setup | — |
| OTLP | 127.0.0.1:24317 / 24318 | — | — |

## 7) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:23301/api/v1/health -UseBasicParsing
docker compose ps
```

## 8) Troubleshooting

| Issue | Fix |
| --- | --- |
| ClickHouse OOM | Free RAM; inspect OOMKilled |
| schema-migrator fail | Migrator logs; CH must be healthy |

## 9) Backup

No script; tar `molab_signoz_*` volumes if needed

## 10) Definition of Done

- [ ] Frontend health OK
- [ ] OTLP accepted; one span in UI

**Lab-only credentials** — change passwords before any non-lab use.
