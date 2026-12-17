# نصب Uptrace v2

## ۱) معرفی

APM مبتنی بر OpenTelemetry با ClickHouse + PostgreSQL + Redis برای Lab MOLAB.

## ۲) پیش‌نیازها

| منبع | مقدار |
|---|---|
| RAM | **2.5–3 GB** (CH تا 1536M + PG 512M + Uptrace 768M + Redis) |
| پورت Host | UI `23431`؛ OTLP gRPC `24331` |
| شبکه | `molab_demo_net` (ابتدا `shared-demo-app`) |

## ۳) Imageهای پین‌شده (`docker-compose.yml`)

| سرویس | Image |
|---|---|
| uptrace | `uptrace/uptrace:2.0.1` |
| clickhouse | `clickhouse/clickhouse-server:25.3` |
| postgres | `postgres:17-alpine` |
| redis | `redis:7.4.2-alpine` |

## ۴) `.env`

```powershell
cd uptrace
Copy-Item .env.example .env
# اگر POSTGRES/CLICKHOUSE password عوض شد، configs/uptrace.yml را هم‌تراز کنید
```

| متغیر | پیش‌فرض | توضیح |
|---|---|---|
| `UPTRACE_UI_PORT` | `23431` | UI |
| `UPTRACE_OTLP_GRPC_PORT` | `24331` | OTLP روی Host |
| `POSTGRES_USER` / `PASSWORD` / `DB` | `uptrace` | Postgres |
| `CLICKHOUSE_*` | `uptrace` | ClickHouse |
| `UPTRACE_SECRET` | `change-me-molab-uptrace-secret` | Secret اپ |
| `UPTRACE_ADMIN_PASSWORD` | `admin` | ورود UI |
| `UPTRACE_PROJECT_TOKEN` | `project1_secret` | توکن پروژه |

## ۵) Start / Stop / Health

```powershell
.\scripts\start.ps1
# صبر برای healthy شدن ClickHouse (start_period تا 90s)
docker compose ps
.\scripts\stop.ps1
```

## ۶) URL و Credential

| مورد | مقدار |
|---|---|
| UI | http://127.0.0.1:23431 |
| Login | `admin@uptrace.local` / `admin` |
| DSN نمونه | `http://project1_secret@127.0.0.1:23431?grpc=24331` |

مرجع: [`../../ACCESS.md`](../../ACCESS.md)

## ۷) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:23431/uptrace/health -UseBasicParsing
docker compose ps
```

ارسال OTLP:

```text
OTEL_EXPORTER_OTLP_ENDPOINT=http://127.0.0.1:23431
OTEL_EXPORTER_OTLP_HEADERS=uptrace-dsn=http://project1_secret@127.0.0.1:23431?grpc=24331
```

## ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| ClickHouse unhealthy | RAM/disk؛ لاگ `molab-uptrace-clickhouse` |
| mismatch رمز | `.env` ↔ `configs/uptrace.yml` |
| وضعیت Lab | ⚠️ Limited — ACCESS |

## ۹) Backup

اسکریپت ندارد. در صورت نیاز volumeهای `molab_uptrace_ch` و `molab_uptrace_pg` را tar کنید.

## ۱۰) DoD

- [ ] `/uptrace/health` OK
- [ ] پروژه با token در UI

[`INSTALLATION-MASTER-GUIDE.md`](../../INSTALLATION-MASTER-GUIDE.md)
