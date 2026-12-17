# معماری Grafana در MOLAB

```
[مرورگر] → 127.0.0.1:23000 → molab-grafana
                                    │
           ┌────────────────────────┼────────────────────────┐
           │                        │                        │
   molab_grafana_net          molab_demo_net         molab_prometheus_net
   (شبکه اختصاصی)            (دسترسی به سرویس‌های دمو)   (اتصال به Prometheus)
```

## اجزا
| جزء | نام کانتینر | Volume |
|---|---|---|
| Grafana | `molab-grafana` | `molab_grafana_data` |

## Provisioning
- **Datasource:** Prometheus با UID `molab-prometheus`
- **Dashboards:** پوشه `MOLAB` — چهار داشبورد JSON در `configs/dashboards/`
- **Alerting:** contact point `molab-webhook-stub` + قانون `molab-target-down` در پوشه `MOLAB Alerts`

## محدودیت‌های عمدی
- Webhook تماس هشدار به `127.0.0.1:65535` (stub) — برای تحویل واقعی باید SMTP یا webhook معتبر تنظیم شود.
- متریک‌های `demo_http_*` و `container_*` پس از scrape در Prometheus پر می‌شوند.