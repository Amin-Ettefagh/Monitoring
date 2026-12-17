# نصب — shared-demo-app

## ۱) معرفی

استک Demo مشترک Lab: Postgres، Redis، RabbitMQ، API، Worker، Nginx و Load Generator. شبکه Docker **`molab_demo_net`** از اینجا ساخته می‌شود.

## ۲) پیش‌نیازها

| منبع | مقدار |
|---|---|
| Docker Engine ≥ 24، Compose v2 | — |
| RAM | ~1.5–2 GB عملی |
| Disk | ~2 GB |
| پورت‌ها | `28000`, `28081`, `25433`, `26379`, `25672`, `25671` |

## ۳) Imageهای پین‌شده

| سرویس | Image |
|---|---|
| postgres | `postgres:16.6-alpine` |
| redis | `redis:7.4.2-alpine` |
| rabbitmq | `rabbitmq:3.13.7-management-alpine` |
| api | `molab-demo-api:1.0.0` (build) |
| worker | `molab-demo-worker:1.0.0` (build) |
| nginx | `nginx:1.27.3-alpine` |
| loadgen | `curlimages/curl:8.11.1` |

## ۴) `.env`

```powershell
cd shared-demo-app
Copy-Item .env.example .env
```

| متغیر | پیش‌فرض | توضیح |
|---|---|---|
| `POSTGRES_*` | demo / demo_user / `25433` | دیتابیس |
| `REDIS_PASSWORD` / `PORT` | / `26379` | Redis با auth |
| `RABBITMQ_*` | demo_mq / `25672`/`25671` | Mgmt + AMQP |
| `API_PORT` / `NGINX_PORT` | `28000` / `28081` | HTTP |
| `API_SECRET` | — | Secret داخلی |

Credential نمونه: [`../../ACCESS.md`](../../ACCESS.md)

## ۵) Start / Stop / Health

```powershell
.\scripts\start.ps1           # up -d --build
.\scripts\health-check.ps1
.\scripts\stop.ps1
```

## ۶) URL و Credential

| سرویس | آدرس | کاربر / رمز |
|---|---|---|
| API | http://127.0.0.1:28000 | — |
| Nginx | http://127.0.0.1:28081 | — |
| RabbitMQ | http://127.0.0.1:25672 | از `.env` / ACCESS |
| Postgres / Redis | `25433` / `26379` | از `.env` / ACCESS |

## ۷) Smoke test

```powershell
Invoke-RestMethod http://127.0.0.1:28000/health
Invoke-RestMethod http://127.0.0.1:28081/health
docker network ls | Select-String molab_demo_net
```

## ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| Build شکست | BuildKit؛ مسیر `app/` و `worker/` |
| پورت اشغال | پروسه مزاحم را ببندید |
| سایر استک‌ها شبکه نمی‌بینند | همین استک را اول start کنید |

## ۹) Backup

```powershell
.\scripts\backup.ps1   # pg_dump → backups/
```

## ۱۰) DoD

- [ ] همه containerها healthy/running
- [ ] `molab_demo_net` موجود است
- [ ] RabbitMQ UI با credential از `.env` باز می‌شود

[`../../INSTALLATION-MASTER-GUIDE.md`](../../INSTALLATION-MASTER-GUIDE.md)
