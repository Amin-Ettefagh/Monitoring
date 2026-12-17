# Install uptime-kuma — MOLAB Lab (English)

> Persian twin: [`installation.md`](./installation.md) · Master guide: [`docs/en/INSTALLATION-MASTER-GUIDE.md`](../../docs/en/INSTALLATION-MASTER-GUIDE.md) · Credentials: [`ACCESS.example.md`](../../ACCESS.example.md)

## 1) Intro

Lightweight uptime monitoring and status page; good for HTTP checks against Demo Nginx/API.



## 2) Prerequisites

| Resource | Lab value |
| --- | --- |
| RAM | limit 384M |
| Port | `23001` |
| Network | `molab_demo_net` (external) |

## 3) Pinned images

| Service | Image |
| --- | --- |
| uptime-kuma | louislam/uptime-kuma:1.23.16 |

## 4) `.env`

```powershell
cd uptime-kuma
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| UPTIME_KUMA_PORT | 23001 |
| KUMA_ADMIN_USER | admin |
| KUMA_ADMIN_PASSWORD | Molab_Kuma_9x!Qp72 |

## 5) Start / Stop / Health

```text
start.ps1 / bootstrap-kuma.ps1 (optional) / health-check.ps1 / stop.ps1 / backup.ps1
```

```powershell
cd ..\shared-demo-app
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 }

cd ..\uptime-kuma
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
```

## 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Uptime Kuma | http://127.0.0.1:23001 | first login / admin | Molab_Kuma_9x!Qp72 (suggested) |

## 7) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:23001 -UseBasicParsing
```

## 8) Troubleshooting

| Issue | Fix |
| --- | --- |
| Setup page repeats | Do not wipe molab_uptime_kuma_data; or re-run bootstrap |
| Monitor red | Demo must be up on 28081/28000 |

## 9) Backup

`.\scripts\backup.ps1`

## 10) Definition of Done

- [ ] Container healthcheck OK
- [ ] At least one HTTP monitor to Demo (28081) green

**Lab-only credentials** — change passwords before any non-lab use.
