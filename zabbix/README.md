# Zabbix 7.0.9 — آزمایشگاه MOLAB

پیاده‌سازی عملی Zabbix Server + Web + PostgreSQL + Agent2 با اتصال به محیط `shared-demo-app`.

## آدرس‌ها

| سرویس | آدرس |
|---|---|
| Web UI | http://127.0.0.1:28080 |
| Server (trapper) | `127.0.0.1:28051` |
| Agent (داخل شبکه Docker) | پورت `10050` |

**ورود:** کاربر `Admin` — رمز در `.env` فیلد `ZABBIX_ADMIN_PASSWORD`  
نمونه آزمایشگاهی: `Molab_Secure_9x!Qp72` (رمز پیش‌فرض `zabbix` بعد از bootstrap تغییر کرده است)

## اجزا

| Container | Image | نقش |
|---|---|---|
| `molab-zabbix-postgres` | `postgres:16.6-alpine` | دیتابیس |
| `molab-zabbix-server` | `zabbix/zabbix-server-pgsql:alpine-7.0.9` | موتور مانیتورینگ |
| `molab-zabbix-web` | `zabbix/zabbix-web-nginx-pgsql:alpine-7.0.9` | Frontend |
| `molab-zabbix-agent` | `zabbix/zabbix-agent2:alpine-7.0.9` | Agent اصلی |
| `molab-zabbix-agent-demo` | `zabbix/zabbix-agent2:alpine-7.0.9` | Agent کنار Demo App |

## پیش‌نیاز

1. اجرای `shared-demo-app` (شبکه `molab_demo_net`)
2. Docker Compose

```powershell
cd ..\shared-demo-app
.\scripts\start.ps1
cd ..\zabbix
Copy-Item .env.example .env
.\scripts\start.ps1
# پس از آماده شدن UI:
.\scripts\bootstrap-zabbix.ps1 -NewPassword "Molab_Secure_9x!Qp72"
.\scripts\health-check.ps1
.\scripts\test-scenarios.ps1
```

## مستندات فارسی

- [`docs/architecture.md`](./docs/architecture.md)
- [`docs/installation.md`](./docs/installation.md)
- [`docs/configuration.md`](./docs/configuration.md)
- [`docs/testing.md`](./docs/testing.md)
- [`docs/troubleshooting.md`](./docs/troubleshooting.md)
- [`docs/screenshots.md`](./docs/screenshots.md)
- [`reports/implementation-report.md`](./reports/implementation-report.md)

## Backup / Restore

```powershell
.\scripts\backup.ps1
# Restore نمونه:
# Get-Content .\backups\zabbix-pg-XXXX.sql | docker compose exec -T zabbix-postgres psql -U zabbix zabbix
```
