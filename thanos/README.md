# Thanos — MOLAB Lab

استک فعلی: **sidecar + query** (بدون MinIO/store/compact در compose).

| مورد | مقدار |
|---|---|
| Query UI | http://127.0.0.1:29091 |
| Sidecar gRPC | `127.0.0.1:29094` |
| Sidecar HTTP | http://127.0.0.1:29095 |
| Image | `quay.io/thanos/thanos:v0.36.1` |
| وابستگی | `molab_prometheus_net` + volume `molab_prometheus_data` |

```powershell
Copy-Item .env.example .env
.\scripts\start.ps1
.\scripts\health-check.ps1
```

Prometheus اصلی Lab: http://127.0.0.1:29090 — sidecar به `molab-prometheus:9090` و همان TSDB وصل است.

مستندات: [`docs/installation.md`](./docs/installation.md) · [`../INSTALLATION-MASTER-GUIDE.md`](../INSTALLATION-MASTER-GUIDE.md) · [`../ACCESS.md`](../ACCESS.md)
