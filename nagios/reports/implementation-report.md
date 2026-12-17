# گزارش پیاده‌سازی Nagios — MOLAB

**تاریخ:** 2026-12-15  
**Image:** `jasonrivers/nagios:4.4.14@sha256:d3c2ca5fe52f9f0b62cbdad737a54541eabc79b42fc5f3acf79e4f8803858dcb`  
**Container:** `molab-nagios`

> تگ‌های `4.5.9` / `4.5.1` روی Docker Hub موجود نبودند؛ از `4.4.14` با digest ثابت استفاده شد.

---

## آدرس و دسترسی

| محل | مقدار |
|---|---|
| UI | http://127.0.0.1:28086/nagios/ |
| کاربر | `nagiosadmin` (از `.env`) |
| شبکه | `molab_demo_net` |

---

## اهداف مانیتور

| Host | Check |
|---|---|
| `molab-demo-nginx` | `check_http` → `/health` |

---

## مستندات

- `../docs/architecture.md`
- `../docs/installation.md`
- `../docs/configuration.md`
- `../docs/testing.md`
- `../docs/troubleshooting.md`
- `../docs/screenshots.md`