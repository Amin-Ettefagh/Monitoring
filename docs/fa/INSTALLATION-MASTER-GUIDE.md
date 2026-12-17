# راهنمای جامع نصب و اجرا — آزمایشگاه MOLAB

> **مخزن:** `c:\Users\Saman\Desktop\Monitoring`  
> **مرجع دسترسی (URL / credential نمونه Lab):** [`ACCESS.example.md`](../../ACCESS.example.md)  
> **نسخه انگلیسی:** [`docs/en/INSTALLATION-MASTER-GUIDE.md`](../en/INSTALLATION-MASTER-GUIDE.md)  
> **نسخه فارسی در docs:** [`docs/fa/INSTALLATION-MASTER-GUIDE.md`](./INSTALLATION-MASTER-GUIDE.md)  
> **استارت موج‌دار همه استک‌ها:** `.\scripts\start-all.ps1` (از ریشه)  
> **زبان:** فارسی — دستورات PowerShell برای Windows Lab

این سند برای **هر پوشه ابزار** مراحل نصب عملی را از روی `docker-compose.yml`، `.env.example` و اسکریپت‌های واقعی `scripts/` استخراج کرده است. **نسخه Image و پورت Host حدس زده نشده**؛ همان مقادیر پین‌شده در Compose هستند.

`nagios` / `dozzle` / `netdata` در موج ۲، `thanos` / `tempo` در موج ۳، و `sentry` / `skywalking` در موج ۵ی `scripts/start-all.ps1` هستند.

---

## فهرست

