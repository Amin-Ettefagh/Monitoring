# Install victoriametrics — MOLAB Lab (English)

> Persian twin: [`installation.md`](./installation.md) · Master guide: [`docs/en/INSTALLATION-MASTER-GUIDE.md`](../../docs/en/INSTALLATION-MASTER-GUIDE.md) · Credentials: [`ACCESS.example.md`](../../ACCESS.example.md)

## 1) Intro

Prometheus-compatible TSDB + `vmagent` for scrape and remote write. Retention in command: **15d**.



## 2) Prerequisites

| Resource | Lab value |
| --- | --- |
| RAM | VM 768M + vmagent 256M |
| Port | `8428` |
| Networks | `molab_demo_net`, `molab_prometheus_net` |

## 3) Pinned images

| Service | Image |
| --- | --- |
| victoriametrics | victoriametrics/victoria-metrics:v1.108.1 |
| vmagent | victoriametrics/vmagent:v1.108.1 |

## 4) `.env`

```powershell
cd victoriametrics
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| VM_HTTP_PORT | 8428 |
| DEMO_NETWORK | molab_demo_net |
| COMPOSE_PROJECT_NAME | molab-vm |

## 5) Start / Stop / Health

```text
start.ps1 / health-check.ps1 / stop.ps1 / backup.ps1
```

```powershell
cd ..\shared-demo-app
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 }

cd ..\victoriametrics
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
```

## 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| VMUI | http://127.0.0.1:8428/vmui | — | no auth |
| Health | http://127.0.0.1:8428/health | — | no auth |

## 7) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:8428/health -UseBasicParsing
```

## 8) Troubleshooting

| Issue | Fix |
| --- | --- |
| Empty vmui | Wait for scrape; check configs scrape.yml |
| Prom network missing | Start prometheus first |

## 9) Backup

`.\scripts\backup.ps1`

## 10) Definition of Done

- [ ] `/health` OK
- [ ] vmagent remote write active; data in vmui

**Lab-only credentials** — change passwords before any non-lab use.
