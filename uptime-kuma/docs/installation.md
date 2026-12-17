# نصب Uptime Kuma (MOLAB)

## ۱) معرفی

مانیتورینگ uptime و status page سبک؛ مناسب چک HTTP به Demo Nginx/API.

## ۲) پیش‌نیازها

| منبع | مقدار |
|---|---|
| RAM | limit 384M |
| پورت | `127.0.0.1:23001` |
| شبکه | `molab_demo_net` |

## ۳) Image پین‌شده

`louislam/uptime-kuma:1.23.16`

## ۴) `.env`

```powershell
cd uptime-kuma
Copy-Item .env.example .env
```

| متغیر | پیش‌فرض |
|---|---|
| `UPTIME_KUMA_PORT` | `23001` |
| `KUMA_ADMIN_USER` | `admin` |
| `KUMA_ADMIN_PASSWORD` | `Molab_Kuma_9x!Qp72` |

حساب ادمین در **اولین ورود UI** یا با `bootstrap-kuma.ps1` ساخته می‌شود. Credential: [`ACCESS.md`](../../ACCESS.md)

## ۵) Start / Stop / Health

```powershell
cd ..\shared-demo-app
.\scripts\start.ps1

cd ..\uptime-kuma
.\scripts\start.ps1
.\scripts\bootstrap-kuma.ps1
.\scripts\health-check.ps1
.\scripts\stop.ps1
```

## ۶) URL و Credential

| آدرس | کاربر | رمز |
|---|---|---|
| http://127.0.0.1:23001 | `admin` (پیشنهاد) | `Molab_Kuma_9x!Qp72` |

Volume: `molab_uptime_kuma_data`

## ۷) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:23001 -UseBasicParsing
```

## ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| setup تکراری | volume را پاک نکنید؛ یا bootstrap دوباره |
| مانیتور قرمز | Demo روی `28081`/`28000` باید بالا باشد |

## ۹) Backup

```powershell
.\scripts\backup.ps1
```

## ۱۰) DoD

- [ ] healthcheck container OK
- [ ] مانیتور HTTP به Demo `28081` سبز

[`INSTALLATION-MASTER-GUIDE.md`](../../INSTALLATION-MASTER-GUIDE.md)
