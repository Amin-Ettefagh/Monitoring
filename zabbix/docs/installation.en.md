# Install zabbix — MOLAB Lab (English)

> Persian twin: [`installation.md`](./installation.md) · Master guide: [`docs/en/INSTALLATION-MASTER-GUIDE.md`](../../docs/en/INSTALLATION-MASTER-GUIDE.md) · Credentials: [`ACCESS.example.md`](../../ACCESS.example.md)

## 1) Intro

Classic infrastructure monitoring: Server + Web (Nginx/PHP) + PostgreSQL + two Agent2 instances (lab host and demo-adjacent).



## 2) Prerequisites

| Resource | Lab value |
| --- | --- |
| RAM | practical ~2 GB (compose limits up to ~3+ GB) |
| Disk | ~3 GB |
| Ports | `28080` (Web), `28051` (Server trap) |
| Dependency | **`molab_demo_net` must exist** |

## 3) Pinned images

| Service | Image |
| --- | --- |
| zabbix-postgres | postgres:16.6-alpine |
| zabbix-server | zabbix/zabbix-server-pgsql:alpine-7.0.9 |
| zabbix-web | zabbix/zabbix-web-nginx-pgsql:alpine-7.0.9 |
| agents | zabbix/zabbix-agent2:alpine-7.0.9 |

## 4) `.env`

```powershell
cd zabbix
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| POSTGRES_USER / PASSWORD / DB | internal Zabbix DB |
| ZABBIX_WEB_PORT / ZABBIX_SERVER_PORT | 28080 / 28051 |
| ZABBIX_ADMIN_USER / PASSWORD | Admin / Molab_Secure_9x!Qp72 |
| PHP_TZ | Asia/Tehran |
| DEMO_NETWORK | molab_demo_net |

## 5) Start / Stop / Health

```text
start.ps1 → bootstrap-zabbix.ps1 → health-check.ps1 / test-scenarios.ps1 / stop.ps1 / backup.ps1
```

```powershell
cd ..\shared-demo-app
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 }

cd ..\zabbix
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
```

## 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Zabbix Web | http://127.0.0.1:28080 | Admin | Molab_Secure_9x!Qp72 |
| Zabbix Server trap | 127.0.0.1:28051 | — | — |

## 7) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:28080/ -UseBasicParsing
docker exec molab-zabbix-agent zabbix_agent2 -t agent.ping
```

## 8) Troubleshooting

| Issue | Fix |
| --- | --- |
| molab_demo_net not found | Start shared-demo-app first |
| Web slow to come up | Long start_period; check server/web logs |
| Agent ping fails | Hostname and ServerActive in agent configs |

## 9) Backup

`.\scripts\backup.ps1` (`.sh` also available)

## 10) Definition of Done

- [ ] UI opens and login succeeds
- [ ] Both agents return `agent.ping = 1`
- [ ] Demo-related host/item has data after bootstrap

**Lab-only credentials** — change passwords before any non-lab use.
