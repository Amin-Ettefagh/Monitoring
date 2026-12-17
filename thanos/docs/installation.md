# نصب و راه‌اندازی Thanos (Lab سبک)

## پیش‌نیازها
- Docker Engine + Compose
- Stack `prometheus` در حال اجرا (شبکه `molab_prometheus_net` + volume `molab_prometheus_data`)
- پورت‌های آزاد: `29091`, `29094`, `29095`
- حدود ۵۱۲–۹۰۰ مگابایت RAM آزاد

## نسخه‌ها (Pin شده)
| Image | Tag |
|---|---|
| quay.io/thanos/thanos | `v0.36.1` |

## معماری Lab (MVP)
فقط **Query + Sidecar** روی volume مشترک Prometheus. بدون MinIO/Compactor اجباری.

فایل مرجع compose: `docker-compose.lab.yml` (اسکریپت‌ها همین را ترجیح می‌دهند).

## تغییر Prometheus
فلگ‌های سازگار با Thanos در `prometheus/docker-compose.yml`:
`--storage.tsdb.min-block-duration=2h` و `--storage.tsdb.max-block-duration=2h`
و `external_labels.replica: A` در `prometheus.yml`.

## دستور اجرا
```powershell
cd prometheus
.\scripts\start.ps1

cd ..\thanos
Copy-Item .env.example .env
.\scripts\start.ps1
.\scripts\health-check.ps1
```

## پورت‌ها
| Host | سرویس |
|---|---|
| `127.0.0.1:29091` | Query UI/API |
| `127.0.0.1:29094` | Sidecar gRPC |
| `127.0.0.1:29095` | Sidecar HTTP |

## توقف
```powershell
.\scripts\stop.ps1
```