1. [shared-demo-app](#1-shared-demo-app)  
2. [zabbix](#2-zabbix)  
3. [prometheus](#3-prometheus)  
4. [blackbox-exporter](#4-blackbox-exporter)  
5. [exporters](#5-exporters-postgres--redis)  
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
20. [sentry (GlitchTip)](#20-sentry-glitchtip--sentry-compatible)  
21. [netdata](#21-netdata)  
22. [tempo](#22-tempo)  
23. [skywalking](#23-skywalking)  
24. [dozzle](#24-dozzle)  

---

## پیش‌نیاز عمومی Lab

| مورد | مقدار |
|---|---|
| OS | Windows 10/11 + Docker Desktop |
| Docker Engine | ≥ 24 |
| Docker Compose | ≥ 2.20 (plugin `docker compose`) |
| RAM آزاد پیشنهادی | ≥ 8 GB برای Demo + چند استک متوسط؛ استک‌های سنگین (ELK/SigNoz/Uptrace) جداگانه |
| Disk آزاد | ≥ 15 GB برای Image و Volume |
| پورت‌ها | بازه Lab عمدتاً `28xxx` / `29xxx` / `23xxx`؛ bind روی `127.0.0.1` |

جزئیات محیط: [`PHASE0-ENVIRONMENT-REPORT.md`](../../PHASE0-ENVIRONMENT-REPORT.md)

---

## ترتیب وابستگی (خلاصه)

```mermaid
flowchart TD
  demo[shared-demo-app] --> prom[prometheus]
  demo --> bb[blackbox]
  demo --> exp[exporters]
  demo --> zbx[zabbix]
  demo --> others[jaeger zipkin kuma influx ...]
  prom --> graf[grafana]
  prom --> bb
  prom --> exp
  prom --> vm[victoriametrics]
  graf --> loki[loki]
  jaeger --> otel[opentelemetry]
  demo --> heavy[elastic signoz uptrace]
```

| موج (`start-all.ps1`) | استک‌ها | شبکه‌های خارجی مورد نیاز |
|---|---|---|
| 0 | `shared-demo-app` | — (ایجاد `molab_demo_net`) |
| 1 | `prometheus` | `molab_demo_net` |
| 2 | blackbox, exporters, zabbix, jaeger, zipkin, uptime-kuma, influxdb, nagios, dozzle, netdata | `molab_demo_net` |
| 3 | grafana, loki, victoriametrics, thanos, tempo | `molab_demo_net`، `molab_prometheus_net` / grafana |
| 4 | opentelemetry | `molab_demo_net`، `molab_jaeger_net` |
| 5 | elastic-stack, signoz, uptrace, sentry, skywalking | `molab_demo_net` |

```powershell
# از ریشه مخزن
.\scripts\start-all.ps1
```

---

## 1. shared-demo-app

### ۱) معرفی کوتاه
محیط آزمایش مشترک Lab: API (FastAPI)، Worker، PostgreSQL، Redis، RabbitMQ، Nginx و Load Generator. شبکه Docker **`molab_demo_net`** از اینجا ساخته می‌شود و تقریباً همه ابزارهای دیگر به آن وصل می‌شوند.

### ۲) پیش‌نیازها (از Compose)

| منبع | مقدار Lab |
|---|---|
| RAM (مجموع limit) | حدود ~2.3 GB حد بالا؛ عملی ~1.5–2 GB |
| Disk | ~2 GB (build Image + Volume) |
| پورت‌های Host | `28000`, `28081`, `25433`, `26379`, `25672`, `25671` |
| شبکه | ایجاد `molab_demo_net` |

### ۳) Imageهای پین‌شده (`docker-compose.yml`)

| سرویس | Image |
|---|---|
| postgres | `postgres:16.6-alpine` |
| redis | `redis:7.4.2-alpine` |
| rabbitmq | `rabbitmq:3.13.7-management-alpine` |
| api | `molab-demo-api:1.0.0` (build از `./app`) |
| worker | `molab-demo-worker:1.0.0` (build از `./worker`) |
| nginx | `nginx:1.27.3-alpine` |
| loadgen | `curlimages/curl:8.11.1` |

### ۴) `.env`

```powershell
cd shared-demo-app
Copy-Item .env.example .env
```

| متغیر | پیش‌فرض `.env.example` | توضیح |
|---|---|---|
| `COMPOSE_PROJECT_NAME` | `molab-demo` | نام پروژه Compose |
| `POSTGRES_DB` / `USER` / `PASSWORD` | `demo` / `demo_user` / `ChangeMe_Demo_Pg_2026!` | PostgreSQL |
| `POSTGRES_PORT` | `25433` | Host |
| `REDIS_PASSWORD` / `REDIS_PORT` | `ChangeMe_Demo_Redis_2026!` / `26379` | Redis با auth |
| `RABBITMQ_USER` / `PASSWORD` | `demo_mq` / `ChangeMe_Demo_Mq_2026!` | AMQP + Mgmt |
| `RABBITMQ_PORT` / `AMQP_PORT` | `25672` / `25671` | Host |
| `API_PORT` / `NGINX_PORT` | `28000` / `28081` | HTTP |
| `API_SECRET` | `ChangeMe_Demo_ApiSecret_2026!` | Secret داخلی |

Credentialهای هم‌تراز Lab: [`ACCESS.md`](../../ACCESS.example.md)

### ۵) Start / Stop / Health (اسکریپت واقعی)

```powershell
.\scripts\start.ps1         # docker compose up -d --build
.\scripts\health-check.ps1
.\scripts\stop.ps1
```

معادل bash: `start.sh` / `health-check.sh` / `stop.sh`

### ۶) URL و Credential

| سرویس | آدرس | کاربر | رمز |
|---|---|---|---|
| Demo API | http://127.0.0.1:28000 | — | — |
| Demo Nginx | http://127.0.0.1:28081 | — | — |
| RabbitMQ Mgmt | http://127.0.0.1:25672 | `demo_mq` | از `.env` / ACCESS |
| Postgres | `127.0.0.1:25433` | `demo_user` | از `.env` / ACCESS |
| Redis | `127.0.0.1:26379` | — | از `.env` / ACCESS |

### ۷) Smoke test (PowerShell)

```powershell
Invoke-RestMethod http://127.0.0.1:28000/health
Invoke-RestMethod http://127.0.0.1:28081/health
docker network ls | Select-String molab_demo_net
```

### ۸) مشکلات رایج و رفع

| مشکل | رفع |
|---|---|
| Build API/Worker شکست | Docker Desktop + BuildKit؛ پوشه‌های `app/` و `worker/` را چک کنید |
| پورت در حال استفاده | `netstat -ano \| findstr :28000` و پروسه مزاحم را ببندید |
| سایر استک‌ها `molab_demo_net not found` | ابتدا همین استک را start کنید |

### ۹) Backup

```powershell
.\scripts\backup.ps1   # pg_dump → backups/demo-pg-<timestamp>.sql
```

Restore: import دستی با `psql` به container/volume postgres.

### ۱۰) چک‌لیست DoD

- [ ] `docker compose ps` همه سرویس‌ها healthy/running
- [ ] `/health` روی API و Nginx پاسخ می‌دهد
- [ ] `molab_demo_net` در `docker network ls` دیده می‌شود

مستند پوشه: [`shared-demo-app/docs/installation.md`](../../shared-demo-app/docs/installation.md)

---

## 2. zabbix

### ۱) معرفی کوتاه
مانیتورینگ زیرساخت کلاسیک: Server + Web (Nginx/PHP) + PostgreSQL + دو Agent2 (Host lab و کنار Demo).

### ۲) پیش‌نیازها

| منبع | مقدار |
|---|---|
| RAM | عملی ~2 GB (limitهای Compose تا ~3+ GB) |
| Disk | ~3 GB |
| پورت‌ها | `28080` (Web), `28051` (Server trap) |
| وابستگی | **`molab_demo_net` باید وجود داشته باشد** |

### ۳) Imageهای پین‌شده

| سرویس | Image |
|---|---|
| zabbix-postgres | `postgres:16.6-alpine` |
| zabbix-server | `zabbix/zabbix-server-pgsql:alpine-7.0.9` |
| zabbix-web | `zabbix/zabbix-web-nginx-pgsql:alpine-7.0.9` |
| agents | `zabbix/zabbix-agent2:alpine-7.0.9` |

### ۴) `.env`

```powershell
cd zabbix
Copy-Item .env.example .env
```

| متغیر | نقش |
|---|---|
| `POSTGRES_USER` / `PASSWORD` / `DB` | DB داخلی Zabbix |
| `ZABBIX_WEB_PORT` / `ZABBIX_SERVER_PORT` | `28080` / `28051` |
| `ZABBIX_ADMIN_USER` / `PASSWORD` | ورود UI (`Admin` / `Molab_Secure_9x!Qp72`) |
| `PHP_TZ` | `Asia/Tehran` |
| `DEMO_NETWORK` | `molab_demo_net` |
| `ZBX_CACHESIZE` / pollers | تنظیمات سرور |

### ۵) Start / Stop / Health

```powershell
.\scripts\start.ps1
# پس از آماده شدن UI:
.\scripts\bootstrap-zabbix.ps1 -NewPassword "Molab_Secure_9x!Qp72"
.\scripts\health-check.ps1
.\scripts\test-scenarios.ps1   # اختیاری
.\scripts\stop.ps1
```

### ۶) URL و Credential

| آدرس | کاربر | رمز |
|---|---|---|
| http://127.0.0.1:28080 | `Admin` | `Molab_Secure_9x!Qp72` |

Zabbix Server trap: `127.0.0.1:28051`

### ۷) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:28080/ -UseBasicParsing
docker exec molab-zabbix-agent zabbix_agent2 -t agent.ping
```

### ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| `molab_demo_net not found` | ابتدا `shared-demo-app` را start کنید |
| Web دیر بالا می‌آید | start_period طولانی؛ لاگ `molab-zabbix-server` / `molab-zabbix-web` |
| Agent ping ناموفق | hostname و ServerActive در configs/exporters |

### ۹) Backup

```powershell
.\scripts\backup.ps1
```

(نسخه `.sh` نیز موجود است.)

### ۱۰) DoD

- [ ] UI باز و login موفق
- [ ] هر دو agent `agent.ping = 1`
- [ ] Host/Item مربوط Demo (پس از bootstrap) داده دارد

مستند: [`zabbix/docs/installation.md`](../../zabbix/docs/installation.md)

---

## 3. prometheus

### ۱) معرفی کوتاه
جمع‌آوری Metrics، Alertmanager، Node Exporter و cAdvisor برای Lab. شبکه **`molab_prometheus_net`** را ایجاد می‌کند.

### ۲) پیش‌نیازها

| RAM | Disk | پورت‌های Host |
|---|---|---|
| ~1–1.5 GB | ~2 GB volume | `29090`, `29093`, `28082` |

وابستگی: `molab_demo_net`؛ برای scrape کامل بهتر است Blackbox هم بالا باشد (`start.ps1` در صورت نیاز Blackbox را می‌آورد).

### ۳) Imageهای پین‌شده

| سرویس | Image |
|---|---|
| prometheus | `prom/prometheus:v2.55.1` |
| alertmanager | `prom/alertmanager:v0.27.0` |
| node-exporter | `prom/node-exporter:v1.8.2` |
| cadvisor | `gcr.io/cadvisor/cadvisor:v0.49.1` |

Retention پیش‌فرض: `PROMETHEUS_RETENTION=15d` (در command Compose).

### ۴) `.env`

```powershell
cd prometheus
Copy-Item .env.example .env
```

| متغیر | پیش‌فرض |
|---|---|
| `PROMETHEUS_PORT` | `29090` |
| `ALERTMANAGER_PORT` | `29093` |
| `CADVISOR_PORT` | `28082` |
| `BLACKBOX_PORT` | `29115` (مرجع برای scrape) |
| `COMPOSE_PROJECT_NAME` | `molab-prometheus` |

### ۵) Start / Stop / Health

```powershell
.\scripts\start.ps1
.\scripts\health-check.ps1
.\scripts\stop.ps1
.\scripts\backup.ps1
```

### ۶) URL و Credential

| سرویس | URL | Auth |
|---|---|---|
| Prometheus | http://127.0.0.1:29090 | بدون (Lab) |
| Targets | http://127.0.0.1:29090/targets | — |
| Alertmanager | http://127.0.0.1:29093 | بدون |
| cAdvisor | http://127.0.0.1:28082 | بدون |

### ۷) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:29090/-/healthy -UseBasicParsing
Invoke-RestMethod http://127.0.0.1:29090/api/v1/targets
Invoke-WebRequest http://127.0.0.1:29093/-/healthy -UseBasicParsing
```

### ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| Target blackbox down | استک `blackbox-exporter` را start کنید |
| Demo scrape fail | Demo و شبکه مشترک را چک کنید |
| Volume خالی پس از wipe | `backup.ps1` را قبل از حذف volume اجرا کنید |

### ۹) Backup

```powershell
.\scripts\backup.ps1
```

### ۱۰) DoD

- [ ] `/-/healthy` برای Prometheus و Alertmanager
- [ ] Targets کلیدی (demo / blackbox / cadvisor) در وضعیت قابل قبول
- [ ] `molab_prometheus_net` موجود است

مستند: [`prometheus/docs/installation.md`](../../prometheus/docs/installation.md)

---

## 4. blackbox-exporter

### ۱) معرفی کوتاه
Exporter پروب HTTP/TCP/ICMP برای Prometheus؛ هدف‌های Demo (API/Nginx) را از بیرون اندازه‌گیری می‌کند.

### ۲) پیش‌نیازها

| منبع | مقدار |
|---|---|
| RAM | limit 128M (~0.1 GB) |
| پورت Host | `29115` |
| شبکه | `molab_demo_net` + `molab_prometheus_net` (external) |
| وابستگی | Demo running؛ ترجیحاً Prometheus برای scrape |

### ۳) Image پین‌شده

`prom/blackbox-exporter:v0.25.0`

### ۴) `.env`

```powershell
cd blackbox-exporter
Copy-Item .env.example .env
```

| متغیر | پیش‌فرض |
|---|---|
| `BLACKBOX_PORT` | `29115` |
| `DEMO_NETWORK` | `molab_demo_net` |
| `COMPOSE_PROJECT_NAME` | `molab-blackbox` |

### ۵) Start / Stop / Health

```powershell
.\scripts\start.ps1
.\scripts\health-check.ps1
.\scripts\stop.ps1
.\scripts\backup.ps1
```

### ۶) URL و Credential

| آدرس | Auth |
|---|---|
| http://127.0.0.1:29115/metrics | بدون |
| داخل شبکه: `molab-blackbox:9115` | — |

### ۷) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:29115/metrics -UseBasicParsing
# نمونه پروب (در صورت پشتیبانی ماژول در config):
Invoke-WebRequest "http://127.0.0.1:29115/probe?target=http://molab-demo-nginx&module=http_2xx" -UseBasicParsing
```

### ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| شبکه external نیست | Demo و/یا Prometheus را اول بالا بیاورید |
| توقف Blackbox → target قرمز در Prom | طبیعی است؛ دوباره start کنید |

### ۹) Backup

```powershell
.\scripts\backup.ps1   # عمدتاً configs
```

### ۱۰) DoD

- [ ] `/metrics` پاسخ 200
- [ ] job مربوط blackbox در Prometheus UP

مستند: [`blackbox-exporter/docs/installation.md`](../../blackbox-exporter/docs/installation.md)

---

## 5. exporters (Postgres + Redis)

### ۱) معرفی کوتاه
Exporterهای مکمل برای متریک‌های **Postgres** و **Redis** اپ Demo؛ Prometheus آن‌ها را scrape می‌کند.

### ۲) پیش‌نیازها

| منبع | مقدار |
|---|---|
| RAM | حدود 256M (هر سرویس limit 128M) |
| پورت Host | `29187` (postgres)، `29121` (redis) |
| شبکه | `molab_demo_net` + `molab_prometheus_net` (external) |
| وابستگی | `shared-demo-app` و `prometheus` |

### ۳) Image پین‌شده

| سرویس | Image |
|---|---|
| postgres-exporter | `prometheuscommunity/postgres-exporter:v0.17.1` |
| redis-exporter | `oliver006/redis_exporter:v1.74.0-alpine` |

### ۴) `.env`

```powershell
cd exporters
Copy-Item .env.example .env
```

| متغیر | پیش‌فرض |
|---|---|
| `POSTGRES_EXPORTER_PORT` | `29187` |
| `REDIS_EXPORTER_PORT` | `29121` |
| `POSTGRES_HOST` | `molab-demo-postgres` |
| `POSTGRES_USER` / `POSTGRES_PASSWORD` | `demo_user` / از ACCESS |
| `REDIS_HOST` / `REDIS_PASSWORD` | `molab-demo-redis` / از ACCESS |
| `COMPOSE_PROJECT_NAME` | `molab-exporters` |

### ۵) Start / Stop / Health

```powershell
.\scripts\start.ps1
.\scripts\health-check.ps1
.\scripts\stop.ps1
.\scripts\backup.ps1
```

### ۶) URL و Credential

| محل | مقدار |
|---|---|
| http://127.0.0.1:29187/metrics | بدون auth |
| http://127.0.0.1:29121/metrics | بدون auth |
| داخل شبکه: `molab-postgres-exporter:9187` / `molab-redis-exporter:9121` | — |

### ۷) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:29187/metrics -UseBasicParsing
Invoke-WebRequest http://127.0.0.1:29121/metrics -UseBasicParsing
```

### ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| شبکه external نیست | Demo و Prometheus را اول بالا بیاورید |
| Postgres/Redis scrape fail | رمز ACCESS و سلامت کانتینرهای demo را چک کنید |

### ۹) Backup

```powershell
.\scripts\backup.ps1   # config only
```

### ۱۰) DoD

- [ ] هر دو `/metrics` پاسخ 200
- [ ] jobهای `postgres-exporter` و `redis-exporter` در Prometheus UP

مستند: [`exporters/docs/installation.md`](../../exporters/docs/installation.md)

---

## 6. grafana

### ۱) معرفی کوتاه
لایه Visualization و Explore؛ datasource Prometheus از طریق provisioning؛ اتصال به Loki/Jaeger در صورت بالا بودن استک‌ها.

### ۲) پیش‌نیازها

| منبع | مقدار |
|---|---|
| RAM | limit 512M |
| پورت | `23000` |
| شبکه | `molab_demo_net`، `molab_prometheus_net` (start در صورت نیاز می‌سازد) |
| وابستگی منطقی | Prometheus برای داده داشبورد |

### ۳) Image پین‌شده

`grafana/grafana:11.4.0`

### ۴) `.env`

```powershell
cd grafana
Copy-Item .env.example .env
# رمز Lab را با ACCESS هم‌تراز کنید:
# GRAFANA_ADMIN_PASSWORD=Molab_Graf_9x!Qp72
```

| متغیر | پیش‌فرض example | Lab (ACCESS / `.env` واقعی) |
|---|---|---|
| `GRAFANA_ADMIN_USER` | `admin` | `admin` |
| `GRAFANA_ADMIN_PASSWORD` | `ChangeMe_Graf_2026!` | **`Molab_Graf_9x!Qp72`** |
| `GRAFANA_PORT` | `23000` | همان |
| `GRAFANA_ROOT_URL` | `http://127.0.0.1:23000` | همان |
| `PROMETHEUS_URL` | `http://molab-prometheus:9090` | داخل شبکه Prom |
| `PROMETHEUS_NETWORK` | `molab_prometheus_net` | — |
| `DEMO_NETWORK` | `molab_demo_net` | — |

> Compose: `GF_SECURITY_ADMIN_PASSWORD` اجباری است (`:?set GRAFANA_ADMIN_PASSWORD`).

### ۵) Start / Stop / Health

```powershell
.\scripts\start.ps1
.\scripts\health-check.ps1
.\scripts\verify-login.ps1
.\scripts\stop.ps1
.\scripts\backup.ps1
```

### ۶) URL و Credential

| آدرس | کاربر | رمز |
|---|---|---|
| http://127.0.0.1:23000 | `admin` | `Molab_Graf_9x!Qp72` |

### ۷) Smoke test

```powershell
Invoke-RestMethod http://127.0.0.1:23000/api/health
.\scripts\verify-login.ps1
```

### ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| No data در داشبورد | Prometheus را start کنید؛ نام `molab-prometheus` روی شبکه |
| رمز اشتباه | مقدار `.env` را با ACCESS هم‌تراز کنید و container را recreate |
| شبکه Prometheus نیست | `start.ps1` یا استک prometheus |

### ۹) Backup

```powershell
.\scripts\backup.ps1
```

### ۱۰) DoD

- [ ] `/api/health` → database ok
- [ ] Login موفق
- [ ] Datasource Prometheus سبز (پس از بالا بودن Prom)

مستند: [`grafana/docs/installation.md`](../../grafana/docs/installation.md)

---

## 7. uptime-kuma

### ۱) معرفی کوتاه
مانیتورینگ uptime و status page سبک؛ مناسب چک HTTP به Demo Nginx/API.

### ۲) پیش‌نیازها

| منبع | مقدار |
|---|---|
| RAM | limit 384M |
| پورت | `23001` |
| شبکه | `molab_demo_net` (external) |

### ۳) Image پین‌شده

`louislam/uptime-kuma:1.23.16`

### ۴) `.env`

```powershell
cd uptime-kuma
Copy-Item .env.example .env
```

| متغیر | پیش‌فرض |
|---|---|
| `UPTIME_KUMA_PORT` | `23001` |
| `KUMA_ADMIN_USER` | `admin` |
| `KUMA_ADMIN_PASSWORD` | `Molab_Kuma_9x!Qp72` |

> حساب ادمین در **اولین ورود UI** (یا با `bootstrap-kuma.ps1`) ساخته می‌شود.

### ۵) Start / Stop / Health

```powershell
.\scripts\start.ps1
.\scripts\bootstrap-kuma.ps1   # اختیاری؛ ساخت admin + مانیتور نمونه
.\scripts\health-check.ps1
.\scripts\stop.ps1
.\scripts\backup.ps1
```

### ۶) URL و Credential

| آدرس | کاربر | رمز |
|---|---|---|
| http://127.0.0.1:23001 | اولین ورود / `admin` | پیشنهاد Lab: `Molab_Kuma_9x!Qp72` |

### ۷) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:23001 -UseBasicParsing
```

### ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| صفحه setup تکرار می‌شود | Volume `molab_uptime_kuma_data` را پاک نکنید؛ یا bootstrap را دوباره بزنید |
| مانیتور قرمز | Demo روی `28081`/`28000` باید بالا باشد |

### ۹) Backup

```powershell
.\scripts\backup.ps1
```

### ۱۰) DoD

- [ ] healthcheck container OK
- [ ] حداقل یک مانیتور HTTP به Demo (`28081`) سبز

مستند: [`uptime-kuma/docs/installation.md`](../../uptime-kuma/docs/installation.md)

---

## 8. loki

### ۱) معرفی کوتاه
ذخیره لاگ (Loki) + جمع‌آوری لاگ container با Promtail؛ Explore از Grafana.

### ۲) پیش‌نیازها

| منبع | مقدار |
|---|---|
| RAM | Loki 768M + Promtail 256M |
| پورت Host | `23100` → container `3100` |
| شبکه | `molab_demo_net`؛ اتصال به `molab_grafana_net` |
| دیگر | دسترسی read-only به Docker socket برای Promtail |

### ۳) Imageهای پین‌شده

| سرویس | Image |
|---|---|
| loki | `grafana/loki:3.3.2` |
| promtail | `grafana/promtail:3.3.2` |

### ۴) `.env`

```powershell
cd loki
Copy-Item .env.example .env
```

| متغیر | پیش‌فرض | توضیح |
|---|---|---|
| `LOKI_HTTP_PORT` | `23100` | در example؛ پورت Host در compose فعلاً `23100` ثابت است |
| `DEMO_NETWORK` | `molab_demo_net` | — |
| `COMPOSE_PROJECT_NAME` | `molab-loki` | — |

### ۵) Start / Stop / Health

```powershell
.\scripts\start.ps1
.\scripts\health-check.ps1
.\scripts\send-query.ps1
.\scripts\stop.ps1
.\scripts\backup.ps1
```

### ۶) URL و Credential

| مسیر | Auth |
|---|---|
| http://127.0.0.1:23100/ready | بدون |
| Explore در Grafana → Loki | از حساب Grafana |

داخل شبکه: `http://molab-loki:3100`

### ۷) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:23100/ready -UseBasicParsing
.\scripts\send-query.ps1
```

### ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| Promtail بدون لاگ | برچسب‌ها در `configs` / promtail-config |
| Grafana به Loki وصل نمی‌شود | هر دو استک up؛ شبکه `molab_grafana_net` مشترک |

### ۹) Backup

```powershell
.\scripts\backup.ps1
```

### ۱۰) DoD

- [ ] `/ready` شامل ready
- [ ] query لاگ در Grafana Explore

مستند: [`loki/docs/installation.md`](../../loki/docs/installation.md)

---

## 9. jaeger

### ۱) معرفی کوتاه
Tracing all-in-one با storage حافظه؛ `tracegen` داده نمونه می‌فرستد. OTLP روی پورت‌های جابجا‌شده Lab (تا با OTel Collector تداخل نکند).

### ۲) پیش‌نیازها

| منبع | مقدار |
|---|---|
| RAM | limit 512M (+64M tracegen) |
| پورت‌ها | `16686`, `14317`, `14318`, `14268` |
| شبکه | `molab_demo_net`؛ ایجاد `molab_jaeger_net` |

### ۳) Imageهای پین‌شده

| سرویس | Image |
|---|---|
| jaeger | `jaegertracing/all-in-one:1.62.0` |
| tracegen | `jaegertracing/jaeger-tracegen:1.62.0` |

### ۴) `.env`

```powershell
cd jaeger
Copy-Item .env.example .env
```

| متغیر | پیش‌فرض | توضیح |
|---|---|---|
| `JAEGER_UI_PORT` | `16686` | مستند؛ در compose پورت UI ثابت |
| `JAEGER_OTLP_GRPC_PORT` | `14317` | Host (به‌جای 4317) |
| `JAEGER_OTLP_HTTP_PORT` | `14318` | Host (به‌جای 4318) |
| `TRACEGEN_OTLP_ENDPOINT` | `http://molab-jaeger:4317` | برای pipeline کامل → collector |
| `DEMO_NETWORK` | `molab_demo_net` | — |

### ۵) Start / Stop / Health

```powershell
.\scripts\start.ps1
.\scripts\health-check.ps1
.\scripts\stop.ps1
.\scripts\backup.ps1
```

### ۶) URL و Credential

| سرویس | آدرس | Auth |
|---|---|---|
| Jaeger UI | http://127.0.0.1:16686 | بدون |
| OTLP gRPC/HTTP | `127.0.0.1:14317` / `14318` | — |
| HTTP collector | `127.0.0.1:14268` | — |

### ۷) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:16686/ -UseBasicParsing
```

در UI سرویس‌های tracegen/demo را در dropdown ببینید.

### ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| Trace خالی پس از restart | storage حافظه است — طبیعی است |
| تداخل پورت 4317 | از Host از `14317`/`24417` استفاده کنید نه 4317 |

### ۹) Backup

```powershell
.\scripts\backup.ps1   # عمدتاً configs؛ داده trace در RAM نیست
```

### ۱۰) DoD

- [ ] UI باز می‌شود
- [ ] حداقل یک Service با span در UI

مستند: [`jaeger/docs/installation.md`](../../jaeger/docs/installation.md)

---

## 10. zipkin

### ۱) معرفی کوتاه
Backend سبک tracing با UI؛ span-gen داخلی با curl برای داده demo. Storage: `mem`.

### ۲) پیش‌نیازها

| منبع | مقدار |
|---|---|
| RAM | limit 384M (+64M span-gen) |
| پورت | `9411` |
| شبکه | `molab_demo_net` |

### ۳) Imageهای پین‌شده

| سرویس | Image |
|---|---|
| zipkin | `openzipkin/zipkin:3.4.3` |
| zipkin-span-gen | `curlimages/curl:8.11.1` |

### ۴) `.env`

```powershell
cd zipkin
Copy-Item .env.example .env
```

| متغیر | پیش‌فرض |
|---|---|
| `ZIPKIN_HTTP_PORT` | `9411` |
| `DEMO_NETWORK` | `molab_demo_net` |
| `COMPOSE_PROJECT_NAME` | `molab-zipkin` |

### ۵) Start / Stop / Health

```powershell
.\scripts\start.ps1
.\scripts\health-check.ps1
.\scripts\send-demo-trace.ps1
.\scripts\stop.ps1
```

> Backup اسکریپت اختصاصی ندارد؛ داده در حافظه است.

### ۶) URL و Credential

| آدرس | Auth |
|---|---|
| http://127.0.0.1:9411 | بدون |

### ۷) Smoke test

```powershell
Invoke-RestMethod http://127.0.0.1:9411/health
.\scripts\send-demo-trace.ps1
```

### ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| Trace خالی | `send-demo-trace.ps1` یا صبر برای span-gen |
| پورت 9411 اشغال | پروسه مزاحم را آزاد کنید |

### ۹) Backup

ندارد (mem). در صورت نیاز configs پوشه را کپی کنید.

### ۱۰) DoD

- [ ] `/health` → OK
- [ ] سرویس `molab-demo` (یا مشابه) در UI دیده می‌شود

مستند: [`zipkin/docs/installation.md`](../../zipkin/docs/installation.md)

---

## 11. victoriametrics

### ۱) معرفی کوتاه
TSDB سازگار با Prometheus + `vmagent` برای scrape و remote write. Retention در command: **15d**.

### ۲) پیش‌نیازها

| منبع | مقدار |
|---|---|
| RAM | VM 768M + vmagent 256M |
| پورت | `8428` |
| شبکه | `molab_demo_net`، `molab_prometheus_net` |

### ۳) Imageهای پین‌شده

| سرویس | Image |
|---|---|
| victoriametrics | `victoriametrics/victoria-metrics:v1.108.1` |
| vmagent | `victoriametrics/vmagent:v1.108.1` |

### ۴) `.env`

```powershell
cd victoriametrics
Copy-Item .env.example .env
```

| متغیر | پیش‌فرض |
|---|---|
| `VM_HTTP_PORT` | `8428` |
| `DEMO_NETWORK` | `molab_demo_net` |
| `COMPOSE_PROJECT_NAME` | `molab-vm` |

### ۵) Start / Stop / Health

```powershell
.\scripts\start.ps1
.\scripts\health-check.ps1
.\scripts\stop.ps1
.\scripts\backup.ps1
```

### ۶) URL و Credential

| آدرس | Auth |
|---|---|
| http://127.0.0.1:8428/vmui | بدون |
| http://127.0.0.1:8428/health | بدون |

### ۷) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:8428/health -UseBasicParsing
```

### ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| داده خالی در vmui | چند دقیقه برای scrape صبر؛ `configs/.../scrape.yml` |
| شبکه Prom نیست | ابتدا prometheus را start کنید |

### ۹) Backup

```powershell
.\scripts\backup.ps1
```

### ۱۰) DoD

- [ ] `/health` OK
- [ ] vmagent remote write فعال؛ داده در vmui

مستند: [`victoriametrics/docs/installation.md`](../../victoriametrics/docs/installation.md)

---

## 12. influxdb

### ۱) معرفی کوتاه
InfluxDB 2.x به‌عنوان TSDB + Telegraf برای نوشتن متریک به bucket Lab.

### ۲) پیش‌نیازها

| منبع | مقدار |
|---|---|
| RAM | Influx ~768M + Telegraf ~256M |
| پورت | `8086` |
| شبکه | `molab_demo_net` |

### ۳) Imageهای پین‌شده

| سرویس | Image |
|---|---|
| influxdb | `influxdb:2.7.11` |
| telegraf | `telegraf:1.32.3` |

### ۴) `.env`

```powershell
cd influxdb
Copy-Item .env.example .env
```

| متغیر | پیش‌فرض `.env.example` / ACCESS |
|---|---|
| `INFLUX_USER` | `molab` |
| `INFLUX_PASSWORD` | `Molab_Influx_9x!Qp72` |
| `INFLUX_ORG` | `molab` |
| `INFLUX_BUCKET` | `metrics` |
| `INFLUX_TOKEN` | `molab-influx-lab-token-change-me-32chars` |

> `DOCKER_INFLUXDB_INIT_MODE=setup` فقط روی volume خالی یک‌بار اجرا می‌شود.

### ۵) Start / Stop / Health

```powershell
.\scripts\start.ps1
.\scripts\health-check.ps1
.\scripts\stop.ps1
```

> اسکریپت `backup.ps1` در این پوشه نیست — backup دستی volume یا export از UI.

### ۶) URL و Credential

| مورد | مقدار |
|---|---|
| UI | http://127.0.0.1:8086 |
| User | `molab` |
| Password | `Molab_Influx_9x!Qp72` |
| Org / Bucket | `molab` / `metrics` |
| Token | از `.env` / ACCESS |

### ۷) Smoke test

```powershell
Invoke-RestMethod http://127.0.0.1:8086/health
docker exec molab-influxdb influx ping
```

### ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| Init تکراری / token اشتباه | volume قدیمی `molab_influx_data` را wipe کنید (داده Lab از بین می‌رود) |
| Telegraf نمی‌نویسد | token و bucket را در config Telegraf با `.env` هم‌تراز کنید |

### ۹) Backup

دستی:

```powershell
docker run --rm -v molab_influx_data:/data -v ${PWD}/backups:/backup alpine `
  tar czf /backup/influx-data-$(Get-Date -Format yyyyMMdd-HHmm).tgz -C /data .
```

یا Export از UI Influx.

### ۱۰) DoD

- [ ] UI login موفق
- [ ] bucket `metrics` و داده از Telegraf

مستند: [`influxdb/docs/installation.md`](../../influxdb/docs/installation.md)

---

## 13. opentelemetry

### ۱) معرفی کوتاه
OpenTelemetry Collector Contrib: دریافت OTLP روی Host و export به sinks (از جمله Jaeger) طبق `configs/application/otel-collector.yaml`.

### ۲) پیش‌نیازها

| منبع | مقدار |
|---|---|
| RAM | limit 384M |
| پورت Host | `24417`, `24418`, `28889` |
| شبکه | `molab_demo_net`، **`molab_jaeger_net`** (Jaeger باید running باشد) |

### ۳) Image پین‌شده

`otel/opentelemetry-collector-contrib:0.114.0`

### ۴) `.env`

```powershell
cd opentelemetry
Copy-Item .env.example .env
```

| متغیر | توضیح |
|---|---|
| `COMPOSE_PROJECT_NAME` | `molab-otel` |
| `DEMO_NETWORK` | `molab_demo_net` |
| `OTEL_GRPC_PORT` / `OTEL_HTTP_PORT` در example | **پورت Host در compose فعلی ثابت است:** `24417`/`24418` |

### ۵) Start / Stop / Health

```powershell
.\scripts\start.ps1
.\scripts\health-check.ps1
.\scripts\stop.ps1
```

### ۶) URL و Credential

| پورت Host | نقش |
|---|---|
| `24417` | OTLP gRPC |
| `24418` | OTLP HTTP |
| `28889` | Prometheus metrics exporter collector |

Auth: ندارد (Lab). اپ:

```text
OTEL_EXPORTER_OTLP_ENDPOINT=http://127.0.0.1:24417
```

### ۷) Smoke test

```powershell
docker compose ps
docker logs molab-otel-collector --tail 30
# در صورت پایداری: ارسال span تست و مشاهده در Jaeger UI
```

### ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| Restart loop | Jaeger را اول start کنید؛ `otel-collector.yaml` و exporter endpoint |
| `molab_jaeger_net not found` | استک jaeger را بالا بیاورید |
| وضعیت Lab | ✅ Complete — [`ACCESS.md`](../../ACCESS.example.md) |

### ۹) Backup

اسکریپت ندارد؛ فایل config در git است. Volume اختصاصی داده ندارد.

### ۱۰) DoD

- [ ] container Running پایدار (نه Restarting بی‌پایان)
- [ ] trace تست از Collector در Jaeger دیده می‌شود

مستند: [`opentelemetry/docs/installation.md`](../../opentelemetry/docs/installation.md)

---

## 14. elastic-stack

### ۱) معرفی کوتاه
Elasticsearch تک‌گره + Kibana + Logstash؛ Filebeat اختیاری با profile `shipper`. امنیت xpack در Lab **غیرفعال**.

### ۲) پیش‌نیازها

| منبع | مقدار |
|---|---|
| RAM | **2.5–4 GB** (ES 1g + Kibana 768M + Logstash 512M + …) |
| Disk | **5+ GB** Image و data |
| پورت‌ها | `29200`, `25601`, `25044`, `25000` |
| شبکه | `molab_demo_net` (اختیاری برای ingest) |
| زمان | pull سنگین |

### ۳) Imageهای پین‌شده (8.15.3)

| سرویس | Image |
|---|---|
| elasticsearch | `docker.elastic.co/elasticsearch/elasticsearch:8.15.3` |
| kibana | `docker.elastic.co/kibana/kibana:8.15.3` |
| logstash | `docker.elastic.co/logstash/logstash:8.15.3` |
| filebeat | `docker.elastic.co/beats/filebeat:8.15.3` |

### ۴) `.env`

```powershell
cd elastic-stack
Copy-Item .env.example .env
```

| متغیر | پیش‌فرض |
|---|---|
| `ES_HTTP_PORT` | `29200` |
| `KIBANA_PORT` | `25601` |
| `LOGSTASH_BEATS_PORT` | `25044` |
| `LOGSTASH_TCP_JSON_PORT` | `25000` |
| `ES_JAVA_OPTS` | `-Xms512m -Xmx512m` |
| `LS_JAVA_OPTS` | `-Xms256m -Xmx256m` |
| `DEMO_NETWORK` | `molab_demo_net` |

### ۵) Start / Stop / Health

```powershell
.\scripts\start.ps1
.\scripts\start.ps1 -WithShipper   # اختیاری: Filebeat
.\scripts\health-check.ps1
.\scripts\stop.ps1
```

### ۶) URL و Credential

| سرویس | آدرس | Auth Lab |
|---|---|---|
| Kibana | http://127.0.0.1:25601 | بدون (xpack security off) |
| Elasticsearch | http://127.0.0.1:29200 | بدون |

### ۷) Smoke test

```powershell
Invoke-RestMethod "http://127.0.0.1:29200/_cluster/health?pretty"
Invoke-WebRequest http://127.0.0.1:25601 -UseBasicParsing
```

### ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| Pull کند/شکست | retry؛ فضای Disk |
| ES yellow/red | heap، disk watermark، RAM آزاد |
| وضعیت Lab | ✅ Complete — ACCESS |

### ۹) Backup

اسکریپت اختصاصی نیست؛ snapshot ES یا بکاپ volume `molab_elastic_es`.

### ۱۰) DoD

- [ ] cluster yellow یا green
- [ ] Kibana available
- [ ] حداقل یک سند در index تست

مستند: [`elastic-stack/docs/installation.md`](../../elastic-stack/docs/installation.md)

---

## 15. signoz

### ۱) معرفی کوتاه
APM یکپارچه مبتنی بر OpenTelemetry با ClickHouse؛ نسخه سبک Lab (بدون hotrod/logspout/loadgen).

### ۲) پیش‌نیازها

| منبع | مقدار |
|---|---|
| RAM | **~4 GB** (ClickHouse تا 1536M + سایر سرویس‌ها) |
| Disk | چند GB برای CH |
| پورت‌ها | UI `23301`؛ OTLP `24317`/`24318` |
| شبکه | `molab_demo_net` |
| زمان cold start | 5–10 دقیقه |

### ۳) Imageهای پین‌شده

| سرویس | Image |
|---|---|
| clickhouse | `clickhouse/clickhouse-server:24.8` |
| zookeeper | `zookeeper:3.8.4` |
| schema-migrator | `signoz/signoz-schema-migrator:0.102.10` |
| query-service | `signoz/query-service:0.55.0` |
| frontend | `signoz/frontend:0.55.0` |
| otel-collector | `signoz/signoz-otel-collector:0.102.10` |
| alertmanager | `signoz/alertmanager:0.23.5` |

Tagها از `.env`: `SIGNOZ_VERSION`, `SIGNOZ_OTELCOL_TAG`, `SIGNOZ_ALERTMANAGER_TAG`

### ۴) `.env`

```powershell
cd signoz
Copy-Item .env.example .env
```

| متغیر | پیش‌فرض |
|---|---|
| `SIGNOZ_VERSION` | `0.55.0` |
| `SIGNOZ_OTELCOL_TAG` | `0.102.10` |
| `SIGNOZ_ALERTMANAGER_TAG` | `0.23.5` |
| `SIGNOZ_UI_PORT` | `23301` |
| `SIGNOZ_OTLP_GRPC_PORT` / `HTTP` | `24317` / `24318` |
| `DEMO_NETWORK` | `molab_demo_net` |

### ۵) Start / Stop / Health

```powershell
.\scripts\start.ps1
.\scripts\stop.ps1
# health-check.ps1 جداگانه در پوشه نیست — از smoke زیر استفاده کنید
```

### ۶) URL و Credential

| آدرس | Auth |
|---|---|
| http://127.0.0.1:23301 | اولین setup UI / بدون پیش‌فرض Lab ثابت در ACCESS |

OTLP Host: `127.0.0.1:24317` / `24318`

### ۷) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:23301/api/v1/health -UseBasicParsing
docker compose ps
```

### ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| OOM ClickHouse | `docker inspect molab-signoz-clickhouse --format "{{.State.OOMKilled}}"` — RAM آزاد کنید |
| schema-migrator fail | لاگ migrator؛ CH باید healthy باشد |
| وضعیت Lab | ✅ Complete |

### ۹) Backup

اسکریپت ندارد؛ volumeهای `molab_signoz_*` را در صورت نیاز tar کنید.

### ۱۰) DoD

- [ ] frontend health
- [ ] OTLP پذیرفته می‌شود؛ یک span در UI

مستند: [`signoz/docs/installation.md`](../../signoz/docs/installation.md)

---

## 16. uptrace

### ۱) معرفی کوتاه
APM مبتنی بر OpenTelemetry با ClickHouse + PostgreSQL + Redis.

### ۲) پیش‌نیازها

| منبع | مقدار |
|---|---|
| RAM | **2.5–3 GB** (CH 1536M + PG 512M + Uptrace 768M + Redis) |
| پورت | UI `23431`؛ OTLP gRPC Host `24331` |
| شبکه | `molab_demo_net` |

### ۳) Imageهای پین‌شده

| سرویس | Image |
|---|---|
| uptrace | `uptrace/uptrace:2.0.1` |
| clickhouse | `clickhouse/clickhouse-server:25.3` |
| postgres | `postgres:17-alpine` |
| redis | `redis:7.4.2-alpine` |

### ۴) `.env`

```powershell
cd uptrace
Copy-Item .env.example .env
# اگر پسوردها عوض شد، configs/uptrace.yml را هم‌تراز کنید
```

| متغیر | پیش‌فرض |
|---|---|
| `UPTRACE_UI_PORT` | `23431` |
| `UPTRACE_OTLP_GRPC_PORT` | `24331` |
| `POSTGRES_*` | `uptrace` / `uptrace` / db `uptrace` |
| `CLICKHOUSE_*` | user/pass/db `uptrace` |
| `UPTRACE_SECRET` | `change-me-molab-uptrace-secret` |
| `UPTRACE_ADMIN_PASSWORD` | `admin` |
| `UPTRACE_PROJECT_TOKEN` | `project1_secret` |

### ۵) Start / Stop / Health

```powershell
.\scripts\start.ps1
.\scripts\stop.ps1
# صبر برای healthy شدن ClickHouse (start_period تا 90s)
```

### ۶) URL و Credential

| مورد | مقدار |
|---|---|
| UI | http://127.0.0.1:23431 |
| Login | `admin@uptrace.local` / `admin` |
| OTLP gRPC | `127.0.0.1:24331` |
| DSN نمونه | `http://project1_secret@127.0.0.1:23431?grpc=24331` |

### ۷) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:23431/uptrace/health -UseBasicParsing
docker compose ps
```

### ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| ClickHouse unhealthy | RAM/disk؛ لاگ `molab-uptrace-clickhouse` |
| mismatch رمز | `.env` و `configs/uptrace.yml` |
| وضعیت Lab | ✅ Complete — ACCESS |

### ۹) Backup

اسکریپت ندارد؛ volumeهای `molab_uptrace_ch` و `molab_uptrace_pg`.

### ۱۰) DoD

- [ ] `/uptrace/health` OK
- [ ] پروژه با token در UI

مستند: [`uptrace/docs/installation.md`](../../uptrace/docs/installation.md)

---

## 17. prtg

### ۱) معرفی کوتاه
PRTG Network Monitor — **بدون Image رسمی Docker**؛ مسیر نصب Windows/VM. وضعیت Lab: `UNSUPPORTED_DOCKER`.

### ۲) پیش‌نیازها

| منبع | حداقل |
|---|---|
| RAM VM | 4 GB (جدای از Docker Desktop ترجیحاً) |
| CPU | 2 هسته |
| Disk | 20 GB |
| OS | Windows Server 2019+ یا Windows 10/11 64-bit |

### ۳) Image

ندارد. Placeholder در `.env.example` فقط برای مستندسازی آینده/VM.

### ۴) `.env.example` (placeholder)

| متغیر | نقش |
|---|---|
| `PRTG_HOSTNAME` | `prtg.lab.local` |
| `PRTG_WEB_PORT` | `8080` |
| `PRTG_TRIAL_EDITION` | `prtg100` |

### ۵) نصب / Stop / Health (مسیر Windows)

1. دانلود Trial از سایت Paessler  
2. نصب **PRTG Core Server**  
3. سرویس `PRTG Core Server` در `services.msc` = Running  
4. مرورگر: `https://localhost` (یا پورت setup)

توقف: Stop سرویس از services.msc یا Uninstall.

### ۶) URL و Credential

| مورد | مقدار |
|---|---|
| UI | `https://localhost` (یا پورت نصب) |
| کاربر پیش‌فرض | `prtgadmin` |
| رمز | در setup تعیین می‌شود |

هدف Discovery Lab: HTTP به `http://127.0.0.1:28081` — **بدون Auto-Discovery کل LAN**.

### ۷) Smoke test

- سرویس Running  
- سنسور HTTP به Demo Nginx سبز

### ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| تداخل RAM با Docker | VM جدا توصیه می‌شود |
| لایسنس | PRTG 100 = حداکثر 100 سنسور |

### ۹) Backup

از قابلیت Backup داخلی PRTG / snapshot VM.

### ۱۰) DoD

- [ ] PRTG Core Running
- [ ] سنسور HTTP Demo سبز
- [ ] بدون Auto-Discovery کل LAN

مستند کامل: [`prtg/docs/installation.md`](../../prtg/docs/installation.md)

---

## 18. nagios

### ۱) معرفی کوتاه
Nagios Core در Docker برای مانیتورینگ کلاسیک Host/Service؛ کانفیگ Demo از `configs/conf.d` و وضعیت در volume `molab_nagios_var`.

### ۲) پیش‌نیازها

| منبع | مقدار |
|---|---|
| RAM | limit 768M |
| پورت | `28087` |
| شبکه | `molab_demo_net` (external) |
| وابستگی | ابتدا `shared-demo-app` |

### ۳) Image پین‌شده

`jasonrivers/nagios:4.4.14`

### ۴) `.env`

```powershell
cd nagios
Copy-Item .env.example .env
```

| متغیر | پیش‌فرض |
|---|---|
| `NAGIOS_PORT` | `28087` |
| `NAGIOSADMIN_USER` | `nagiosadmin` |
| `NAGIOSADMIN_PASS` | `Molab_Nagios_9x!Qp72` |
| `NAGIOS_TIMEZONE` | `Asia/Tehran` |
| `DEMO_NETWORK` | `molab_demo_net` |

### ۵) Start / Stop / Health

```powershell
.\scripts\start.ps1
.\scripts\health-check.ps1
.\scripts\stop.ps1
```

### ۶) URL و Credential

| آدرس | کاربر | رمز |
|---|---|---|
| http://127.0.0.1:28087/nagios/ | `nagiosadmin` | `Molab_Nagios_9x!Qp72` |

### ۷) Smoke test

```powershell
$user = "nagiosadmin"; $pass = "Molab_Nagios_9x!Qp72"
$b64 = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("${user}:${pass}"))
Invoke-WebRequest "http://127.0.0.1:28087/nagios/" -Headers @{ Authorization = "Basic $b64" } -UseBasicParsing
```

### ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| `molab_demo_net not found` | Demo را start کنید |
| 401 | Basic Auth با مقادیر `.env` |

### ۹) Backup

اسکریپت ندارد — کپی `configs/` و volume `molab_nagios_var`.

### ۱۰) DoD

- [ ] UI با login موفق
- [ ] healthcheck healthy
- [ ] سرویس‌های Demo در Nagios قابل مشاهده

مستند: [`nagios/docs/installation.md`](../../nagios/docs/installation.md)

---

## 19. thanos

### ۱) معرفی کوتاه
استک Lab فعلی: **Thanos Sidecar + Query** روی TSDB Prometheus. **MinIO / store / compact در compose نیست**؛ برای LTS object-store باید جدا اضافه شود.

### ۲) پیش‌نیازها

| منبع | مقدار |
|---|---|
| RAM | sidecar 384M + query 512M |
| پورت‌ها | Query `29091`؛ Sidecar gRPC `29094`؛ Sidecar HTTP `29095` |
| شبکه | `molab_prometheus_net` |
| Volume | خارجی `molab_prometheus_data` |
| وابستگی | ابتدا `prometheus/` |

### ۳) Image پین‌شده

`quay.io/thanos/thanos:v0.36.1`

### ۴) `.env`

```powershell
cd thanos
Copy-Item .env.example .env
```

| متغیر | پیش‌فرض |
|---|---|
| `THANOS_QUERY_PORT` | `29091` |
| `THANOS_SIDECAR_GRPC_PORT` | `29094` |
| `THANOS_SIDECAR_HTTP_PORT` | `29095` |
| `PROMETHEUS_NETWORK` | `molab_prometheus_net` |
| `DEMO_NETWORK` | `molab_demo_net` |

### ۵) Start / Stop / Health

```powershell
.\scripts\start.ps1
.\scripts\health-check.ps1
.\scripts\stop.ps1
```

### ۶) URL و Credential

| سرویس | آدرس | Auth |
|---|---|---|
| Thanos Query | http://127.0.0.1:29091 | بدون |
| Sidecar HTTP | http://127.0.0.1:29095 | بدون |
| Sidecar gRPC | `127.0.0.1:29094` | — |

### ۷) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:29091/-/healthy -UseBasicParsing
Invoke-WebRequest http://127.0.0.1:29091/-/ready -UseBasicParsing
Invoke-WebRequest http://127.0.0.1:29091/api/v1/stores -UseBasicParsing
```

### ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| شبکه/volume Prometheus نیست | ابتدا prometheus را start کنید |
| Query بدون store | سلامت sidecar و اتصال به `molab-prometheus:9090` |

### ۹) Backup

اسکریپت ندارد — از `prometheus/scripts/backup.ps1` (همان TSDB).

### ۱۰) DoD

- [ ] Query healthy/ready
- [ ] stores شامل sidecar
- [ ] query متریک موفق

مستند: [`thanos/docs/installation.md`](../../thanos/docs/installation.md)

---

## جدول مرجع سریع Image / پورت / وضعیت

| ابزار | پورت UI/API اصلی | وضعیت Lab |
|---|---|---|
| shared-demo-app | 28000, 28081 | ✅ Complete |
| zabbix | 28080 | ✅ Complete |
| prometheus | 29090 | ✅ Complete |
| blackbox | 29115 | ✅ Complete |
| grafana | 23000 | ✅ Complete |
| uptime-kuma | 23001 | ✅ Complete |
| loki | 23100 | ✅ Complete |
| jaeger | 16686 | ✅ Complete |
| zipkin | 9411 | ✅ Complete |
| victoriametrics | 8428 | ✅ Complete |
| influxdb | 8086 | ✅ Complete |
| opentelemetry | 24417 | ✅ Complete |
| elastic-stack | 25601 | ✅ Complete |
| signoz | 23301 | ✅ Complete |
| uptrace | 23431 | ✅ Complete |
| exporters | 29187 / 29121 | ✅ Complete |
| nagios | 28087 | ✅ Complete |
| thanos | 29091 | ✅ Complete (sidecar+query) |
| prtg | localhost HTTPS | ⚠️ Limited (Windows) |

---

## Backup سراسری (خلاصه اسکریپت‌های موجود)

| ابزار | اسکریپت |
|---|---|
| shared-demo-app | `backup.ps1` (Postgres) |
| zabbix | `backup.ps1` (+ `.sh`) |
| prometheus | `backup.ps1` |
| blackbox-exporter | `backup.ps1` |
| grafana | `backup.ps1` (+ `.sh`) |
| uptime-kuma | `backup.ps1` (+ `.sh`) |
| loki | `backup.ps1` |
| jaeger | `backup.ps1` (عمدتاً config) |
| victoriametrics | `backup.ps1` |
| zipkin / influx / otel / elastic / signoz / uptrace / nagios / thanos / prtg | بدون `backup.ps1` — volume/UI دستی |

Restore: معمولاً بازیابی volume یا import dump طبق گزارش‌های `reports/` هر پوشه.

---

## چک‌لیست Definition of Done — کل پروژه Lab

- [ ] [`ACCESS.md`](../../ACCESS.example.md) با URL/credential واقعی هم‌خوان است
- [ ] هر استک Complete: `.env` از example، `start` بدون خطای شبکه خارجی
- [ ] `health-check` یا smoke PowerShell برای هر ابزار Complete پاس شده
- [ ] `docs/installation.md` هر پوشه با این راهنمای مادر هم‌تراز است
- [ ] تنها Limited باقی‌مانده (PRTG) در [`FINAL-REPORT.md`](./FINAL-REPORT.md) ثبت شده
- [ ] nagios و thanos در ACCESS و `start-all.ps1` ثبت شده‌اند

---

## 20. sentry (GlitchTip — Sentry-compatible)

### ۱) معرفی کوتاه
پوشه `sentry/` = **GlitchTip** (`glitchtip/glitchtip:v4.2.2`)، نه Sentry self-hosted رسمی. سازگار با Sentry SDK/DSN؛ سبک‌تر برای Lab.

### ۲) پیش‌نیازها
RAM ~1–1.5 GB · پورت `28088` · شبکه `molab_demo_net`

### ۳) Imageهای پین‌شده
`postgres:16.6-alpine` · `redis:7.4.2-alpine` · `glitchtip/glitchtip:v4.2.2`

### ۴) `.env`
`SENTRY_UI_PORT=28088` · `POSTGRES_PASSWORD=Molab_Sentry_Pg_9x!Qp72` · `SECRET_KEY=change-me-molab-sentry-secret-key-32chars`

### ۵–۱۰) Start / URL / Smoke / DoD
```powershell
cd sentry
Copy-Item .env.example .env
.\scripts\start.ps1
Invoke-WebRequest http://127.0.0.1:28088/api/0/ -UseBasicParsing
```
UI: http://127.0.0.1:28088 — ثبت‌نام اول UI. مستند: [`sentry/docs/installation.md`](../../sentry/docs/installation.md)

---

## 21. netdata

### ۱) معرفی کوتاه
مانیتورینگ بلادرنگ Host/Container.

### ۲–۳) منابع و Image
پورت `28199` · Image `netdata/netdata:v2.2.6`

### ۴–۱۰)
```powershell
cd netdata
Copy-Item .env.example .env
docker compose up -d
Invoke-WebRequest http://127.0.0.1:28199/api/v1/info -UseBasicParsing
```
مستند: [`netdata/docs/installation.md`](../../netdata/docs/installation.md)

---

## 22. tempo

### ۱) معرفی کوتاه
Grafana Tempo برای Trace · OTLP Host `24347`/`24348`.

### ۲–۳) منابع و Image
پورت HTTP `23200` · Image `grafana/tempo:2.7.1`

### ۴–۱۰)
```powershell
cd tempo
Copy-Item .env.example .env
docker compose up -d
Invoke-WebRequest http://127.0.0.1:23200/ready -UseBasicParsing
```
Data Source Grafana: `http://molab-tempo:3200`. مستند: [`tempo/docs/installation.md`](../../tempo/docs/installation.md)

---

## 23. skywalking

### ۱) معرفی کوتاه
Apache SkyWalking APM (OAP + UI).

### ۲–۳) منابع و Image
UI `28091` · OAP HTTP `28090` · gRPC `28180` · Images `apache/skywalking-oap-server:10.1.0` و `apache/skywalking-ui:10.1.0`

### ۴–۱۰)
```powershell
cd skywalking
Copy-Item .env.example .env
docker compose up -d
Invoke-WebRequest http://127.0.0.1:28091 -UseBasicParsing
```
مستند: [`skywalking/docs/installation.md`](../../skywalking/docs/installation.md)

---

## 24. dozzle

### ۱) معرفی کوتاه
UI لاگ زنده کانتینرهای `molab-*`.

### ۲–۳) منابع و Image
پورت `28089` · Image `amir20/dozzle:v8.12.4`

### ۴–۱۰)
```powershell
cd dozzle
Copy-Item .env.example .env
docker compose up -d
Invoke-WebRequest http://127.0.0.1:28089 -UseBasicParsing
```
مستند: [`dozzle/docs/installation.md`](../../dozzle/docs/installation.md)

---

## جدول مرجع سریع Image / پورت / وضعیت (به‌روز)

| ابزار | پورت UI/API اصلی | وضعیت Lab |
|---|---|---|
| sentry (GlitchTip) | 28088 | ✅ Complete |
| netdata | 28199 | ✅ Complete |
| tempo | 23200 | ✅ Complete |
| skywalking | 28091 | ✅ Complete |
| dozzle | 28089 | ✅ Complete |

کاتالوگ کامل + SaaS: [`docs/fa/MONITORING-CATALOG.md`](./MONITORING-CATALOG.md) · انگلیسی: [`docs/en/MONITORING-CATALOG.md`](../en/MONITORING-CATALOG.md)

---

*آخرین هم‌ترازی با compose / `.env.example` / scripts: 2026-12-17*

