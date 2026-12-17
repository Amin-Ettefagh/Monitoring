# Install influxdb — MOLAB Lab (English)

> Persian twin: [`installation.md`](./installation.md) · Master guide: [`docs/en/INSTALLATION-MASTER-GUIDE.md`](../../docs/en/INSTALLATION-MASTER-GUIDE.md) · Credentials: [`ACCESS.example.md`](../../ACCESS.example.md)

## 1) Intro

InfluxDB 2.x as TSDB + Telegraf writing metrics into the lab bucket.

> `DOCKER_INFLUXDB_INIT_MODE=setup` runs once on an empty volume only.

## 2) Prerequisites

| Resource | Lab value |
| --- | --- |
| RAM | Influx ~768M + Telegraf ~256M |
| Port | `8086` |
| Network | `molab_demo_net` |

## 3) Pinned images

| Service | Image |
| --- | --- |
| influxdb | influxdb:2.7.11 |
| telegraf | telegraf:1.32.3 |

## 4) `.env`

```powershell
cd influxdb
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| INFLUX_USER | molab |
| INFLUX_PASSWORD | Molab_Influx_9x!Qp72 |
| INFLUX_ORG | molab |
| INFLUX_BUCKET | metrics |
| INFLUX_TOKEN | molab-influx-lab-token-change-me-32chars |

## 5) Start / Stop / Health

```text
start.ps1 / health-check.ps1 / stop.ps1 (no backup.ps1 — manual volume/UI export)
```

```powershell
cd ..\shared-demo-app
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 }

cd ..\influxdb
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
```

## 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Influx UI | http://127.0.0.1:8086 | molab | Molab_Influx_9x!Qp72 |

## 7) Smoke test

```powershell
Invoke-RestMethod http://127.0.0.1:8086/health
docker exec molab-influxdb influx ping
```

## 8) Troubleshooting

| Issue | Fix |
| --- | --- |
| Repeated init / wrong token | Wipe molab_influx_data volume (lab data lost) |
| Telegraf not writing | Align token/bucket in Telegraf config with .env |

## 9) Backup

Manual volume tar or UI export

## 10) Definition of Done

- [ ] UI login succeeds
- [ ] bucket `metrics` has Telegraf data

**Lab-only credentials** — change passwords before any non-lab use.
