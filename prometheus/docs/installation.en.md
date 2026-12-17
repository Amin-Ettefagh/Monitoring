# Install prometheus — MOLAB Lab (English)

> Persian twin: [`installation.md`](./installation.md) · Master guide: [`docs/en/INSTALLATION-MASTER-GUIDE.md`](../../docs/en/INSTALLATION-MASTER-GUIDE.md) · Credentials: [`ACCESS.example.md`](../../ACCESS.example.md)

## 1) Intro

Metrics collection with Alertmanager, Node Exporter, and cAdvisor. Creates **`molab_prometheus_net`**. Default retention: `PROMETHEUS_RETENTION=15d`.



## 2) Prerequisites

| Resource | Lab value |
| --- | --- |
| RAM | ~1–1.5 GB |
| Disk | ~2 GB volume |
| Host ports | `29090`, `29093`, `28082` |
| Dependency | `molab_demo_net`; Blackbox recommended for full scrape |

## 3) Pinned images

| Service | Image |
| --- | --- |
| prometheus | prom/prometheus:v2.55.1 |
| alertmanager | prom/alertmanager:v0.27.0 |
| node-exporter | prom/node-exporter:v1.8.2 |
| cadvisor | gcr.io/cadvisor/cadvisor:v0.49.1 |

## 4) `.env`

```powershell
cd prometheus
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| PROMETHEUS_PORT | 29090 |
| ALERTMANAGER_PORT | 29093 |
| CADVISOR_PORT | 28082 |
| BLACKBOX_PORT | 29115 (scrape reference) |
| COMPOSE_PROJECT_NAME | molab-prometheus |

## 5) Start / Stop / Health

```text
start.ps1 / health-check.ps1 / stop.ps1 / backup.ps1
```

```powershell
cd ..\shared-demo-app
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 }

cd ..\prometheus
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
```

## 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Prometheus | http://127.0.0.1:29090 | — | no auth |
| Targets | http://127.0.0.1:29090/targets | — | — |
| Alertmanager | http://127.0.0.1:29093 | — | no auth |
| cAdvisor | http://127.0.0.1:28082 | — | no auth |

## 7) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:29090/-/healthy -UseBasicParsing
Invoke-RestMethod http://127.0.0.1:29090/api/v1/targets
Invoke-WebRequest http://127.0.0.1:29093/-/healthy -UseBasicParsing
```

## 8) Troubleshooting

| Issue | Fix |
| --- | --- |
| Blackbox target down | Start blackbox-exporter |
| Demo scrape fail | Check demo and shared network |
| Empty volume after wipe | Run backup.ps1 before removing volumes |

## 9) Backup

`.\scripts\backup.ps1`

## 10) Definition of Done

- [ ] `/-/healthy` for Prometheus and Alertmanager
- [ ] Key targets (demo / blackbox / cadvisor) in acceptable state
- [ ] `molab_prometheus_net` exists

**Lab-only credentials** — change passwords before any non-lab use.
