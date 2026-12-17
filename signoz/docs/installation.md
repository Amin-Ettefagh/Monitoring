# نصب SigNoz در Lab

## معرفی

APM یکپارچه OpenTelemetry با ClickHouse — نسخه سبک Lab (بدون hotrod/logspout).

## پیش‌نیاز

- `molab_demo_net`
- RAM **~4 GB آزاد**؛ Disk چند GB برای ClickHouse
- زمان cold start: 5–10 دقیقه

## Imageها (پین‌شده)

| سرویس | Image |
|---|---|
| clickhouse | `clickhouse/clickhouse-server:24.8` |
| zookeeper | `zookeeper:3.8.4` |
| schema-migrator | `signoz/signoz-schema-migrator:0.102.10` |
| query-service | `signoz/query-service:0.55.0` |
| frontend | `signoz/frontend:0.55.0` |
| otel-collector | `signoz/signoz-otel-collector:0.102.10` |
| alertmanager | `signoz/alertmanager:0.23.5` |

متغیرهای `.env`: `SIGNOZ_VERSION`, `SIGNOZ_OTELCOL_TAG`, `SIGNOZ_ALERTMANAGER_TAG`

## پورت‌ها

| Host |用途 |
|---|---|
| 23301 | UI |
| 24317 / 24318 | OTLP gRPC/HTTP |

## نصب

```powershell
cd signoz
Copy-Item .env.example .env
.\scripts\start.ps1
```

## OTLP

از Host:

```text
OTEL_EXPORTER_OTLP_ENDPOINT=http://127.0.0.1:24317
```

از Docker:

```text
OTEL_EXPORTER_OTLP_ENDPOINT=http://molab-signoz-otel-collector:4317
```

## Smoke

```powershell
Invoke-WebRequest http://127.0.0.1:23301/api/v1/health -UseBasicParsing
docker compose ps
```

## توقف

```powershell
.\scripts\stop.ps1
```

## مشکلات

- **OOM ClickHouse:** `docker inspect molab-signoz-clickhouse --format "{{.State.OOMKilled}}"` — RAM را آزاد یا استک را متوقف نگه دارید.
- **schema-migrator:** فقط یک‌بار موفق باید شود؛ در صورت شکست لاگ migrator.

## وضعیت Lab

**Limited** — pull/startup سنگین — [`ACCESS.md`](../../ACCESS.md)

## DoD

- [ ] frontend health
- [ ] یک span تست در UI

[`INSTALLATION-MASTER-GUIDE.md`](../../INSTALLATION-MASTER-GUIDE.md)