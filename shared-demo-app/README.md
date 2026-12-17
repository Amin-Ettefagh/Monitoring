# Shared Demo App — محیط آزمایش مشترک

سرویس‌های واقعی برای تولید Metrics/Logs/Traffic جهت تست ابزارهای Monitoring.

## آدرس‌ها

| سرویس | آدرس |
|---|---|
| API مستقیم | http://127.0.0.1:28000 |
| Nginx (proxy) | http://127.0.0.1:28081 |
| RabbitMQ UI | http://127.0.0.1:25672 |
| PostgreSQL | `127.0.0.1:25433` |
| Redis | `127.0.0.1:26379` |

## Endpointهای API

| Method | Path | کاربرد تست |
|---|---|---|
| GET | `/health` | Health / وابستگی‌ها |
| GET | `/api/v1/ping` | Uptime / latency |
| GET | `/api/v1/stats` | DB + Redis |
| POST | `/api/v1/events` | Insert + Queue |
| GET | `/api/v1/slow` | Latency |
| GET | `/api/v1/error` | HTTP 500 |
| GET | `/api/v1/cpu-burn` | CPU load |
| GET | `/metrics` | Prometheus metrics |

## اجرا

```powershell
cd shared-demo-app
Copy-Item .env.example .env
.\scripts\start.ps1
.\scripts\health-check.ps1
```

## اجزا

- `api` — FastAPI
- `worker` — مصرف صف RabbitMQ
- `postgres` / `redis` / `rabbitmq`
- `nginx` — reverse proxy
- `loadgen` — ترافیک پیوسته سبک
