# نصب — Jaeger (all-in-one)

## معرفی

Trace UI و collector در یک container؛ `tracegen` برای داده نمونه. Storage: memory (ریست با restart).

## پیش‌نیاز

- `molab_demo_net` (پس از Demo)
- RAM ~512 MB
- پورت‌ها: `16686` (UI), `14317`/`14318` (OTLP), `14268` (HTTP)

## Imageها

| سرویس | Image |
|---|---|
| jaeger | `jaegertracing/all-in-one:1.62.0` |
| tracegen | `jaegertracing/jaeger-tracegen:1.62.0` |

## نصب

```powershell
cd jaeger
Copy-Item .env.example .env
.\scripts\start.ps1
.\scripts\health-check.ps1
```

## `.env`

| متغیر | پیش‌فرض | توضیح |
|---|---|---|
| `JAEGER_UI_PORT` | 16686 | مستندسازی؛ پورت در compose ثابت |
| `JAEGER_OTLP_*` | 14317/14318 | جابجایی از 4317 به خاطل OTel Lab |
| `TRACEGEN_OTLP_ENDPOINT` | Jaeger/OTel | برای pipeline کامل → `http://molab-otel-collector:4317` |

## UI

http://127.0.0.1:16686 — بدون auth

## مسیر OTel کامل

1. `jaeger` و `opentelemetry` را start کنید  
2. tracegen یا اپ را به collector روی `127.0.0.1:24417` بفرستید  

## Smoke

```powershell
Invoke-WebRequest http://127.0.0.1:16686/ -UseBasicParsing
```

## Backup

`.\scripts\backup.ps1` — عمدتاً configs (داده trace در RAM نیست).

## توقف

```powershell
.\scripts\stop.ps1
```

## DoD

- [ ] UI باز؛ Service در dropdown
- [ ] tracegen یا اپ trace نشان می‌دهد

[`INSTALLATION-MASTER-GUIDE.md`](../../INSTALLATION-MASTER-GUIDE.md)