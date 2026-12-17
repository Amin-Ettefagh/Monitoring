# نصب — InfluxDB 2.x + Telegraf

## پیش‌نیاز

- `molab_demo_net` (ابتدا `shared-demo-app`)
- RAM ~1 GB؛ پورت Host `8086`

## Imageها

| سرویس | Image |
|---|---|
| influxdb | `influxdb:2.7.11` |
| telegraf | `telegraf:1.32.3` |

## نصب

```powershell
cd influxdb
Copy-Item .env.example .env
.\scripts\start.ps1
.\scripts\health-check.ps1
```

## `.env`

| متغیر | توضیح |
|---|---|
| `INFLUX_USER` / `INFLUX_PASSWORD` | ادمین اولیه |
| `INFLUX_ORG` | پیش‌فرض `molab` |
| `INFLUX_BUCKET` | پیش‌فرض `metrics` |
| `INFLUX_TOKEN` | توکن API (در telegraf هم استفاده می‌شود) |

> **توجه:** `DOCKER_INFLUXDB_INIT_MODE=setup` فقط اولین بار روی volume خالی اجرا می‌شود.

## UI و دسترسی

- http://127.0.0.1:8086
- کاربر: `molab` — رمز و token در `.env` / [`ACCESS.md`](../../ACCESS.md)

## Smoke

```powershell
Invoke-RestMethod http://127.0.0.1:8086/health
docker exec molab-influxdb influx ping
```

## توقف

```powershell
.\scripts\stop.ps1
```

## مشکلات متداول

- **Init تکراری:** اگر token اشتباه است ولی volume قدیمی است، volume `molab_influx_data` را حذف کنید (از دست رفتن داده Lab).

## DoD

- [ ] UI login
- [ ] bucket `metrics` و داده از Telegraf

[`INSTALLATION-MASTER-GUIDE.md`](../../INSTALLATION-MASTER-GUIDE.md)