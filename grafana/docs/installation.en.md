# Install grafana — MOLAB Lab (English)

> Persian twin: [`installation.md`](./installation.md) · Master guide: [`docs/en/INSTALLATION-MASTER-GUIDE.md`](../../docs/en/INSTALLATION-MASTER-GUIDE.md) · Credentials: [`ACCESS.example.md`](../../ACCESS.example.md)

## 1) Intro

Visualization and Explore layer; Prometheus datasource via provisioning; Loki/Jaeger when those stacks are up.



## 2) Prerequisites

| Resource | Lab value |
| --- | --- |
| RAM | limit 512M |
| Port | `23000` |
| Networks | `molab_demo_net`, `molab_prometheus_net` |
| Logical dependency | Prometheus for dashboard data |

## 3) Pinned images

| Service | Image |
| --- | --- |
| grafana | grafana/grafana:11.4.0 |

## 4) `.env`

```powershell
cd grafana
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| GRAFANA_ADMIN_USER | admin |
| GRAFANA_ADMIN_PASSWORD | Molab_Graf_9x!Qp72 (align ACCESS.example; example may say ChangeMe_Graf_2026!) |
| GRAFANA_PORT | 23000 |
| GRAFANA_ROOT_URL | http://127.0.0.1:23000 |
| PROMETHEUS_URL | http://molab-prometheus:9090 |

## 5) Start / Stop / Health

```text
start.ps1 / health-check.ps1 / verify-login.ps1 / stop.ps1 / backup.ps1
```

```powershell
cd ..\shared-demo-app
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 }

cd ..\grafana
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
```

## 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Grafana | http://127.0.0.1:23000 | admin | Molab_Graf_9x!Qp72 |

## 7) Smoke test

```powershell
Invoke-RestMethod http://127.0.0.1:23000/api/health
.\scripts\verify-login.ps1
```

## 8) Troubleshooting

| Issue | Fix |
| --- | --- |
| No data on dashboards | Start Prometheus; use molab-prometheus on shared net |
| Wrong password | Align .env with ACCESS.example and recreate container |
| Prometheus network missing | start.ps1 or start prometheus stack |

## 9) Backup

`.\scripts\backup.ps1`

## 10) Definition of Done

- [ ] `/api/health` → database ok
- [ ] Login succeeds
- [ ] Prometheus datasource green when Prom is up

**Lab-only credentials** — change passwords before any non-lab use.
