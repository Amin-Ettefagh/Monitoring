# گزارش پیاده‌سازی Thanos — MOLAB

**تاریخ:** 2026-12-15  
**Thanos:** `quay.io/thanos/thanos:v0.37.2`  
**MinIO:** `elestio/minio:latest` (pull رسمی `minio/minio` روی این میزبان مسدود بود؛ init bucket با `amazon/aws-cli`)

---

## آدرس‌ها

| سرویس | URL |
|---|---|
| Query | http://127.0.0.1:29094 |
| Prometheus (داخلی) | http://127.0.0.1:29095 |
| MinIO API | http://127.0.0.1:29000 |
| MinIO Console | http://127.0.0.1:29001 |

---

## معماری انتخاب‌شده

Prometheus داخلی + Sidecar (volume مشترک) + Query + Store + Compact + MinIO.

جدا از `molab-prometheus:29090` تا volume TSDB اصلی دست‌نخورده بماند.

---

## مستندات

- `../docs/architecture.md`
- `../docs/installation.md`
- `../docs/configuration.md`
- `../docs/testing.md`
- `../docs/troubleshooting.md`
- `../docs/screenshots.md`