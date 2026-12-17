# Exporters — Postgres + Redis (MOLAB Lab)

وضعیت: **Complete**

| Container | Image | Host port |
|---|---|---|
| molab-postgres-exporter | prometheuscommunity/postgres-exporter:v0.17.1 | 127.0.0.1:29187 |
| molab-redis-exporter | oliver006/redis_exporter:v1.74.0-alpine | 127.0.0.1:29121 |

اتصال به DBهای `shared-demo-app` روی `molab_demo_net`؛ scrape توسط Prometheus روی `molab_prometheus_net`.

```powershell
.\scripts\start.ps1
.\scripts\health-check.ps1
```

مستندات: [`docs/installation.md`](docs/installation.md)
