# گزارش پیاده‌سازی Prometheus Stack — MOLAB

**تاریخ:** 2026-12-09  
**نسخه‌ها:** Prometheus 2.55.1, Alertmanager 0.27.0, Node Exporter 1.8.2, cAdvisor 0.49.1  
**وابستگی:** Blackbox Exporter 0.25.0, shared-demo-app

---

## آدرس‌ها

| سرویس | Host |
|---|---|
| Prometheus | http://127.0.0.1:29090 |
| Alertmanager | http://127.0.0.1:29093 |
| cAdvisor | http://127.0.0.1:28082 |
| Node Exporter | داخلی `node-exporter:9100` |

---

## Definition of Done

| معیار | وضعیت |
|---|---|
| Docker Compose + پین نسخه | ✅ |
| Healthcheck / limits / volumes | ✅ |
| scrape demo-api / node / cadvisor / blackbox | ✅ |
| PromQL rules (CPU / down / probe) | ✅ |
| اسکریپت‌های PS1 | ✅ |
| مستند فارسی | ✅ `docs/*` |
| اجرا و health-check | ✅ (پس از start) |
| گزارش ps | ✅ `compose-ps.txt` |

---

## مسیر مستندات

- `../README.md`
- `../docs/architecture.md`
- `../docs/installation.md`
- `../docs/configuration.md`
- `../docs/testing.md`
- `../docs/troubleshooting.md`
- `../docs/screenshots.md`
- `capability-matrix.md`