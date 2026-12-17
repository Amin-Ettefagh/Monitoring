# عیب‌یابی Thanos

## Query unhealthy / بدون داده

```powershell
docker logs molab-thanos-query --tail 50
docker logs molab-thanos-sidecar --tail 50
```

Sidecar باید به `prometheus:9090` و مسیر `/prometheus` دسترسی داشته باشد.

## Sidecar خطای bucket

- `minio-init` باید یک‌بار با موفقیت تمام شده باشد: `docker compose ps -a`
- credential در `bucket.yaml` را با `.env` مقایسه کنید

## Prometheus scrape قرمز

```powershell
docker logs molab-thanos-prometheus --tail 40
```

اگر فقط `molab-blackbox` down است، stack `blackbox-exporter` را بالا بیاورید یا job `demo-http-probe` را از `prometheus.yml` حذف کنید.

## پورت در تداخل

پورت‌های 29000–29095 را در `ACCESS.md` با سایر stackها چک کنید.

## شروع مجدد تمیز (بدون حذف volume)

```powershell
docker compose restart
```