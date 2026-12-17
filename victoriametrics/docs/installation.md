# نصب — VictoriaMetrics + vmagent

## ۱) معرفی

TSDB سازگار با Prometheus + `vmagent` برای scrape و remote write. Retention در command Compose: **15d**.

## ۲) پیش‌نیازها

| منبع | مقدار |
|---|---|
| RAM | VM 768M + vmagent 256M |
| پورت | `8428` |
| شبکه | `molab_demo_net`، `molab_prometheus_net` |

## ۳) Imageهای پین‌شده

| سرویس | Image |
|---|---|
| victoriametrics | `victoriametrics/victoria-metrics:v1.108.1` |
| vmagent | `victoriametrics/vmagent:v1.108.1` |

## ۴) `.env`

```powershell
cd victoriametrics
Copy-Item .env.example .env
```

| متغیر | پیش‌فرض |
|---|---|
| `VM_HTTP_PORT` | `8428` |
| `DEMO_NETWORK` | `molab_demo_net` |
| `COMPOSE_PROJECT_NAME` | `molab-vm` |

## ۵) Start / Stop / Health

```powershell
.\scripts\start.ps1
.\scripts\health-check.ps1
.\scripts\stop.ps1
.\scripts\backup.ps1
```

Config scrape: `configs/application/scrape.yml` → remote write به VictoriaMetrics.

## ۶) URL و Credential

| آدرس | Auth |
|---|---|
| http://127.0.0.1:8428/vmui | بدون |
| http://127.0.0.1:8428/health | بدون |

## ۷) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:8428/health -UseBasicParsing
```

## ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| داده خالی در vmui | چند دقیقه scrape؛ بررسی scrape.yml |
| شبکه Prom نیست | ابتدا prometheus را start کنید |

## ۹) Backup

```powershell
.\scripts\backup.ps1
```

## ۱۰) DoD

- [ ] `/health` OK
- [ ] داده در vmui پس از scrape

[`INSTALLATION-MASTER-GUIDE.md`](../../INSTALLATION-MASTER-GUIDE.md)
