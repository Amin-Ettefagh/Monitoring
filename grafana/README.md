# Grafana (MOLAB)

وضعیت: **Ready** — provisioning داشبورد، Prometheus datasource، alerting stub.

| مورد | مقدار |
|---|---|
| UI | http://127.0.0.1:23000 |
| Image | `grafana/grafana:11.4.0` |
| ورود | `GRAFANA_ADMIN_USER` / `GRAFANA_ADMIN_PASSWORD` در `.env` |
| وابستگی | Prometheus روی `molab_prometheus_net` (`molab-prometheus:9090`) |

## شروع
```powershell
.\scripts\start.ps1
.\scripts\verify-login.ps1
```

مستندات فارسی: [`docs/installation.md`](docs/installation.md)