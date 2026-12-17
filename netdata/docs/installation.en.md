# Install netdata — MOLAB Lab (English)

> Persian twin: [`installation.md`](./installation.md) · Master guide: [`docs/en/INSTALLATION-MASTER-GUIDE.md`](../../docs/en/INSTALLATION-MASTER-GUIDE.md) · Credentials: [`ACCESS.example.md`](../../ACCESS.example.md)

## 1) Intro

Real-time host/container monitoring dashboard for the lab machine and Docker Desktop namespace (subject to mount visibility).



## 2) Prerequisites

| Resource | Lab value |
| --- | --- |
| RAM | ~512M–1 GB depending on collectors |
| Host port | `28199` |
| Network | `molab_demo_net` |

## 3) Pinned images

| Service | Image |
| --- | --- |
| netdata | netdata/netdata:v2.2.6 |

## 4) `.env`

```powershell
cd netdata
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| NETDATA_PORT | 28199 |
| DEMO_NETWORK | molab_demo_net |

## 5) Start / Stop / Health

```text
`docker compose up -d` (or scripts if present)
```

```powershell
cd ..\shared-demo-app
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 }

cd ..\netdata
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
```

## 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Netdata | http://127.0.0.1:28199 | — | no auth |

## 7) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:28199/api/v1/info -UseBasicParsing
```

## 8) Troubleshooting

| Issue | Fix |
| --- | --- |
| Limited host metrics on Docker Desktop | Expected — WSL2/Desktop mount limits |
| Port busy | Change NETDATA_PORT or free 28199 |

## 9) Backup

Config in compose; ephemeral charts are live

## 10) Definition of Done

- [ ] `/api/v1/info` OK
- [ ] Dashboard loads
- [ ] CPU/mem charts move under Demo load

**Lab-only credentials** — change passwords before any non-lab use.
