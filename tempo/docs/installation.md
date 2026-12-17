# نصب Grafana Tempo — Lab

> نسخه انگلیسی: [`installation.en.md`](./installation.en.md) · مرجع مادر: [`docs/fa/INSTALLATION-MASTER-GUIDE.md`](../../docs/fa/INSTALLATION-MASTER-GUIDE.md) · دسترسی: [`ACCESS.example.md`](../../ACCESS.example.md)

## ۱) معرفی

Backend سبک Trace با گیرنده OTLP. برای مشاهده Trace از Grafana Explore استفاده کنید.

## ۲) پیش‌نیازها

| منبع | مقدار |
|---|---|
| RAM | حدود ۵۱۲M |
| پورت‌ها | HTTP `23200`؛ OTLP gRPC `24347`؛ OTLP HTTP `24348` |
| شبکه | `molab_demo_net`، `molab_grafana_net` |

## ۳) Image پین‌شده

`grafana/tempo:2.7.1`

## ۴) `.env`

```powershell
cd tempo
Copy-Item .env.example .env
```

| متغیر | پیش‌فرض |
|---|---|
| `TEMPO_HTTP_PORT` | `23200` |
| `TEMPO_OTLP_GRPC_PORT` | `24347` |
| `TEMPO_OTLP_HTTP_PORT` | `24348` |
| `DEMO_NETWORK` | `molab_demo_net` |
| `GRAFANA_NETWORK` | `molab_grafana_net` |

## ۵) Start / Stop

```powershell
docker compose up -d
docker compose down
```

## ۶) URL

| مسیر | مقدار |
|---|---|
| Ready | http://127.0.0.1:23200/ready |
| OTLP | `127.0.0.1:24347` / `24348` |

در Grafana یک Data Source از نوع Tempo به `http://molab-tempo:3200` اضافه کنید.

## ۷) Smoke

```powershell
Invoke-WebRequest http://127.0.0.1:23200/ready -UseBasicParsing
```

## ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| Grafana به Tempo وصل نمی‌شود | Data Source داخلی و شبکه مشترک Grafana |
| Trace خالی | OTLP را از SDK/Collector به 24347/24348 بفرستید |

## ۹) Backup

Config در `configs/`؛ Volume داده طبق Compose.

## ۱۰) DoD

- [ ] `/ready` OK
- [ ] OTLP پذیرفته می‌شود
- [ ] Trace در Grafana Explore دیده می‌شود
