# Install uptrace — MOLAB Lab (English)

> Persian twin: [`installation.md`](./installation.md) · Master guide: [`docs/en/INSTALLATION-MASTER-GUIDE.md`](../../docs/en/INSTALLATION-MASTER-GUIDE.md) · Credentials: [`ACCESS.example.md`](../../ACCESS.example.md)

## 1) Intro

OpenTelemetry-based APM with ClickHouse + PostgreSQL + Redis.

> Sample DSN: `http://project1_secret@127.0.0.1:23431?grpc=24331`

## 2) Prerequisites

| Resource | Lab value |
| --- | --- |
| RAM | **2.5–3 GB** |
| Ports | UI `23431`; OTLP gRPC host `24331` |
| Network | `molab_demo_net` |

## 3) Pinned images

| Service | Image |
| --- | --- |
| uptrace | uptrace/uptrace:2.0.1 |
| clickhouse | clickhouse/clickhouse-server:25.3 |
| postgres | postgres:17-alpine |
| redis | redis:7.4.2-alpine |

## 4) `.env`

```powershell
cd uptrace
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| UPTRACE_UI_PORT | 23431 |
| UPTRACE_OTLP_GRPC_PORT | 24331 |
| POSTGRES_* | uptrace / uptrace / db uptrace |
| CLICKHOUSE_* | user/pass/db uptrace |
| UPTRACE_SECRET | change-me-molab-uptrace-secret |
| UPTRACE_ADMIN_PASSWORD | admin |
| UPTRACE_PROJECT_TOKEN | project1_secret |

## 5) Start / Stop / Health

```text
start.ps1 / stop.ps1 (wait for ClickHouse healthy; start_period up to 90s)
```

```powershell
cd ..\shared-demo-app
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 }

cd ..\uptrace
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
```

## 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Uptrace UI | http://127.0.0.1:23431 | admin@uptrace.local | admin |
| OTLP gRPC | 127.0.0.1:24331 | — | — |

## 7) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:23431/uptrace/health -UseBasicParsing
docker compose ps
```

## 8) Troubleshooting

| Issue | Fix |
| --- | --- |
| ClickHouse unhealthy | RAM/disk; logs molab-uptrace-clickhouse |
| Password mismatch | Align .env and configs/uptrace.yml |

## 9) Backup

No script; volumes molab_uptrace_ch / molab_uptrace_pg

## 10) Definition of Done

- [ ] `/uptrace/health` OK
- [ ] Project with token visible in UI

**Lab-only credentials** — change passwords before any non-lab use.
