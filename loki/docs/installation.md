# نصب — Loki + Promtail

## معرفی

ذخیره لاگ (Loki) و shipper لاگ container (Promtail) برای Explore در Grafana.

## پیش‌نیاز

1. Docker Desktop روی Windows
2. `shared-demo-app` → `molab_demo_net`
3. Grafana (شبکه `molab_grafana_net` از Loki compose)
4. دسترسی read-only به Docker socket برای Promtail

## Imageها

| سرویس | Image |
|---|---|
| loki | `grafana/loki:3.3.2` |
| promtail | `grafana/promtail:3.3.2` |

## پورت

`127.0.0.1:23100` → Loki HTTP (`3100` داخل container)

## نصب

```powershell
cd loki
Copy-Item .env.example .env
.\scripts\start.ps1
.\scripts\health-check.ps1
```

## `.env`

| متغیر | پیش‌فرض |
|---|---|
| `LOKI_HTTP_PORT` | 23100 (مستند؛ در compose فعلاً 23100 ثابت) |
| `DEMO_NETWORK` | molab_demo_net |

## Grafana

Explore → datasource Loki (اگر provision نشده، URL `http://molab-loki:3100` از شبکه Grafana).

## Smoke

```powershell
Invoke-WebRequest http://127.0.0.1:23100/ready -UseBasicParsing
.\scripts\send-query.ps1
```

## Backup

```powershell
.\scripts\backup.ps1
```

## توقف

```powershell
.\scripts\stop.ps1
```

## مشکلات

- Promtail بدون لاگ: برچسب container در `promtail-config.yml`
- Grafana به Loki وصل نمی‌شود: هر دو stack up و شبکه `molab_grafana_net`

## DoD

- [ ] `/ready` OK
- [ ] query لاگ در Grafana

[`INSTALLATION-MASTER-GUIDE.md`](../../INSTALLATION-MASTER-GUIDE.md)