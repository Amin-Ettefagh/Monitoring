# نصب Postgres / Redis Exporters

## ۱) معرفی

Exporterهای مکمل برای scrape متریک‌های **Postgres** و **Redis** اپ Demo (`shared-demo-app`) توسط Prometheus.

## ۲) پیش‌نیازها

| منبع | مقدار |
|---|---|
| RAM | حدود 256M (هر سرویس limit 128M) |
| پورت Host | `29187` (postgres)، `29121` (redis) |
| شبکه | `molab_demo_net` + `molab_prometheus_net` (external) |
| وابستگی | `shared-demo-app` و `prometheus` در حال اجرا |

## ۳) Image پین‌شده

| سرویس | Image |
|---|---|
| postgres-exporter | `prometheuscommunity/postgres-exporter:v0.17.1` |
| redis-exporter | `oliver006/redis_exporter:v1.74.0-alpine` |

## ۴) `.env`

```powershell
cd exporters
Copy-Item .env.example .env
```

| متغیر | پیش‌فرض |
|---|---|
| `POSTGRES_EXPORTER_PORT` | `29187` |
| `REDIS_EXPORTER_PORT` | `29121` |
| `POSTGRES_HOST` | `molab-demo-postgres` |
| `POSTGRES_USER` | `demo_user` |
| `POSTGRES_PASSWORD` | از ACCESS / demo `.env` |
| `REDIS_HOST` | `molab-demo-redis` |
| `REDIS_PASSWORD` | از ACCESS / demo `.env` |
| `DEMO_NETWORK` | `molab_demo_net` |
| `COMPOSE_PROJECT_NAME` | `molab-exporters` |

## ۵) Start / Stop / Health

```powershell
.\scripts\start.ps1
.\scripts\health-check.ps1
.\scripts\stop.ps1
.\scripts\backup.ps1
```

## ۶) URL و Credential

| محل | مقدار |
|---|---|
| Postgres exporter | http://127.0.0.1:29187/metrics |
| Redis exporter | http://127.0.0.1:29121/metrics |
| داخل شبکه Prom | `molab-postgres-exporter:9187` / `molab-redis-exporter:9121` |
| Auth | بدون (Lab) |

## ۷) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:29187/metrics -UseBasicParsing
Invoke-WebRequest http://127.0.0.1:29121/metrics -UseBasicParsing
```

## ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| شبکه external نیست | Demo و Prometheus را اول بالا بیاورید |
| Postgres scrape fail | رمز/`demo_user` را با ACCESS هم‌تراز کنید؛ کانتینر `molab-demo-postgres` سالم باشد |
| Redis scrape fail | `REDIS_PASSWORD` و کانتینر `molab-demo-redis` را چک کنید |

## ۹) Backup

```powershell
.\scripts\backup.ps1
```

(فقط config — بدون state)

## ۱۰) DoD

- [ ] `/metrics` هر دو exporter پاسخ 200
- [ ] jobهای `postgres-exporter` و `redis-exporter` در Prometheus UP

[`INSTALLATION-MASTER-GUIDE.md`](../../INSTALLATION-MASTER-GUIDE.md) · [`ACCESS.md`](../../ACCESS.md)
