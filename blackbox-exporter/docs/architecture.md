# معماری Blackbox Exporter — MOLAB

## نقش

**Blackbox Exporter** endpointهای HTTP/TCP/ICMP را از بیرون (سطح شبکه) بررسی می‌کند. Prometheus خود exporter را scrape نمی‌کند تا «نتیجه پروب» را بسنجد؛ بلکه با `metrics_path=/probe` و پارامتر `target` درخواست می‌دهد.

## معماری Lab

```text
Prometheus (molab_demo_net)
    │  GET /probe?module=http_2xx&target=...
    ▼
molab-blackbox:9115  ──HTTP──►  molab-demo-nginx/health
                         ──HTTP──►  molab-demo-api:8000/health
```

- Container: `molab-blackbox`
- Image: `prom/blackbox-exporter:v0.25.0`
- Host: `127.0.0.1:29115` → container `9115`
- شبکه: فقط `molab_demo_net` (external)

## ماژول‌ها

در `configs/blackbox.yml`:

- `http_2xx` — GET با انتظار status 200 (پیش‌فرض health checks)
- `http_get_slow` — timeout بلندتر برای آزمایش‌های بعدی