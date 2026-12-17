# Install loki — MOLAB Lab (English)

> Persian twin: [`installation.md`](./installation.md) · Master guide: [`docs/en/INSTALLATION-MASTER-GUIDE.md`](../../docs/en/INSTALLATION-MASTER-GUIDE.md) · Credentials: [`ACCESS.example.md`](../../ACCESS.example.md)

## 1) Intro

Log store (Loki) + container log collection with Promtail; Explore via Grafana.



## 2) Prerequisites

| Resource | Lab value |
| --- | --- |
| RAM | Loki 768M + Promtail 256M |
| Host port | `23100` → container `3100` |
| Network | `molab_demo_net`; join `molab_grafana_net` |
| Other | Read-only Docker socket for Promtail |

## 3) Pinned images

| Service | Image |
| --- | --- |
| loki | grafana/loki:3.3.2 |
| promtail | grafana/promtail:3.3.2 |

## 4) `.env`

```powershell
cd loki
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| LOKI_HTTP_PORT | 23100 (host port pinned in compose) |
| DEMO_NETWORK | molab_demo_net |
| COMPOSE_PROJECT_NAME | molab-loki |

## 5) Start / Stop / Health

```text
start.ps1 / health-check.ps1 / send-query.ps1 / stop.ps1 / backup.ps1
```

```powershell
cd ..\shared-demo-app
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 }

cd ..\loki
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
```

## 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Loki ready | http://127.0.0.1:23100/ready | — | no auth |
| Grafana Explore → Loki | via Grafana account | — | — |

## 7) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:23100/ready -UseBasicParsing
.\scripts\send-query.ps1
```

## 8) Troubleshooting

| Issue | Fix |
| --- | --- |
| Promtail without logs | Labels in promtail-config |
| Grafana cannot reach Loki | Both stacks up; shared molab_grafana_net |

## 9) Backup

`.\scripts\backup.ps1`

## 10) Definition of Done

- [ ] `/ready` reports ready
- [ ] Log query works in Grafana Explore

**Lab-only credentials** — change passwords before any non-lab use.
