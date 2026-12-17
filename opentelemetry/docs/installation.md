# نصب — OpenTelemetry Collector (Contrib)

## نقش در Lab

Collector OTLP روی Host را به Jaeger (و sinks دیگر در `configs/application/otel-collector.yaml`) هدایت می‌کند.

## پیش‌نیاز

- `shared-demo-app` → `molab_demo_net`
- **Jaeger** در حال اجرا (`molab-jaeger`) → شبکه `molab_jaeger_net`
- RAM ~384 MB

## Image

`otel/opentelemetry-collector-contrib:0.114.0`

## پورت‌های Host (از `docker-compose.yml`)

| Host | Container | پروتکل |
|---|---|---|
| 24417 | 4317 | OTLP gRPC |
| 24418 | 4318 | OTLP HTTP |
| 28889 | 8889 | Prometheus exporter |

## نصب

```powershell
cd opentelemetry
Copy-Item .env.example .env
.\scripts\start.ps1
.\scripts\health-check.ps1
```

## `.env`

`COMPOSE_PROJECT_NAME`, `DEMO_NETWORK` — پورت‌های Host در compose ثابت هستند (24417/24418).

## اتصال اپلیکیشن

```text
OTEL_EXPORTER_OTLP_ENDPOINT=http://127.0.0.1:24417
```

از داخل Docker به Jaeger مستقیم: `http://molab-jaeger:4317` نیز ممکن است.

## Smoke

```powershell
docker compose ps
docker logs molab-otel-collector --tail 30
```

## توقف

```powershell
.\scripts\stop.ps1
```

## وضعیت Lab

ممکن است تا زمان پایدار شدن Jaeger/config در حالت Restart باشد — [`ACCESS.md`](../../ACCESS.md).

## DoD

- [ ] container Running (نه Restart loop بی‌پایان)
- [ ] trace تست در Jaeger UI

[`INSTALLATION-MASTER-GUIDE.md`](../../INSTALLATION-MASTER-GUIDE.md)