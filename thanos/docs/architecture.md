# معماری Thanos در آزمایشگاه MOLAB

## معرفی
Thanos لایه Query/StoreAPI روی Prometheus است. در این Lab نسخه سبک Query + Sidecar پیاده شده است.

## نمودار
```text
Browser → 127.0.0.1:29091 → molab-thanos-query
                                 │ gRPC
                                 ▼
                        molab-thanos-sidecar:10901
                                 │
                    TSDB volume + Prometheus HTTP
                                 │
                        molab-prometheus:9090
                        volume: molab_prometheus_data
```

## شبکه‌ها
- `molab_thanos_net`
- `molab_prometheus_net` (external)
- `molab_demo_net` (external)

## محدودیت Lab
Object Storage / Store-Gateway / Compactor عمداً حذف شده‌اند تا منابع Docker Desktop سبک بماند. نمونه FILESYSTEM: `configs/bucket.yml`.
