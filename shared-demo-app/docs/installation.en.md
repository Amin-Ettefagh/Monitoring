# Install shared-demo-app — MOLAB Lab (English)

> Persian twin: [`installation.md`](./installation.md) · Master guide: [`docs/en/INSTALLATION-MASTER-GUIDE.md`](../../docs/en/INSTALLATION-MASTER-GUIDE.md) · Credentials: [`ACCESS.example.md`](../../ACCESS.example.md)

## 1) Intro

Shared lab target: FastAPI, Worker, PostgreSQL, Redis, RabbitMQ, Nginx, and Load Generator. Creates Docker network **`molab_demo_net`** used by almost every other stack.



## 2) Prerequisites

| Resource | Lab value |
| --- | --- |
| RAM (compose limits) | ~2.3 GB upper bound; practical ~1.5–2 GB |
| Disk | ~2 GB (build images + volumes) |
| Host ports | `28000`, `28081`, `25433`, `26379`, `25672`, `25671` |
| Network | creates `molab_demo_net` |

## 3) Pinned images

| Service | Image |
| --- | --- |
| postgres | postgres:16.6-alpine |
| redis | redis:7.4.2-alpine |
| rabbitmq | rabbitmq:3.13.7-management-alpine |
| api | molab-demo-api:1.0.0 (build `./app`) |
| worker | molab-demo-worker:1.0.0 (build `./worker`) |
| nginx | nginx:1.27.3-alpine |
| loadgen | curlimages/curl:8.11.1 |

## 4) `.env`

```powershell
cd shared-demo-app
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| COMPOSE_PROJECT_NAME | molab-demo |
| POSTGRES_DB / USER / PASSWORD | demo / demo_user / ChangeMe_Demo_Pg_2026! |
| POSTGRES_PORT | 25433 |
| REDIS_PASSWORD / REDIS_PORT | ChangeMe_Demo_Redis_2026! / 26379 |
| RABBITMQ_USER / PASSWORD | demo_mq / ChangeMe_Demo_Mq_2026! |
| RABBITMQ_PORT / AMQP_PORT | 25672 / 25671 |
| API_PORT / NGINX_PORT | 28000 / 28081 |
| API_SECRET | ChangeMe_Demo_ApiSecret_2026! |

## 5) Start / Stop / Health

```text
start.ps1 (docker compose up -d --build) / health-check.ps1 / stop.ps1 / backup.ps1
```

```powershell
cd ..\shared-demo-app
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 }

cd ..\shared-demo-app
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
```

## 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Demo API | http://127.0.0.1:28000 | — | — |
| Demo Nginx | http://127.0.0.1:28081 | — | — |
| RabbitMQ Mgmt | http://127.0.0.1:25672 | demo_mq | from .env / ACCESS.example |
| Postgres | 127.0.0.1:25433 | demo_user | from .env / ACCESS.example |
| Redis | 127.0.0.1:26379 | — | from .env / ACCESS.example |

## 7) Smoke test

```powershell
Invoke-RestMethod http://127.0.0.1:28000/health
Invoke-RestMethod http://127.0.0.1:28081/health
docker network ls | Select-String molab_demo_net
```

## 8) Troubleshooting

| Issue | Fix |
| --- | --- |
| API/Worker build fails | Docker Desktop + BuildKit; check `app/` and `worker/` |
| Port in use | `netstat -ano | findstr :28000` and free the process |
| Other stacks: molab_demo_net not found | Start this stack first |

## 9) Backup

`.\scripts\backup.ps1` → pg_dump to `backups/demo-pg-<timestamp>.sql`

## 10) Definition of Done

- [ ] `docker compose ps` shows healthy/running services
- [ ] `/health` OK on API and Nginx
- [ ] `molab_demo_net` visible in `docker network ls`

**Lab-only credentials** — change passwords before any non-lab use.
