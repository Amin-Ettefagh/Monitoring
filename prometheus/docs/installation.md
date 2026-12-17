# نصب و راه‌اندازی Prometheus Stack

## ۱) معرفی

جمع‌آوری Metrics، Alertmanager، Node Exporter و cAdvisor. شبکه **`molab_prometheus_net`** را ایجاد می‌کند. Retention پیش‌فرض: `15d`.

## ۲) پیش‌نیازها

| منبع | مقدار |
|---|---|
| RAM | ~1–1.5 GB |
| پورت‌ها | `29090`, `29093`, `28082` |
| شبکه | `molab_demo_net` |
| وابستگی | Demo؛ برای scrape کامل Blackbox |

## ۳) Imageهای پین‌شده

| سرویس | Image |
|---|---|
| prometheus | `prom/prometheus:v2.55.1` |
| alertmanager | `prom/alertmanager:v0.27.0` |
| node-exporter | `prom/node-exporter:v1.8.2` |
| cadvisor | `gcr.io/cadvisor/cadvisor:v0.49.1` |

## ۴) `.env`

```powershell
cd prometheus
Copy-Item .env.example .env
```

| متغیر | پیش‌فرض |
|---|---|
| `PROMETHEUS_PORT` | `29090` |
| `ALERTMANAGER_PORT` | `29093` |
| `CADVISOR_PORT` | `28082` |
| `BLACKBOX_PORT` | `29115` |

## ۵) Start / Stop / Health

```powershell
cd ..\shared-demo-app
.\scripts\start.ps1

cd ..\prometheus
.\scripts\start.ps1
.\scripts\health-check.ps1
.\scripts\stop.ps1
```

`start.ps1` در صورت نبود `molab-blackbox` ممکن است Blackbox را هم بالا بیاورد.

## ۶) URL و Credential

| سرویس | URL | Auth |
|---|---|---|
| Prometheus | http://127.0.0.1:29090 | بدون |
| Alertmanager | http://127.0.0.1:29093 | بدون |
| cAdvisor | http://127.0.0.1:28082 | بدون |

## ۷) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:29090/-/healthy -UseBasicParsing
Invoke-RestMethod http://127.0.0.1:29090/api/v1/targets
```

## ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| blackbox down | استک blackbox-exporter |
| Demo scrape fail | Demo و شبکه مشترک |

## ۹) Backup

```powershell
.\scripts\backup.ps1
```

## ۱۰) DoD

- [ ] `/-/healthy` OK
- [ ] Targets کلیدی قابل قبول
- [ ] `molab_prometheus_net` موجود

[`INSTALLATION-MASTER-GUIDE.md`](../../INSTALLATION-MASTER-GUIDE.md)
