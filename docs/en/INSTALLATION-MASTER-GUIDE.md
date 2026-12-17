# Installation Master Guide — MOLAB Lab

> **Repository:** [https://github.com/Amin-Ettefagh/Monitoring](https://github.com/Amin-Ettefagh/Monitoring)  
> **Access / credentials (lab placeholders):** [`ACCESS.example.md`](../../ACCESS.example.md)  
> **Wave start all stacks:** `.\scripts\start-all.ps1` (from repo root)  
> **Language:** English — PowerShell commands for Windows Lab  
> **Persian twin:** [`docs/fa/INSTALLATION-MASTER-GUIDE.md`](../fa/INSTALLATION-MASTER-GUIDE.md)

This document covers **every tool folder** using real `docker-compose.yml`, `.env.example`, and `scripts/` values. **Image tags and host ports are not guessed** — they match the pinned Compose files.

`nagios` is in wave 2 and `thanos` / `tempo` in wave 3 of `scripts/start-all.ps1`. `dozzle` / `netdata` are wave 2; `sentry` / `skywalking` are wave 5.

---

## Contents

1. [shared-demo-app](#1-shared-demo-app)
2. [zabbix](#2-zabbix)
3. [prometheus](#3-prometheus)
4. [blackbox-exporter](#4-blackbox-exporter)
5. [exporters (Postgres + Redis)](#5-exporters-postgres--redis)
6. [grafana](#6-grafana)
7. [uptime-kuma](#7-uptime-kuma)
8. [loki](#8-loki)
9. [jaeger](#9-jaeger)
10. [zipkin](#10-zipkin)
11. [victoriametrics](#11-victoriametrics)
12. [influxdb](#12-influxdb)
13. [opentelemetry](#13-opentelemetry)
14. [elastic-stack](#14-elastic-stack)
15. [signoz](#15-signoz)
16. [uptrace](#16-uptrace)
17. [prtg](#17-prtg)
18. [nagios](#18-nagios)
19. [thanos](#19-thanos)
20. [sentry (GlitchTip — Sentry-compatible)](#20-sentry-glitchtip--sentry-compatible)
21. [netdata](#21-netdata)
22. [tempo](#22-tempo)
23. [skywalking](#23-skywalking)
24. [dozzle](#24-dozzle)

---

## General lab prerequisites

| Item | Value |
|---|---|
| OS | Windows 10/11 + Docker Desktop |
| Docker Engine | ≥ 24 |
| Docker Compose | ≥ 2.20 (plugin `docker compose`) |
| Free RAM | ≥ 8 GB for Demo + a few medium stacks; run heavy stacks (ELK/SigNoz/Uptrace) separately |
| Free disk | ≥ 15 GB for images and volumes |
| Ports | Lab range mainly `28xxx` / `29xxx` / `23xxx`; bind on `127.0.0.1` |

Environment details: [`PHASE0-ENVIRONMENT-REPORT.md`](../../PHASE0-ENVIRONMENT-REPORT.md)

---

## Dependency order (summary)

```mermaid
flowchart TD
  demo[shared-demo-app] --> prom[prometheus]
  demo --> bb[blackbox]
  demo --> exp[exporters]
  demo --> zbx[zabbix]
  demo --> others[jaeger zipkin kuma influx nagios dozzle netdata]
  prom --> graf[grafana]
  prom --> bb
  prom --> exp
  prom --> vm[victoriametrics]
  prom --> thanos[thanos]
  graf --> loki[loki]
  graf --> tempo[tempo]
  jaeger --> otel[opentelemetry]
  demo --> heavy[elastic signoz uptrace sentry skywalking]
```

| Wave (`start-all.ps1`) | Stacks | External networks required |
|---|---|---|
| 0 | `shared-demo-app` | — (creates `molab_demo_net`) |
| 1 | `prometheus` | `molab_demo_net` |
| 2 | blackbox, exporters, zabbix, jaeger, zipkin, uptime-kuma, influxdb, nagios, dozzle, netdata | `molab_demo_net` |
| 3 | grafana, loki, victoriametrics, thanos, tempo | `molab_demo_net`, `molab_prometheus_net` / grafana net |
| 4 | opentelemetry | `molab_demo_net`, `molab_jaeger_net` |
| 5 | elastic-stack, signoz, uptrace, sentry, skywalking | `molab_demo_net` |

```powershell
# from repo root
.\scripts\start-all.ps1
```

---

## 1. shared-demo-app

### 1) Short intro
Shared lab target: FastAPI, Worker, PostgreSQL, Redis, RabbitMQ, Nginx, and Load Generator. Creates Docker network **`molab_demo_net`** used by almost every other stack.

### 2) Prerequisites (from Compose / docs)

| Resource | Lab value |
| --- | --- |
| RAM (compose limits) | ~2.3 GB upper bound; practical ~1.5–2 GB |
| Disk | ~2 GB (build images + volumes) |
| Host ports | `28000`, `28081`, `25433`, `26379`, `25672`, `25671` |
| Network | creates `molab_demo_net` |

### 3) Pinned images (`docker-compose.yml`)

| Service | Image |
| --- | --- |
| postgres | postgres:16.6-alpine |
| redis | redis:7.4.2-alpine |
| rabbitmq | rabbitmq:3.13.7-management-alpine |
| api | molab-demo-api:1.0.0 (build `./app`) |
| worker | molab-demo-worker:1.0.0 (build `./worker`) |
| nginx | nginx:1.27.3-alpine |
| loadgen | curlimages/curl:8.11.1 |

### 4) `.env`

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

Credential alignment: [`ACCESS.example.md`](../../ACCESS.example.md)

### 5) Start / Stop / Health

```text
start.ps1 (docker compose up -d --build) / health-check.ps1 / stop.ps1 / backup.ps1
```

```powershell
cd shared-demo-app
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
if (Test-Path .\scripts\stop.ps1) { .\scripts\stop.ps1 } else { docker compose down }
```

### 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Demo API | http://127.0.0.1:28000 | — | — |
| Demo Nginx | http://127.0.0.1:28081 | — | — |
| RabbitMQ Mgmt | http://127.0.0.1:25672 | demo_mq | from .env / ACCESS.example |
| Postgres | 127.0.0.1:25433 | demo_user | from .env / ACCESS.example |
| Redis | 127.0.0.1:26379 | — | from .env / ACCESS.example |

### 7) Smoke test (PowerShell)

```powershell
Invoke-RestMethod http://127.0.0.1:28000/health
Invoke-RestMethod http://127.0.0.1:28081/health
docker network ls | Select-String molab_demo_net
```

### 8) Common issues

| Issue | Fix |
| --- | --- |
| API/Worker build fails | Docker Desktop + BuildKit; check `app/` and `worker/` |
| Port in use | `netstat -ano | findstr :28000` and free the process |
| Other stacks: molab_demo_net not found | Start this stack first |

### 9) Backup

`.\scripts\backup.ps1` → pg_dump to `backups/demo-pg-<timestamp>.sql`

### 10) Definition of Done

- [ ] `docker compose ps` shows healthy/running services
- [ ] `/health` OK on API and Nginx
- [ ] `molab_demo_net` visible in `docker network ls`

Folder docs: [`shared-demo-app/docs/installation.en.md`](../../shared-demo-app/docs/installation.en.md)

---

## 2. zabbix

### 1) Short intro
Classic infrastructure monitoring: Server + Web (Nginx/PHP) + PostgreSQL + two Agent2 instances (lab host and demo-adjacent).

### 2) Prerequisites (from Compose / docs)

| Resource | Lab value |
| --- | --- |
| RAM | practical ~2 GB (compose limits up to ~3+ GB) |
| Disk | ~3 GB |
| Ports | `28080` (Web), `28051` (Server trap) |
| Dependency | **`molab_demo_net` must exist** |

### 3) Pinned images (`docker-compose.yml`)

| Service | Image |
| --- | --- |
| zabbix-postgres | postgres:16.6-alpine |
| zabbix-server | zabbix/zabbix-server-pgsql:alpine-7.0.9 |
| zabbix-web | zabbix/zabbix-web-nginx-pgsql:alpine-7.0.9 |
| agents | zabbix/zabbix-agent2:alpine-7.0.9 |

### 4) `.env`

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

Credential alignment: [`ACCESS.example.md`](../../ACCESS.example.md)

### 5) Start / Stop / Health

```text
start.ps1 → bootstrap-zabbix.ps1 → health-check.ps1 / test-scenarios.ps1 / stop.ps1 / backup.ps1
```

```powershell
cd zabbix
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
if (Test-Path .\scripts\stop.ps1) { .\scripts\stop.ps1 } else { docker compose down }
```

### 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Zabbix Web | http://127.0.0.1:28080 | Admin | Molab_Secure_9x!Qp72 |
| Zabbix Server trap | 127.0.0.1:28051 | — | — |

### 7) Smoke test (PowerShell)

```powershell
Invoke-WebRequest http://127.0.0.1:28080/ -UseBasicParsing
docker exec molab-zabbix-agent zabbix_agent2 -t agent.ping
```

### 8) Common issues

| Issue | Fix |
| --- | --- |
| molab_demo_net not found | Start shared-demo-app first |
| Web slow to come up | Long start_period; check server/web logs |
| Agent ping fails | Hostname and ServerActive in agent configs |

### 9) Backup

`.\scripts\backup.ps1` (`.sh` also available)

### 10) Definition of Done

- [ ] UI opens and login succeeds
- [ ] Both agents return `agent.ping = 1`
- [ ] Demo-related host/item has data after bootstrap

Folder docs: [`zabbix/docs/installation.en.md`](../../zabbix/docs/installation.en.md)

---

## 3. prometheus

### 1) Short intro
Metrics collection with Alertmanager, Node Exporter, and cAdvisor. Creates **`molab_prometheus_net`**. Default retention: `PROMETHEUS_RETENTION=15d`.

### 2) Prerequisites (from Compose / docs)

| Resource | Lab value |
| --- | --- |
| RAM | ~1–1.5 GB |
| Disk | ~2 GB volume |
| Host ports | `29090`, `29093`, `28082` |
| Dependency | `molab_demo_net`; Blackbox recommended for full scrape |

### 3) Pinned images (`docker-compose.yml`)

| Service | Image |
| --- | --- |
| prometheus | prom/prometheus:v2.55.1 |
| alertmanager | prom/alertmanager:v0.27.0 |
| node-exporter | prom/node-exporter:v1.8.2 |
| cadvisor | gcr.io/cadvisor/cadvisor:v0.49.1 |

### 4) `.env`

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

Credential alignment: [`ACCESS.example.md`](../../ACCESS.example.md)

### 5) Start / Stop / Health

```text
start.ps1 / health-check.ps1 / stop.ps1 / backup.ps1
```

```powershell
cd prometheus
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
if (Test-Path .\scripts\stop.ps1) { .\scripts\stop.ps1 } else { docker compose down }
```

### 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Prometheus | http://127.0.0.1:29090 | — | no auth |
| Targets | http://127.0.0.1:29090/targets | — | — |
| Alertmanager | http://127.0.0.1:29093 | — | no auth |
| cAdvisor | http://127.0.0.1:28082 | — | no auth |

### 7) Smoke test (PowerShell)

```powershell
Invoke-WebRequest http://127.0.0.1:29090/-/healthy -UseBasicParsing
Invoke-RestMethod http://127.0.0.1:29090/api/v1/targets
Invoke-WebRequest http://127.0.0.1:29093/-/healthy -UseBasicParsing
```

### 8) Common issues

| Issue | Fix |
| --- | --- |
| Blackbox target down | Start blackbox-exporter |
| Demo scrape fail | Check demo and shared network |
| Empty volume after wipe | Run backup.ps1 before removing volumes |

### 9) Backup

`.\scripts\backup.ps1`

### 10) Definition of Done

- [ ] `/-/healthy` for Prometheus and Alertmanager
- [ ] Key targets (demo / blackbox / cadvisor) in acceptable state
- [ ] `molab_prometheus_net` exists

Folder docs: [`prometheus/docs/installation.en.md`](../../prometheus/docs/installation.en.md)

---

## 4. blackbox-exporter

### 1) Short intro
HTTP/TCP/ICMP probe exporter for Prometheus; probes Demo API/Nginx from outside the app containers.

### 2) Prerequisites (from Compose / docs)

| Resource | Lab value |
| --- | --- |
| RAM | limit 128M |
| Host port | `29115` |
| Networks | `molab_demo_net` + `molab_prometheus_net` (external) |
| Dependency | Demo running; Prometheus preferred for scrape |

### 3) Pinned images (`docker-compose.yml`)

| Service | Image |
| --- | --- |
| blackbox | prom/blackbox-exporter:v0.25.0 |

### 4) `.env`

```powershell
cd blackbox-exporter
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| BLACKBOX_PORT | 29115 |
| DEMO_NETWORK | molab_demo_net |
| COMPOSE_PROJECT_NAME | molab-blackbox |

Credential alignment: [`ACCESS.example.md`](../../ACCESS.example.md)

### 5) Start / Stop / Health

```text
start.ps1 / health-check.ps1 / stop.ps1 / backup.ps1
```

```powershell
cd blackbox-exporter
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
if (Test-Path .\scripts\stop.ps1) { .\scripts\stop.ps1 } else { docker compose down }
```

### 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Metrics | http://127.0.0.1:29115/metrics | — | no auth |
| In-network | molab-blackbox:9115 | — | — |

### 7) Smoke test (PowerShell)

```powershell
Invoke-WebRequest http://127.0.0.1:29115/metrics -UseBasicParsing
Invoke-WebRequest "http://127.0.0.1:29115/probe?target=http://molab-demo-nginx&module=http_2xx" -UseBasicParsing
```

### 8) Common issues

| Issue | Fix |
| --- | --- |
| External network missing | Start Demo and/or Prometheus first |
| Stopping Blackbox → red Prom target | Expected; start again |

### 9) Backup

`.\scripts\backup.ps1` (mostly configs)

### 10) Definition of Done

- [ ] `/metrics` returns 200
- [ ] Blackbox job UP in Prometheus

Folder docs: [`blackbox-exporter/docs/installation.en.md`](../../blackbox-exporter/docs/installation.en.md)

---

## 5. exporters (Postgres + Redis)

### 1) Short intro
Complementary exporters for Demo **Postgres** and **Redis** metrics scraped by Prometheus.

### 2) Prerequisites (from Compose / docs)

| Resource | Lab value |
| --- | --- |
| RAM | ~256M (128M limit each) |
| Host ports | `29187` (postgres), `29121` (redis) |
| Networks | `molab_demo_net` + `molab_prometheus_net` |
| Dependency | shared-demo-app and prometheus |

### 3) Pinned images (`docker-compose.yml`)

| Service | Image |
| --- | --- |
| postgres-exporter | prometheuscommunity/postgres-exporter:v0.17.1 |
| redis-exporter | oliver006/redis_exporter:v1.74.0-alpine |

### 4) `.env`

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

Credential alignment: [`ACCESS.example.md`](../../ACCESS.example.md)

### 5) Start / Stop / Health

```text
start.ps1 / health-check.ps1 / stop.ps1 / backup.ps1
```

```powershell
cd exporters
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
if (Test-Path .\scripts\stop.ps1) { .\scripts\stop.ps1 } else { docker compose down }
```

### 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Postgres exporter | http://127.0.0.1:29187/metrics | — | no auth |
| Redis exporter | http://127.0.0.1:29121/metrics | — | no auth |

### 7) Smoke test (PowerShell)

```powershell
Invoke-WebRequest http://127.0.0.1:29187/metrics -UseBasicParsing
Invoke-WebRequest http://127.0.0.1:29121/metrics -UseBasicParsing
```

### 8) Common issues

| Issue | Fix |
| --- | --- |
| External network missing | Start Demo and Prometheus first |
| Scrape fail | Check ACCESS.example passwords and demo container health |

### 9) Backup

`.\scripts\backup.ps1` (config only)

### 10) Definition of Done

- [ ] Both `/metrics` return 200
- [ ] postgres-exporter and redis-exporter jobs UP

Folder docs: [`exporters/docs/installation.en.md`](../../exporters/docs/installation.en.md)

---

## 6. grafana

### 1) Short intro
Visualization and Explore layer; Prometheus datasource via provisioning; Loki/Jaeger when those stacks are up.

### 2) Prerequisites (from Compose / docs)

| Resource | Lab value |
| --- | --- |
| RAM | limit 512M |
| Port | `23000` |
| Networks | `molab_demo_net`, `molab_prometheus_net` |
| Logical dependency | Prometheus for dashboard data |

### 3) Pinned images (`docker-compose.yml`)

| Service | Image |
| --- | --- |
| grafana | grafana/grafana:11.4.0 |

### 4) `.env`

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

Credential alignment: [`ACCESS.example.md`](../../ACCESS.example.md)

### 5) Start / Stop / Health

```text
start.ps1 / health-check.ps1 / verify-login.ps1 / stop.ps1 / backup.ps1
```

```powershell
cd grafana
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
if (Test-Path .\scripts\stop.ps1) { .\scripts\stop.ps1 } else { docker compose down }
```

### 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Grafana | http://127.0.0.1:23000 | admin | Molab_Graf_9x!Qp72 |

### 7) Smoke test (PowerShell)

```powershell
Invoke-RestMethod http://127.0.0.1:23000/api/health
.\scripts\verify-login.ps1
```

### 8) Common issues

| Issue | Fix |
| --- | --- |
| No data on dashboards | Start Prometheus; use molab-prometheus on shared net |
| Wrong password | Align .env with ACCESS.example and recreate container |
| Prometheus network missing | start.ps1 or start prometheus stack |

### 9) Backup

`.\scripts\backup.ps1`

### 10) Definition of Done

- [ ] `/api/health` → database ok
- [ ] Login succeeds
- [ ] Prometheus datasource green when Prom is up

Folder docs: [`grafana/docs/installation.en.md`](../../grafana/docs/installation.en.md)

---

## 7. uptime-kuma

### 1) Short intro
Lightweight uptime monitoring and status page; good for HTTP checks against Demo Nginx/API.

### 2) Prerequisites (from Compose / docs)

| Resource | Lab value |
| --- | --- |
| RAM | limit 384M |
| Port | `23001` |
| Network | `molab_demo_net` (external) |

### 3) Pinned images (`docker-compose.yml`)

| Service | Image |
| --- | --- |
| uptime-kuma | louislam/uptime-kuma:1.23.16 |

### 4) `.env`

```powershell
cd uptime-kuma
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| UPTIME_KUMA_PORT | 23001 |
| KUMA_ADMIN_USER | admin |
| KUMA_ADMIN_PASSWORD | Molab_Kuma_9x!Qp72 |

Credential alignment: [`ACCESS.example.md`](../../ACCESS.example.md)

### 5) Start / Stop / Health

```text
start.ps1 / bootstrap-kuma.ps1 (optional) / health-check.ps1 / stop.ps1 / backup.ps1
```

```powershell
cd uptime-kuma
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
if (Test-Path .\scripts\stop.ps1) { .\scripts\stop.ps1 } else { docker compose down }
```

### 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Uptime Kuma | http://127.0.0.1:23001 | first login / admin | Molab_Kuma_9x!Qp72 (suggested) |

### 7) Smoke test (PowerShell)

```powershell
Invoke-WebRequest http://127.0.0.1:23001 -UseBasicParsing
```

### 8) Common issues

| Issue | Fix |
| --- | --- |
| Setup page repeats | Do not wipe molab_uptime_kuma_data; or re-run bootstrap |
| Monitor red | Demo must be up on 28081/28000 |

### 9) Backup

`.\scripts\backup.ps1`

### 10) Definition of Done

- [ ] Container healthcheck OK
- [ ] At least one HTTP monitor to Demo (28081) green

Folder docs: [`uptime-kuma/docs/installation.en.md`](../../uptime-kuma/docs/installation.en.md)

---

## 8. loki

### 1) Short intro
Log store (Loki) + container log collection with Promtail; Explore via Grafana.

### 2) Prerequisites (from Compose / docs)

| Resource | Lab value |
| --- | --- |
| RAM | Loki 768M + Promtail 256M |
| Host port | `23100` → container `3100` |
| Network | `molab_demo_net`; join `molab_grafana_net` |
| Other | Read-only Docker socket for Promtail |

### 3) Pinned images (`docker-compose.yml`)

| Service | Image |
| --- | --- |
| loki | grafana/loki:3.3.2 |
| promtail | grafana/promtail:3.3.2 |

### 4) `.env`

```powershell
cd loki
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| LOKI_HTTP_PORT | 23100 (host port pinned in compose) |
| DEMO_NETWORK | molab_demo_net |
| COMPOSE_PROJECT_NAME | molab-loki |

Credential alignment: [`ACCESS.example.md`](../../ACCESS.example.md)

### 5) Start / Stop / Health

```text
start.ps1 / health-check.ps1 / send-query.ps1 / stop.ps1 / backup.ps1
```

```powershell
cd loki
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
if (Test-Path .\scripts\stop.ps1) { .\scripts\stop.ps1 } else { docker compose down }
```

### 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Loki ready | http://127.0.0.1:23100/ready | — | no auth |
| Grafana Explore → Loki | via Grafana account | — | — |

### 7) Smoke test (PowerShell)

```powershell
Invoke-WebRequest http://127.0.0.1:23100/ready -UseBasicParsing
.\scripts\send-query.ps1
```

### 8) Common issues

| Issue | Fix |
| --- | --- |
| Promtail without logs | Labels in promtail-config |
| Grafana cannot reach Loki | Both stacks up; shared molab_grafana_net |

### 9) Backup

`.\scripts\backup.ps1`

### 10) Definition of Done

- [ ] `/ready` reports ready
- [ ] Log query works in Grafana Explore

Folder docs: [`loki/docs/installation.en.md`](../../loki/docs/installation.en.md)

---

## 9. jaeger

### 1) Short intro
All-in-one tracing with in-memory storage; `tracegen` sends sample data. OTLP on remapped lab host ports (to avoid colliding with OTel Collector).

### 2) Prerequisites (from Compose / docs)

| Resource | Lab value |
| --- | --- |
| RAM | limit 512M (+64M tracegen) |
| Ports | `16686`, `14317`, `14318`, `14268` |
| Network | `molab_demo_net`; creates `molab_jaeger_net` |

### 3) Pinned images (`docker-compose.yml`)

| Service | Image |
| --- | --- |
| jaeger | jaegertracing/all-in-one:1.62.0 |
| tracegen | jaegertracing/jaeger-tracegen:1.62.0 |

### 4) `.env`

```powershell
cd jaeger
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| JAEGER_UI_PORT | 16686 |
| JAEGER_OTLP_GRPC_PORT | 14317 |
| JAEGER_OTLP_HTTP_PORT | 14318 |
| TRACEGEN_OTLP_ENDPOINT | http://molab-jaeger:4317 |
| DEMO_NETWORK | molab_demo_net |

Credential alignment: [`ACCESS.example.md`](../../ACCESS.example.md)

### 5) Start / Stop / Health

```text
start.ps1 / health-check.ps1 / stop.ps1 / backup.ps1
```

```powershell
cd jaeger
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
if (Test-Path .\scripts\stop.ps1) { .\scripts\stop.ps1 } else { docker compose down }
```

### 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Jaeger UI | http://127.0.0.1:16686 | — | no auth |
| OTLP gRPC/HTTP | 127.0.0.1:14317 / 14318 | — | — |
| HTTP collector | 127.0.0.1:14268 | — | — |

### 7) Smoke test (PowerShell)

```powershell
Invoke-WebRequest http://127.0.0.1:16686/ -UseBasicParsing
```

### 8) Common issues

| Issue | Fix |
| --- | --- |
| Empty traces after restart | In-memory storage — expected |
| Port 4317 conflict | Use host 14317/24417, not 4317 |

### 9) Backup

`.\scripts\backup.ps1` (mostly configs; traces are in RAM)

### 10) Definition of Done

- [ ] UI opens
- [ ] At least one service with spans in UI

Folder docs: [`jaeger/docs/installation.en.md`](../../jaeger/docs/installation.en.md)

---

## 10. zipkin

### 1) Short intro
Lightweight tracing backend with UI; internal span-gen via curl for demo data. Storage: `mem`.

### 2) Prerequisites (from Compose / docs)

| Resource | Lab value |
| --- | --- |
| RAM | limit 384M (+64M span-gen) |
| Port | `9411` |
| Network | `molab_demo_net` |

### 3) Pinned images (`docker-compose.yml`)

| Service | Image |
| --- | --- |
| zipkin | openzipkin/zipkin:3.4.3 |
| zipkin-span-gen | curlimages/curl:8.11.1 |

### 4) `.env`

```powershell
cd zipkin
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| ZIPKIN_HTTP_PORT | 9411 |
| DEMO_NETWORK | molab_demo_net |
| COMPOSE_PROJECT_NAME | molab-zipkin |

Credential alignment: [`ACCESS.example.md`](../../ACCESS.example.md)

### 5) Start / Stop / Health

```text
start.ps1 / health-check.ps1 / send-demo-trace.ps1 / stop.ps1 (no dedicated backup.ps1)
```

```powershell
cd zipkin
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
if (Test-Path .\scripts\stop.ps1) { .\scripts\stop.ps1 } else { docker compose down }
```

### 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Zipkin | http://127.0.0.1:9411 | — | no auth |

### 7) Smoke test (PowerShell)

```powershell
Invoke-RestMethod http://127.0.0.1:9411/health
.\scripts\send-demo-trace.ps1
```

### 8) Common issues

| Issue | Fix |
| --- | --- |
| Empty traces | Run send-demo-trace.ps1 or wait for span-gen |
| Port 9411 busy | Free the conflicting process |

### 9) Backup

None (mem). Copy configs if needed.

### 10) Definition of Done

- [ ] `/health` → OK
- [ ] `molab-demo` (or similar) visible in UI

Folder docs: [`zipkin/docs/installation.en.md`](../../zipkin/docs/installation.en.md)

---

## 11. victoriametrics

### 1) Short intro
Prometheus-compatible TSDB + `vmagent` for scrape and remote write. Retention in command: **15d**.

### 2) Prerequisites (from Compose / docs)

| Resource | Lab value |
| --- | --- |
| RAM | VM 768M + vmagent 256M |
| Port | `8428` |
| Networks | `molab_demo_net`, `molab_prometheus_net` |

### 3) Pinned images (`docker-compose.yml`)

| Service | Image |
| --- | --- |
| victoriametrics | victoriametrics/victoria-metrics:v1.108.1 |
| vmagent | victoriametrics/vmagent:v1.108.1 |

### 4) `.env`

```powershell
cd victoriametrics
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| VM_HTTP_PORT | 8428 |
| DEMO_NETWORK | molab_demo_net |
| COMPOSE_PROJECT_NAME | molab-vm |

Credential alignment: [`ACCESS.example.md`](../../ACCESS.example.md)

### 5) Start / Stop / Health

```text
start.ps1 / health-check.ps1 / stop.ps1 / backup.ps1
```

```powershell
cd victoriametrics
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
if (Test-Path .\scripts\stop.ps1) { .\scripts\stop.ps1 } else { docker compose down }
```

### 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| VMUI | http://127.0.0.1:8428/vmui | — | no auth |
| Health | http://127.0.0.1:8428/health | — | no auth |

### 7) Smoke test (PowerShell)

```powershell
Invoke-WebRequest http://127.0.0.1:8428/health -UseBasicParsing
```

### 8) Common issues

| Issue | Fix |
| --- | --- |
| Empty vmui | Wait for scrape; check configs scrape.yml |
| Prom network missing | Start prometheus first |

### 9) Backup

`.\scripts\backup.ps1`

### 10) Definition of Done

- [ ] `/health` OK
- [ ] vmagent remote write active; data in vmui

Folder docs: [`victoriametrics/docs/installation.en.md`](../../victoriametrics/docs/installation.en.md)

---

## 12. influxdb

### 1) Short intro
InfluxDB 2.x as TSDB + Telegraf writing metrics into the lab bucket.

> `DOCKER_INFLUXDB_INIT_MODE=setup` runs once on an empty volume only.

### 2) Prerequisites (from Compose / docs)

| Resource | Lab value |
| --- | --- |
| RAM | Influx ~768M + Telegraf ~256M |
| Port | `8086` |
| Network | `molab_demo_net` |

### 3) Pinned images (`docker-compose.yml`)

| Service | Image |
| --- | --- |
| influxdb | influxdb:2.7.11 |
| telegraf | telegraf:1.32.3 |

### 4) `.env`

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

Credential alignment: [`ACCESS.example.md`](../../ACCESS.example.md)

### 5) Start / Stop / Health

```text
start.ps1 / health-check.ps1 / stop.ps1 (no backup.ps1 — manual volume/UI export)
```

```powershell
cd influxdb
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
if (Test-Path .\scripts\stop.ps1) { .\scripts\stop.ps1 } else { docker compose down }
```

### 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Influx UI | http://127.0.0.1:8086 | molab | Molab_Influx_9x!Qp72 |

### 7) Smoke test (PowerShell)

```powershell
Invoke-RestMethod http://127.0.0.1:8086/health
docker exec molab-influxdb influx ping
```

### 8) Common issues

| Issue | Fix |
| --- | --- |
| Repeated init / wrong token | Wipe molab_influx_data volume (lab data lost) |
| Telegraf not writing | Align token/bucket in Telegraf config with .env |

### 9) Backup

Manual volume tar or UI export

### 10) Definition of Done

- [ ] UI login succeeds
- [ ] bucket `metrics` has Telegraf data

Folder docs: [`influxdb/docs/installation.en.md`](../../influxdb/docs/installation.en.md)

---

## 13. opentelemetry

### 1) Short intro
OpenTelemetry Collector Contrib: receives OTLP on host and exports to sinks (including Jaeger) per `configs/application/otel-collector.yaml`.

> App endpoint example: `OTEL_EXPORTER_OTLP_ENDPOINT=http://127.0.0.1:24417`

### 2) Prerequisites (from Compose / docs)

| Resource | Lab value |
| --- | --- |
| RAM | limit 384M |
| Host ports | `24417`, `24418`, `28889` |
| Networks | `molab_demo_net`, **`molab_jaeger_net`** (Jaeger must be running) |

### 3) Pinned images (`docker-compose.yml`)

| Service | Image |
| --- | --- |
| otel-collector | otel/opentelemetry-collector-contrib:0.114.0 |

### 4) `.env`

```powershell
cd opentelemetry
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| COMPOSE_PROJECT_NAME | molab-otel |
| DEMO_NETWORK | molab_demo_net |
| Host OTLP ports | pinned in compose: 24417 / 24418 |

Credential alignment: [`ACCESS.example.md`](../../ACCESS.example.md)

### 5) Start / Stop / Health

```text
start.ps1 / health-check.ps1 / stop.ps1
```

```powershell
cd opentelemetry
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
if (Test-Path .\scripts\stop.ps1) { .\scripts\stop.ps1 } else { docker compose down }
```

### 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| OTLP gRPC | 127.0.0.1:24417 | — | no auth |
| OTLP HTTP | 127.0.0.1:24418 | — | no auth |
| Collector metrics | 127.0.0.1:28889 | — | — |

### 7) Smoke test (PowerShell)

```powershell
docker compose ps
docker logs molab-otel-collector --tail 30
```

### 8) Common issues

| Issue | Fix |
| --- | --- |
| Restart loop | Start Jaeger first; check otel-collector.yaml exporter endpoint |
| molab_jaeger_net not found | Bring up jaeger stack |

### 9) Backup

No script; config is in git; no dedicated data volume

### 10) Definition of Done

- [ ] Container stably Running
- [ ] Test span via Collector visible in Jaeger

Folder docs: [`opentelemetry/docs/installation.en.md`](../../opentelemetry/docs/installation.en.md)

---

## 14. elastic-stack

### 1) Short intro
Single-node Elasticsearch + Kibana + Logstash; optional Filebeat via profile `shipper`. xpack security is **disabled** for lab.

### 2) Prerequisites (from Compose / docs)

| Resource | Lab value |
| --- | --- |
| RAM | **2.5–4 GB** |
| Disk | **5+ GB** images and data |
| Ports | `29200`, `25601`, `25044`, `25000` |
| Network | `molab_demo_net` (optional for ingest) |

### 3) Pinned images (`docker-compose.yml`)

| Service | Image |
| --- | --- |
| elasticsearch | docker.elastic.co/elasticsearch/elasticsearch:8.15.3 |
| kibana | docker.elastic.co/kibana/kibana:8.15.3 |
| logstash | docker.elastic.co/logstash/logstash:8.15.3 |
| filebeat | docker.elastic.co/beats/filebeat:8.15.3 |

### 4) `.env`

```powershell
cd elastic-stack
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| ES_HTTP_PORT | 29200 |
| KIBANA_PORT | 25601 |
| LOGSTASH_BEATS_PORT | 25044 |
| LOGSTASH_TCP_JSON_PORT | 25000 |
| ES_JAVA_OPTS | -Xms512m -Xmx512m |
| LS_JAVA_OPTS | -Xms256m -Xmx256m |

Credential alignment: [`ACCESS.example.md`](../../ACCESS.example.md)

### 5) Start / Stop / Health

```text
start.ps1 / start.ps1 -WithShipper / health-check.ps1 / stop.ps1
```

```powershell
cd elastic-stack
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
if (Test-Path .\scripts\stop.ps1) { .\scripts\stop.ps1 } else { docker compose down }
```

### 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Kibana | http://127.0.0.1:25601 | — | no auth (xpack security off) |
| Elasticsearch | http://127.0.0.1:29200 | — | no auth |

### 7) Smoke test (PowerShell)

```powershell
Invoke-RestMethod "http://127.0.0.1:29200/_cluster/health?pretty"
Invoke-WebRequest http://127.0.0.1:25601 -UseBasicParsing
```

### 8) Common issues

| Issue | Fix |
| --- | --- |
| Slow/failed pull | Retry; free disk |
| ES yellow/red | Heap, disk watermark, free RAM |

### 9) Backup

No dedicated script; ES snapshot or volume `molab_elastic_es`

### 10) Definition of Done

- [ ] Cluster yellow or green
- [ ] Kibana available
- [ ] At least one test document indexed

Folder docs: [`elastic-stack/docs/installation.en.md`](../../elastic-stack/docs/installation.en.md)

---

## 15. signoz

### 1) Short intro
Unified OpenTelemetry-based APM with ClickHouse; slim lab profile (no hotrod/logspout/loadgen).

### 2) Prerequisites (from Compose / docs)

| Resource | Lab value |
| --- | --- |
| RAM | **~4 GB** |
| Disk | several GB for ClickHouse |
| Ports | UI `23301`; OTLP `24317`/`24318` |
| Network | `molab_demo_net` |
| Cold start | 5–10 minutes |

### 3) Pinned images (`docker-compose.yml`)

| Service | Image |
| --- | --- |
| clickhouse | clickhouse/clickhouse-server:24.8 |
| zookeeper | zookeeper:3.8.4 |
| schema-migrator | signoz/signoz-schema-migrator:0.102.10 |
| query-service | signoz/query-service:0.55.0 |
| frontend | signoz/frontend:0.55.0 |
| otel-collector | signoz/signoz-otel-collector:0.102.10 |
| alertmanager | signoz/alertmanager:0.23.5 |

### 4) `.env`

```powershell
cd signoz
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| SIGNOZ_VERSION | 0.55.0 |
| SIGNOZ_OTELCOL_TAG | 0.102.10 |
| SIGNOZ_ALERTMANAGER_TAG | 0.23.5 |
| SIGNOZ_UI_PORT | 23301 |
| SIGNOZ_OTLP_GRPC_PORT / HTTP | 24317 / 24318 |

Credential alignment: [`ACCESS.example.md`](../../ACCESS.example.md)

### 5) Start / Stop / Health

```text
start.ps1 / stop.ps1 (no separate health-check.ps1 — use smoke)
```

```powershell
cd signoz
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
if (Test-Path .\scripts\stop.ps1) { .\scripts\stop.ps1 } else { docker compose down }
```

### 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| SigNoz UI | http://127.0.0.1:23301 | first UI setup | — |
| OTLP | 127.0.0.1:24317 / 24318 | — | — |

### 7) Smoke test (PowerShell)

```powershell
Invoke-WebRequest http://127.0.0.1:23301/api/v1/health -UseBasicParsing
docker compose ps
```

### 8) Common issues

| Issue | Fix |
| --- | --- |
| ClickHouse OOM | Free RAM; inspect OOMKilled |
| schema-migrator fail | Migrator logs; CH must be healthy |

### 9) Backup

No script; tar `molab_signoz_*` volumes if needed

### 10) Definition of Done

- [ ] Frontend health OK
- [ ] OTLP accepted; one span in UI

Folder docs: [`signoz/docs/installation.en.md`](../../signoz/docs/installation.en.md)

---

## 16. uptrace

### 1) Short intro
OpenTelemetry-based APM with ClickHouse + PostgreSQL + Redis.

> Sample DSN: `http://project1_secret@127.0.0.1:23431?grpc=24331`

### 2) Prerequisites (from Compose / docs)

| Resource | Lab value |
| --- | --- |
| RAM | **2.5–3 GB** |
| Ports | UI `23431`; OTLP gRPC host `24331` |
| Network | `molab_demo_net` |

### 3) Pinned images (`docker-compose.yml`)

| Service | Image |
| --- | --- |
| uptrace | uptrace/uptrace:2.0.1 |
| clickhouse | clickhouse/clickhouse-server:25.3 |
| postgres | postgres:17-alpine |
| redis | redis:7.4.2-alpine |

### 4) `.env`

```powershell
cd uptrace
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| UPTRACE_UI_PORT | 23431 |
| UPTRACE_OTLP_GRPC_PORT | 24331 |
| POSTGRES_* | uptrace / uptrace / db uptrace |
| CLICKHOUSE_* | user/pass/db uptrace |
| UPTRACE_SECRET | change-me-molab-uptrace-secret |
| UPTRACE_ADMIN_PASSWORD | admin |
| UPTRACE_PROJECT_TOKEN | project1_secret |

Credential alignment: [`ACCESS.example.md`](../../ACCESS.example.md)

### 5) Start / Stop / Health

```text
start.ps1 / stop.ps1 (wait for ClickHouse healthy; start_period up to 90s)
```

```powershell
cd uptrace
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
if (Test-Path .\scripts\stop.ps1) { .\scripts\stop.ps1 } else { docker compose down }
```

### 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Uptrace UI | http://127.0.0.1:23431 | admin@uptrace.local | admin |
| OTLP gRPC | 127.0.0.1:24331 | — | — |

### 7) Smoke test (PowerShell)

```powershell
Invoke-WebRequest http://127.0.0.1:23431/uptrace/health -UseBasicParsing
docker compose ps
```

### 8) Common issues

| Issue | Fix |
| --- | --- |
| ClickHouse unhealthy | RAM/disk; logs molab-uptrace-clickhouse |
| Password mismatch | Align .env and configs/uptrace.yml |

### 9) Backup

No script; volumes molab_uptrace_ch / molab_uptrace_pg

### 10) Definition of Done

- [ ] `/uptrace/health` OK
- [ ] Project with token visible in UI

Folder docs: [`uptrace/docs/installation.en.md`](../../uptrace/docs/installation.en.md)

---

## 17. prtg

### 1) Short intro
PRTG Network Monitor — **no official Docker image**; Windows/VM install path. Lab status: `UNSUPPORTED_DOCKER`.

> Discovery target for lab: HTTP `http://127.0.0.1:28081` — do not auto-discover the whole LAN.

### 2) Prerequisites (from Compose / docs)

| Resource | Lab value |
| --- | --- |
| VM RAM | 4 GB (preferably separate from Docker Desktop) |
| CPU | 2 cores |
| Disk | 20 GB |
| OS | Windows Server 2019+ or Windows 10/11 64-bit |

### 3) Pinned images (`docker-compose.yml`)

No official Docker image. Placeholder vars in `.env.example` for documentation only.

### 4) `.env`

| Variable | Default / role |
| --- | --- |
| PRTG_HOSTNAME | prtg.lab.local |
| PRTG_WEB_PORT | 8080 |
| PRTG_TRIAL_EDITION | prtg100 |

Credential alignment: [`ACCESS.example.md`](../../ACCESS.example.md)

### 5) Start / Stop / Health

```text
Windows installer / services.msc (no docker compose)
```

### 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| PRTG UI | https://localhost (or setup port) | prtgadmin | set during setup |

### 7) Smoke test (PowerShell)

```powershell
Service Running; HTTP sensor to Demo Nginx green
```

### 8) Common issues

| Issue | Fix |
| --- | --- |
| RAM conflict with Docker | Use a separate VM |
| License | PRTG 100 = max 100 sensors |

### 9) Backup

Built-in PRTG backup / VM snapshot

### 10) Definition of Done

- [ ] PRTG Core Running
- [ ] HTTP sensor to Demo green
- [ ] No full-LAN auto-discovery

Folder docs: [`prtg/docs/installation.en.md`](../../prtg/docs/installation.en.md)

---

## 18. nagios

### 1) Short intro
Nagios Core in Docker for classic host/service monitoring; Demo config under `configs/conf.d`, state in volume `molab_nagios_var`.

### 2) Prerequisites (from Compose / docs)

| Resource | Lab value |
| --- | --- |
| RAM | limit 768M |
| Port | `28087` |
| Network | `molab_demo_net` (external) |
| Dependency | shared-demo-app first |

### 3) Pinned images (`docker-compose.yml`)

| Service | Image |
| --- | --- |
| nagios | jasonrivers/nagios:4.4.14 |

### 4) `.env`

```powershell
cd nagios
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| NAGIOS_PORT | 28087 |
| NAGIOSADMIN_USER | nagiosadmin |
| NAGIOSADMIN_PASS | Molab_Nagios_9x!Qp72 |
| NAGIOS_TIMEZONE | Asia/Tehran |
| DEMO_NETWORK | molab_demo_net |

Credential alignment: [`ACCESS.example.md`](../../ACCESS.example.md)

### 5) Start / Stop / Health

```text
start.ps1 / health-check.ps1 / stop.ps1
```

```powershell
cd nagios
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
if (Test-Path .\scripts\stop.ps1) { .\scripts\stop.ps1 } else { docker compose down }
```

### 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Nagios | http://127.0.0.1:28087/nagios/ | nagiosadmin | Molab_Nagios_9x!Qp72 |

### 7) Smoke test (PowerShell)

```powershell
$user = "nagiosadmin"; $pass = "Molab_Nagios_9x!Qp72"
$b64 = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("${user}:${pass}"))
Invoke-WebRequest "http://127.0.0.1:28087/nagios/" -Headers @{ Authorization = "Basic $b64" } -UseBasicParsing
```

### 8) Common issues

| Issue | Fix |
| --- | --- |
| molab_demo_net not found | Start Demo first |
| 401 | Basic Auth with .env values |

### 9) Backup

No script — copy configs/ and volume molab_nagios_var

### 10) Definition of Done

- [ ] UI login succeeds
- [ ] healthcheck healthy
- [ ] Demo services visible in Nagios

Folder docs: [`nagios/docs/installation.en.md`](../../nagios/docs/installation.en.md)

---

## 19. thanos

### 1) Short intro
Current lab stack: **Thanos Sidecar + Query** on the Prometheus TSDB. **MinIO / store / compact are not in compose**; optional LTS object-store is separate.

### 2) Prerequisites (from Compose / docs)

| Resource | Lab value |
| --- | --- |
| RAM | sidecar 384M + query 512M |
| Ports | Query `29091`; Sidecar gRPC `29094`; Sidecar HTTP `29095` |
| Network | `molab_prometheus_net` |
| Volume | external `molab_prometheus_data` |
| Dependency | prometheus/ first |

### 3) Pinned images (`docker-compose.yml`)

| Service | Image |
| --- | --- |
| thanos | quay.io/thanos/thanos:v0.36.1 |

### 4) `.env`

```powershell
cd thanos
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| THANOS_QUERY_PORT | 29091 |
| THANOS_SIDECAR_GRPC_PORT | 29094 |
| THANOS_SIDECAR_HTTP_PORT | 29095 |
| PROMETHEUS_NETWORK | molab_prometheus_net |
| DEMO_NETWORK | molab_demo_net |

Credential alignment: [`ACCESS.example.md`](../../ACCESS.example.md)

### 5) Start / Stop / Health

```text
start.ps1 / health-check.ps1 / stop.ps1
```

```powershell
cd thanos
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
if (Test-Path .\scripts\stop.ps1) { .\scripts\stop.ps1 } else { docker compose down }
```

### 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Thanos Query | http://127.0.0.1:29091 | — | no auth |
| Sidecar HTTP | http://127.0.0.1:29095 | — | no auth |
| Sidecar gRPC | 127.0.0.1:29094 | — | — |

### 7) Smoke test (PowerShell)

```powershell
Invoke-WebRequest http://127.0.0.1:29091/-/healthy -UseBasicParsing
Invoke-WebRequest http://127.0.0.1:29091/-/ready -UseBasicParsing
Invoke-WebRequest http://127.0.0.1:29091/api/v1/stores -UseBasicParsing
```

### 8) Common issues

| Issue | Fix |
| --- | --- |
| Prometheus network/volume missing | Start prometheus first |
| Query without store | Sidecar health and link to molab-prometheus:9090 |

### 9) Backup

No script — use prometheus/scripts/backup.ps1 (same TSDB)

### 10) Definition of Done

- [ ] Query healthy/ready
- [ ] stores includes sidecar
- [ ] metric query succeeds

Folder docs: [`thanos/docs/installation.en.md`](../../thanos/docs/installation.en.md)

---

## 20. sentry (GlitchTip — Sentry-compatible)

### 1) Short intro
The `sentry/` folder runs **GlitchTip** (`glitchtip/glitchtip:v4.2.2`), not official Sentry self-hosted. Official Sentry needs Kafka + ClickHouse + Snuba + Relay + many workers. GlitchTip accepts **Sentry SDK / DSN** workflows with a light Postgres + Redis + web + worker footprint.

> Always document this folder as GlitchTip (Sentry-compatible) in both languages.

### 2) Prerequisites (from Compose / docs)

| Resource | Lab value |
| --- | --- |
| RAM | ~1–1.5 GB |
| Host port | `28088` |
| Network | `molab_demo_net` |

### 3) Pinned images (`docker-compose.yml`)

| Service | Image |
| --- | --- |
| postgres | postgres:16.6-alpine |
| redis | redis:7.4.2-alpine |
| glitchtip web/worker | glitchtip/glitchtip:v4.2.2 |

### 4) `.env`

```powershell
cd sentry
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| SENTRY_UI_PORT | 28088 |
| POSTGRES_PASSWORD | Molab_Sentry_Pg_9x!Qp72 |
| SECRET_KEY | change-me-molab-sentry-secret-key-32chars |
| DEMO_NETWORK | molab_demo_net |

Credential alignment: [`ACCESS.example.md`](../../ACCESS.example.md)

### 5) Start / Stop / Health

```text
scripts/start.ps1 or `docker compose up -d`
```

```powershell
cd sentry
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
if (Test-Path .\scripts\stop.ps1) { .\scripts\stop.ps1 } else { docker compose down }
```

### 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| GlitchTip UI | http://127.0.0.1:28088 | first UI signup | open registration |

### 7) Smoke test (PowerShell)

```powershell
Invoke-WebRequest http://127.0.0.1:28088/api/0/ -UseBasicParsing
```

### 8) Common issues

| Issue | Fix |
| --- | --- |
| API not ready | Wait for migrations; check web/worker logs |
| DSN rejected | Create org/project in UI after signup; use GlitchTip DSN with Sentry SDK |

### 9) Backup

Volumes for GlitchTip Postgres/Redis (compose project volumes)

### 10) Definition of Done

- [ ] `/api/0/` responds
- [ ] Signup + project + DSN created
- [ ] Controlled lab exception appears as an issue

Folder docs: [`sentry/docs/installation.en.md`](../../sentry/docs/installation.en.md)

---

## 21. netdata

### 1) Short intro
Real-time host/container monitoring dashboard for the lab machine and Docker Desktop namespace (subject to mount visibility).

### 2) Prerequisites (from Compose / docs)

| Resource | Lab value |
| --- | --- |
| RAM | ~512M–1 GB depending on collectors |
| Host port | `28199` |
| Network | `molab_demo_net` |

### 3) Pinned images (`docker-compose.yml`)

| Service | Image |
| --- | --- |
| netdata | netdata/netdata:v2.2.6 |

### 4) `.env`

```powershell
cd netdata
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| NETDATA_PORT | 28199 |
| DEMO_NETWORK | molab_demo_net |

Credential alignment: [`ACCESS.example.md`](../../ACCESS.example.md)

### 5) Start / Stop / Health

```text
`docker compose up -d` (or scripts if present)
```

```powershell
cd netdata
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
if (Test-Path .\scripts\stop.ps1) { .\scripts\stop.ps1 } else { docker compose down }
```

### 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Netdata | http://127.0.0.1:28199 | — | no auth |

### 7) Smoke test (PowerShell)

```powershell
Invoke-WebRequest http://127.0.0.1:28199/api/v1/info -UseBasicParsing
```

### 8) Common issues

| Issue | Fix |
| --- | --- |
| Limited host metrics on Docker Desktop | Expected — WSL2/Desktop mount limits |
| Port busy | Change NETDATA_PORT or free 28199 |

### 9) Backup

Config in compose; ephemeral charts are live

### 10) Definition of Done

- [ ] `/api/v1/info` OK
- [ ] Dashboard loads
- [ ] CPU/mem charts move under Demo load

Folder docs: [`netdata/docs/installation.en.md`](../../netdata/docs/installation.en.md)

---

## 22. tempo

### 1) Short intro
Grafana Tempo single-binary trace backend with OTLP receivers. Pair with Grafana Explore for Trace ID lookup.

### 2) Prerequisites (from Compose / docs)

| Resource | Lab value |
| --- | --- |
| RAM | ~512M |
| Ports | HTTP `23200`; OTLP gRPC `24347`; OTLP HTTP `24348` |
| Networks | `molab_demo_net`, `molab_grafana_net` |

### 3) Pinned images (`docker-compose.yml`)

| Service | Image |
| --- | --- |
| tempo | grafana/tempo:2.7.1 |

### 4) `.env`

```powershell
cd tempo
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| TEMPO_HTTP_PORT | 23200 |
| TEMPO_OTLP_GRPC_PORT | 24347 |
| TEMPO_OTLP_HTTP_PORT | 24348 |
| DEMO_NETWORK | molab_demo_net |
| GRAFANA_NETWORK | molab_grafana_net |

Credential alignment: [`ACCESS.example.md`](../../ACCESS.example.md)

### 5) Start / Stop / Health

```text
`docker compose up -d`
```

```powershell
cd tempo
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
if (Test-Path .\scripts\stop.ps1) { .\scripts\stop.ps1 } else { docker compose down }
```

### 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Tempo ready | http://127.0.0.1:23200/ready | — | no auth |
| OTLP | 127.0.0.1:24347 / 24348 | — | — |

### 7) Smoke test (PowerShell)

```powershell
Invoke-WebRequest http://127.0.0.1:23200/ready -UseBasicParsing
```

### 8) Common issues

| Issue | Fix |
| --- | --- |
| Grafana cannot query Tempo | Add datasource `http://molab-tempo:3200` on shared grafana net |
| No traces | Send OTLP to 24347/24348 from SDK/Collector |

### 9) Backup

Config under configs/; data volume per compose

### 10) Definition of Done

- [ ] `/ready` OK
- [ ] OTLP accepted
- [ ] Trace visible in Grafana Explore

Folder docs: [`tempo/docs/installation.en.md`](../../tempo/docs/installation.en.md)

---

## 23. skywalking

### 1) Short intro
Apache SkyWalking APM: OAP server + UI for service topology and traces (agent instrumentation is separate).

### 2) Prerequisites (from Compose / docs)

| Resource | Lab value |
| --- | --- |
| RAM | ~1–1.5 GB |
| Ports | UI `28091`; OAP HTTP `28090`; OAP gRPC `28180` |
| Network | `molab_demo_net` |

### 3) Pinned images (`docker-compose.yml`)

| Service | Image |
| --- | --- |
| oap | apache/skywalking-oap-server:10.1.0 |
| ui | apache/skywalking-ui:10.1.0 |

### 4) `.env`

```powershell
cd skywalking
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| SKYWALKING_UI_PORT | 28091 |
| SKYWALKING_OAP_HTTP_PORT | 28090 |
| SKYWALKING_OAP_GRPC_PORT | 28180 |
| DEMO_NETWORK | molab_demo_net |

Credential alignment: [`ACCESS.example.md`](../../ACCESS.example.md)

### 5) Start / Stop / Health

```text
`docker compose up -d`
```

```powershell
cd skywalking
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
if (Test-Path .\scripts\stop.ps1) { .\scripts\stop.ps1 } else { docker compose down }
```

### 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| SkyWalking UI | http://127.0.0.1:28091 | — | no auth |
| OAP HTTP/gRPC | 127.0.0.1:28090 / 28180 | — | — |

### 7) Smoke test (PowerShell)

```powershell
Invoke-WebRequest http://127.0.0.1:28091 -UseBasicParsing
```

### 8) Common issues

| Issue | Fix |
| --- | --- |
| Empty topology | Instrument an app with SkyWalking agent pointing at OAP gRPC 28180 |
| OAP not healthy | Check OAP logs and free RAM |

### 9) Backup

Config/state per compose volumes

### 10) Definition of Done

- [ ] UI loads
- [ ] OAP healthcheck passes
- [ ] Instrumented service appears after agent traffic

Folder docs: [`skywalking/docs/installation.en.md`](../../skywalking/docs/installation.en.md)

---

## 24. dozzle

### 1) Short intro
Lightweight live Docker log UI filtered to `molab-*` containers for lab debugging.

### 2) Prerequisites (from Compose / docs)

| Resource | Lab value |
| --- | --- |
| RAM | ~64–128M |
| Host port | `28089` |
| Network | `molab_demo_net` |
| Other | Docker socket access |

### 3) Pinned images (`docker-compose.yml`)

| Service | Image |
| --- | --- |
| dozzle | amir20/dozzle:v8.12.4 |

### 4) `.env`

```powershell
cd dozzle
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| DOZZLE_PORT | 28089 |
| DEMO_NETWORK | molab_demo_net |

Credential alignment: [`ACCESS.example.md`](../../ACCESS.example.md)

### 5) Start / Stop / Health

```text
`docker compose up -d`
```

```powershell
cd dozzle
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
if (Test-Path .\scripts\stop.ps1) { .\scripts\stop.ps1 } else { docker compose down }
```

### 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Dozzle | http://127.0.0.1:28089 | — | no auth (lab) |

### 7) Smoke test (PowerShell)

```powershell
Invoke-WebRequest http://127.0.0.1:28089 -UseBasicParsing
```

### 8) Common issues

| Issue | Fix |
| --- | --- |
| No containers listed | Start molab-* stacks; check DOZZLE filter and socket mount |
| Permission denied on socket | Docker Desktop file sharing / socket settings |

### 9) Backup

Stateless UI — no data backup required

### 10) Definition of Done

- [ ] UI loads
- [ ] At least one `molab-*` container log stream visible

Folder docs: [`dozzle/docs/installation.en.md`](../../dozzle/docs/installation.en.md)

---

## Quick reference — ports / status

| Tool folder | Primary host port / URL hint | Lab status |
| --- | --- | --- |
| shared-demo-app | 28000 | Complete |
| zabbix | 28080 | Complete |
| prometheus | 29090 | Complete |
| blackbox-exporter | 29115/metrics | Complete |
| exporters | 29187/metrics | Complete |
| grafana | 23000 | Complete |
| uptime-kuma | 23001 | Complete |
| loki | 23100/ready | Complete |
| jaeger | 16686 | Complete |
| zipkin | 9411 | Complete |
| victoriametrics | 8428/vmui | Complete |
| influxdb | 8086 | Complete |
| opentelemetry | 127.0.0.1:24417 | Complete |
| elastic-stack | 25601 | Complete |
| signoz | 23301 | Complete |
| uptrace | 23431 | Complete |
| prtg | https://localhost | Limited (Windows) |
| nagios | 28087/nagios/ | Complete |
| thanos | 29091 | Complete |
| sentry | 28088 | Complete |
| netdata | 28199 | Complete |
| tempo | 23200/ready | Complete |
| skywalking | 28091 | Complete |
| dozzle | 28089 | Complete |

> Full credential table: [`ACCESS.example.md`](../../ACCESS.example.md)

---

## Global Definition of Done

- [ ] `ACCESS.example.md` matches real lab URLs (placeholders only in git)
- [ ] Each Complete stack: `.env` from example, start without missing external networks
- [ ] Health-check or PowerShell smoke passes for each Complete tool
- [ ] Per-folder `docs/installation.md` (FA) and `docs/installation.en.md` (EN) stay aligned
- [ ] Only Limited remainder (PRTG) recorded in FINAL-REPORT
- [ ] GlitchTip clearly labeled under `sentry/` in both languages

---

*Last aligned with compose / `.env.example` / scripts: 2026-12-17*
