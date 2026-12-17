# Prometheus Stack — MOLAB Lab

وضعیت: **Complete** (Stack محلی + مستندات فارسی)

## سرویس‌ها

| Container | Image | Host port |
|---|---|---|
| molab-prometheus | prom/prometheus:v2.55.1 | 127.0.0.1:29090 |
| molab-alertmanager | prom/alertmanager:v0.27.0 | 127.0.0.1:29093 |
| molab-node-exporter | prom/node-exporter:v1.8.2 | (internal) |
| molab-cadvisor | gcr.io/cadvisor/cadvisor:v0.49.1 | 127.0.0.1:28082 |

## شروع سریع

```powershell
.\scripts\start.ps1
.\scripts\health-check.ps1
```

پیش‌نیاز: `shared-demo-app` و ترجیحاً `blackbox-exporter`.

مستندات: [`docs/installation.md`](docs/installation.md)