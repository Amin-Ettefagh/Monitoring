# معماری — Grafana Loki (MOLAB)

## هدف
جمع‌آوری و نگه‌داری کوتاه‌مدت لاگ کانتینرهای Docker (به‌ویژه `molab-demo-*`) با Promtail و ذخیره‌سازی تک‌گره Loki.

## اجزا

| سرویس | Image | نقش |
|---|---|---|
| `molab-loki` | `grafana/loki:3.3.2` | ingest + query API |
| `molab-loki-promtail` | `grafana/promtail:3.3.2` | کشف لاگ از `docker.sock` (read-only) |

## جریان داده

```
Docker containers (stdout/stderr)
        │
        ▼
  Promtail (docker_sd)
        │  HTTP push
        ▼
  Loki :3100  ──►  Host 127.0.0.1:23100
```

## شبکه

- `molab_loki_net` — ارتباط داخلی Loki ↔ Promtail
- `molab_demo_net` (external) — اتصال به پشته Demo (در صورت نیاز به scrape اضافه)

## محدودیت منابع

هر سرویس `deploy.resources.limits` در `docker-compose.yml` دارد (CPU/RAM متوسط برای لپ‌تاپ شلوغ).

## UI/Query

Loki API بدون UI داخلی است؛ برای کاوش لاگ می‌توان از Grafana، LogCLI، یا `scripts/send-query.ps1` استفاده کرد.