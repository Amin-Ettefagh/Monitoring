# نصب و راه‌اندازی Grafana (MOLAB)

## ۱) معرفی

لایه Visualization و Explore؛ datasource Prometheus از provisioning. اتصال به Loki/Jaeger در صورت بالا بودن استک‌ها.

## ۲) پیش‌نیازها

| منبع | مقدار |
|---|---|
| RAM | limit 512M |
| پورت | `127.0.0.1:23000` |
| شبکه | `molab_demo_net`؛ `molab_prometheus_net` (در صورت نبود، `start.ps1` می‌سازد) |
| وابستگی منطقی | Prometheus برای داده داشبورد |

## ۳) Image پین‌شده

`grafana/grafana:11.4.0`

## ۴) `.env`

```powershell
cd grafana
Copy-Item .env.example .env
# با ACCESS هم‌تراز کنید:
# GRAFANA_ADMIN_PASSWORD=Molab_Graf_9x!Qp72
```

| متغیر | نقش |
|---|---|
| `GRAFANA_ADMIN_USER` | پیش‌فرض `admin` |
| `GRAFANA_ADMIN_PASSWORD` | اجباری در Compose؛ Lab: `Molab_Graf_9x!Qp72` |
| `GRAFANA_PORT` | `23000` |
| `GRAFANA_ROOT_URL` | `http://127.0.0.1:23000` |
| `PROMETHEUS_URL` | `http://molab-prometheus:9090` |
| `PROMETHEUS_NETWORK` | `molab_prometheus_net` |
| `DEMO_NETWORK` | `molab_demo_net` |

> `.env.example` مقدار `ChangeMe_Graf_2026!` دارد؛ credential عملی Lab در [`ACCESS.md`](../../ACCESS.md) و `.env` محلی است.

## ۵) Start / Stop / Health

```powershell
cd ..\shared-demo-app
.\scripts\start.ps1

cd ..\grafana
.\scripts\start.ps1
.\scripts\health-check.ps1
.\scripts\verify-login.ps1
.\scripts\stop.ps1
```

## ۶) URL و Credential

| آدرس | کاربر | رمز |
|---|---|---|
| http://127.0.0.1:23000 | `admin` | `Molab_Graf_9x!Qp72` |

## ۷) Smoke test

```powershell
Invoke-RestMethod http://127.0.0.1:23000/api/health
.\scripts\verify-login.ps1
```

## ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| No data | Prometheus را start کنید؛ نام `molab-prometheus` روی شبکه |
| رمز اشتباه | `.env` را با ACCESS هم‌تراز و container را recreate کنید |
| شبکه Prometheus نیست | `start.ps1` یا استک prometheus |

## ۹) Backup

```powershell
.\scripts\backup.ps1
```

## ۱۰) DoD

- [ ] `/api/health` → database ok
- [ ] Login موفق
- [ ] Datasource Prometheus سبز (پس از Prom)

ساختار: `configs/provisioning/` و `configs/dashboards/`

[`INSTALLATION-MASTER-GUIDE.md`](../../INSTALLATION-MASTER-GUIDE.md) · [`ACCESS.md`](../../ACCESS.md)
