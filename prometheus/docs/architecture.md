# معماری Prometheus Stack — MOLAB

## ۱. معرفی

**Prometheus** سیستم مانیتورینگ Pull-based با مدل زمانی (TSDB) و زبان PromQL است. در این Lab یک **Mini-Stack** شامل Prometheus، Alertmanager، Node Exporter و cAdvisor روی Docker اجرا می‌شود و از طریق شبکه مشترک به Demo App و Blackbox Exporter متصل است.

### مزایا در Lab
- جمع‌آوری متریک اپلیکیشن (`/metrics` روی FastAPI)
- متریک Host (Node Exporter) و Container (cAdvisor)
- Synthetic checks از طریق Blackbox (پوشه جدا)
- قوانین هشدار PromQL و مسیر Alertmanager

### محدودیت‌ها
- نگهداری داده محدود به retention محلی (۱۵ روز)
- Alerting در Lab بدون کانال خارجی (فقط UI)
- Node/cAdvisor روی Windows/WSL2 به mountهای host وابسته است

---

## ۲. نمودار

```text
 molab_demo_net (external)
 ┌─────────────────────────────────────────────────────────────┐
 │ molab-demo-api:8000/metrics   molab-demo-nginx/health      │
 │ molab-blackbox:9115  ←── HTTP probes                        │
 └───────────────────────────┬─────────────────────────────────┘
                             │ scrape
 ┌───────────────────────────▼─────────────────────────────────┐
 │ molab_prometheus_net                                        │
 │  molab-prometheus:9090 ──► molab_alertmanager_data           │
 │       │ rules ──► molab-alertmanager:9093                   │
 │       ├── node-exporter:9100 (no host port)                 │
 │       └── cadvisor:8080 ── host 127.0.0.1:28082             │
 └─────────────────────────────────────────────────────────────┘
```

### جریان داده
1. Prometheus هر ۱۵ ثانیه اهداف را scrape می‌کند.
2. قوانین در `molab.rules.yml` هر ۱۵ ثانیه ارزیابی می‌شوند.
3. هشدارهای firing به Alertmanager ارسال می‌شوند.
4. Blackbox از job `blackbox-http` با `metrics_path=/probe` فراخوانی می‌شود.

---

## ۳. تصمیم‌های طراحی

| موضوع | انتخاب |
|---|---|
| نسخه Image | پین‌شده (بدون `latest`) |
| پورت Prometheus | `127.0.0.1:29090` |
| Node Exporter | فقط داخل شبکه (۹۱۰۰) |
| شبکه Demo | `molab_demo_net` external |
| Volume | `molab_prometheus_data`, `molab_alertmanager_data` |

---

## ۴. وابستگی‌ها

- `shared-demo-app` باید قبل از این Stack اجرا شود.
- `blackbox-exporter` باید برای jobهای probe در حال اجرا باشد (`start.ps1` در صورت نیاز آن را بالا می‌آورد).