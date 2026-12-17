# Install exporters (Postgres + Redis) — MOLAB Lab (English)

> Persian twin: [`installation.md`](./installation.md) · Master guide: [`docs/en/INSTALLATION-MASTER-GUIDE.md`](../../docs/en/INSTALLATION-MASTER-GUIDE.md) · Credentials: [`ACCESS.example.md`](../../ACCESS.example.md)

## 1) Intro

Complementary exporters for Demo **Postgres** and **Redis** metrics scraped by Prometheus.



## 2) Prerequisites

| Resource | Lab value |
| --- | --- |
| RAM | ~256M (128M limit each) |
| Host ports | `29187` (postgres), `29121` (redis) |
| Networks | `molab_demo_net` + `molab_prometheus_net` |
| Dependency | shared-demo-app and prometheus |

## 3) Pinned images

| Service | Image |
| --- | --- |
| postgres-exporter | prometheuscommunity/postgres-exporter:v0.17.1 |
| redis-exporter | oliver006/redis_exporter:v1.74.0-alpine |

## 4) `.env`

```powershell
cd exporters
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| POSTGRES_EXPORTER_PORT | 29187 |
| REDIS_EXPORTER_PORT | 29121 |
| POSTGRES_HOST | molab-demo-postgres |
| POSTGRES_USER / PASSWORD | demo_user / from ACCESS.example |
| REDIS_HOST / PASSWORD | molab-demo-redis / from ACCESS.example |

## 5) Start / Stop / Health

```text
start.ps1 / health-check.ps1 / stop.ps1 / backup.ps1
```

```powershell
cd ..\shared-demo-app
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 }

cd ..\exporters
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
```

## 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Postgres exporter | http://127.0.0.1:29187/metrics | — | no auth |
| Redis exporter | http://127.0.0.1:29121/metrics | — | no auth |

## 7) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:29187/metrics -UseBasicParsing
Invoke-WebRequest http://127.0.0.1:29121/metrics -UseBasicParsing
```

## 8) Troubleshooting

| Issue | Fix |
| --- | --- |
| External network missing | Start Demo and Prometheus first |
| Scrape fail | Check ACCESS.example passwords and demo container health |

## 9) Backup

`.\scripts\backup.ps1` (config only)

## 10) Definition of Done

- [ ] Both `/metrics` return 200
- [ ] postgres-exporter and redis-exporter jobs UP

**Lab-only credentials** — change passwords before any non-lab use.
