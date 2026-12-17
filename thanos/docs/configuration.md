# پیکربندی Thanos Lab

## فایل‌ها

| فایل | کاربرد |
|---|---|
| `configs/prometheus.yml` | scrape داخلی Demo |
| `configs/bucket.yaml` | S3/MinIO برای Sidecar، Store، Compact |
| `.env` | پورت‌ها و credential MinIO |

## همگام‌سازی MinIO و bucket.yaml

کلیدهای `access_key` / `secret_key` در `bucket.yaml` باید با `MINIO_ROOT_USER` / `MINIO_ROOT_PASSWORD` در `.env` یکسان باشند. پس از تغییر رمز، هر دو را به‌روز کنید و stack را recreate کنید.

## بلوک TSDB

Prometheus داخلی:

```text
--storage.tsdb.min-block-duration=2h
--storage.tsdb.max-block-duration=2h
```

برای آپلود منظم به MinIO لازم است.

## اتصال به Prometheus اصلی (پیشرفته)

اگر بخواهید `molab-prometheus` را هم در Query ببینید بدون اشتراک volume:

1. remote_write به Thanos Receive (در این Lab پیاده نشده)، یا
2. انتقال stack Prometheus به همان compose با sidecar (تغییر بزرگ‌تر).

مستندات `prometheus/` را برای Grafana datasource فعلی حفظ کنید.