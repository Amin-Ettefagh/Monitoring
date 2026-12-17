# نصب Blackbox Exporter

## ۱) معرفی

Exporter پروب HTTP/TCP/ICMP برای Prometheus؛ هدف‌های Demo (API/Nginx) را از بیرون اندازه‌گیری می‌کند.

## ۲) پیش‌نیازها

| منبع | مقدار |
|---|---|
| RAM | limit 128M |
| پورت Host | `29115` |
| شبکه | `molab_demo_net` + `molab_prometheus_net` (external) |
| وابستگی | Demo running؛ ترجیحاً Prometheus برای scrape |

## ۳) Image پین‌شده

`prom/blackbox-exporter:v0.25.0`

## ۴) `.env`

```powershell
cd blackbox-exporter
Copy-Item .env.example .env
```

| متغیر | پیش‌فرض |
|---|---|
| `BLACKBOX_PORT` | `29115` |
| `DEMO_NETWORK` | `molab_demo_net` |
| `COMPOSE_PROJECT_NAME` | `molab-blackbox` |

## ۵) Start / Stop / Health

```powershell
.\scripts\start.ps1
.\scripts\health-check.ps1
.\scripts\stop.ps1
.\scripts\backup.ps1
```

## ۶) URL و Credential

| محل | مقدار |
|---|---|
| Host | http://127.0.0.1:29115/metrics |
| داخل شبکه | `molab-blackbox:9115` |
| Auth | بدون (Lab) |

## ۷) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:29115/metrics -UseBasicParsing
```

## ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| شبکه external نیست | Demo و/یا Prometheus را اول بالا بیاورید |
| توقف → target قرمز در Prom | طبیعی است؛ دوباره start کنید |

## ۹) Backup

```powershell
.\scripts\backup.ps1
```

## ۱۰) DoD

- [ ] `/metrics` پاسخ 200
- [ ] job blackbox در Prometheus UP

[`INSTALLATION-MASTER-GUIDE.md`](../../INSTALLATION-MASTER-GUIDE.md)
