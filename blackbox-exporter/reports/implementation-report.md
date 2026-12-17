# گزارش پیاده‌سازی Blackbox Exporter — MOLAB

**تاریخ:** 2026-12-09  
**Image:** `prom/blackbox-exporter:v0.25.0`  
**Container:** `molab-blackbox`

---

## آدرس

| محل | مقدار |
|---|---|
| Metrics / probe | http://127.0.0.1:29115 |
| داخل `molab_demo_net` | `molab-blackbox:9115` |

---

## اهداف پروب (از Prometheus)

- `http://molab-demo-nginx/health`
- `http://molab-demo-api:8000/health`

---

## مستندات

- `../docs/architecture.md`
- `../docs/installation.md`
- `../docs/configuration.md`
- `../docs/testing.md`
- `../docs/troubleshooting.md`
- `capability-notes.md`