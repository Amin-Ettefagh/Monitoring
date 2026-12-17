# Blackbox Exporter — MOLAB Lab

وضعیت: **Complete**

| Container | Image | Host port |
|---|---|---|
| molab-blackbox | prom/blackbox-exporter:v0.25.0 | 127.0.0.1:29115 |

```powershell
.\scripts\start.ps1
.\scripts\health-check.ps1
```

Prometheus این exporter را برای پروب healthهای Demo scrape می‌کند.

مستندات: [`docs/installation.md`](docs/installation.md)