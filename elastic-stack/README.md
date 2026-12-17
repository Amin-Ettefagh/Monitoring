# Elastic Stack (ELK) — MOLAB

Elasticsearch **8.15.3** + Kibana + Logstash با محدودیت سخت حافظه برای Host شلوغ.

| سرویس | URL |
|---|---|
| Kibana | http://127.0.0.1:25601 |
| Elasticsearch | http://127.0.0.1:29200 |
| Logstash Beats | `localhost:25044` |
| Logstash TCP/JSON | `localhost:25000` |

## شروع

```powershell
.\scripts\start.ps1
```

مستندات: [`docs/installation.md`](docs/installation.md) · [`docs/architecture.md`](docs/architecture.md)

گزارش وضعیت: [`reports/implementation-report.md`](reports/implementation-report.md)