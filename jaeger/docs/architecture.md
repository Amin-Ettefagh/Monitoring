# معماری — Jaeger (MOLAB)

## اجزا

| سرویس | Image | نقش |
|---|---|---|
| `molab-jaeger` | `jaegertracing/all-in-one:1.62.0` | جمع‌آوری + UI |
| `molab-jaeger-tracegen` | build محلی | تولید trace نمونه + تماس با Demo |

## پورت‌ها

| Host | Container | استفاده |
|---|---|---|
| `16686` | `16686` | Jaeger UI |
| `14317` | `4317` | OTLP gRPC (مستقیم به Jaeger) |
| `14318` | `4318` | OTLP HTTP |

پورت‌های استاندارد `4317/4318` روی Host برای **OpenTelemetry Collector** رزرو شده‌اند.

## جریان trace

```
tracegen ──OTLP/gRPC──► Jaeger (یا OTel Collector ──► Jaeger)
Demo nginx ◄── HTTP ── tracegen (span parent)
```

## شبکه

`molab_jaeger_net` + `molab_demo_net` (external)