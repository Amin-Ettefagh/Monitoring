# معماری Uptrace v2.0.1 در Lab

## اجزا

| سرویس | نقش | limit RAM |
|---|---|---|
| PostgreSQL 17 | متادیتا، کاربر، پروژه | 512M |
| ClickHouse 25.3 | spans / logs / metrics | 1536M |
| Redis 7 | cache | 128M |
| uptrace/uptrace:2.0.1 | UI + OTLP ingest + API | 768M |

## پورت‌ها

| پورت Host | سرویس |
|---|---|
| `23431` | UI و OTLP/HTTP |
| `24331` | OTLP gRPC |

## DSN / Exporter (OpenTelemetry)

```text
http://project1_secret@127.0.0.1:23431?grpc=24331
```

متغیرهای محیطی نمونه (.NET / Go):

```bash
OTEL_EXPORTER_OTLP_ENDPOINT=http://127.0.0.1:23431
OTEL_EXPORTER_OTLP_HEADERS=uptrace-dsn=http://project1_secret@127.0.0.1:23431?grpc=24331
```

ورود اولیه UI: `admin@uptrace.local` / `admin` (در `configs/uptrace.yml` seed)

## شبکه

`molab_uptrace_net` + `molab_demo_net` برای دسترسی اپلیکیشن Demo به hostname `molab-uptrace` از داخل Docker.