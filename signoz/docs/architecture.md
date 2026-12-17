# معماری SigNoz (نسخه سبک Lab)

## اجزا (بر پایه SigNoz 0.55)

| سرویس | تصویر | حافظه تقریبی (حد) |
|---|---|---|
| ZooKeeper | bitnami/zookeeper:3.7.1 | 384M |
| ClickHouse | clickhouse-server:24.1.2-alpine | 1536M |
| Schema Migrator | signoz-schema-migrator:0.102.10 | یک‌بار |
| Query Service | signoz/query-service:0.55.0 | 768M |
| Frontend | signoz/frontend:0.55.0 | 256M |
| OTel Collector | signoz-otel-collector:0.102.10 | 512M |
| Alertmanager | signoz/alertmanager:0.23.5 | 256M |

**جمع حدود نظری:** ~3.5–4 GB — روی Host شلوغ ممکن است OOM شود.

## پورت‌ها

| پورت | استفاده |
|---|---|
| `23301` | UI وب |
| `24317` | OTLP gRPC |
| `24318` | OTLP HTTP |

## شبکه

- `molab_signoz_net` — داخلی
- `molab_demo_net` — برای export تله‌متری از Demo API

## جریان Trace/Metric/Log

```text
Demo App (OTLP) ──► otel-collector ──► ClickHouse
                              ▲
                         query-service ◄── frontend (UI)
```

## تفاوت با Compose رسمی

- حذف hotrod، logspout، loadgen (صرفه‌جویی RAM)
- محدودیت `deploy.resources.limits` روی همه سرویس‌ها
- پین نسخه 0.55 / collector 0.102.10