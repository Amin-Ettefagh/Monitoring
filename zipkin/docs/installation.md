# نصب — Zipkin

## ۱) معرفی

Backend سبک tracing با UI؛ span-gen داخلی با curl برای داده demo. Storage: `mem` (ریست با restart).

## ۲) پیش‌نیازها

| منبع | مقدار |
|---|---|
| RAM | limit 384M (+64M span-gen) |
| پورت | `9411` |
| شبکه | `molab_demo_net` |

## ۳) Imageهای پین‌شده

| سرویس | Image |
|---|---|
| zipkin | `openzipkin/zipkin:3.4.3` |
| zipkin-span-gen | `curlimages/curl:8.11.1` |

## ۴) `.env`

```powershell
cd zipkin
Copy-Item .env.example .env
```

| متغیر | پیش‌فرض |
|---|---|
| `ZIPKIN_HTTP_PORT` | `9411` |
| `DEMO_NETWORK` | `molab_demo_net` |
| `COMPOSE_PROJECT_NAME` | `molab-zipkin` |

## ۵) Start / Stop / Health

```powershell
.\scripts\start.ps1
.\scripts\health-check.ps1
.\scripts\send-demo-trace.ps1
.\scripts\stop.ps1
```

## ۶) URL و Credential

http://127.0.0.1:9411 — بدون auth (Lab)

## ۷) Smoke test

```powershell
Invoke-RestMethod http://127.0.0.1:9411/health
.\scripts\send-demo-trace.ps1
```

## ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| Trace خالی | `send-demo-trace.ps1` یا صبر برای span-gen |
| پورت 9411 اشغال | پروسه مزاحم را آزاد کنید |

## ۹) Backup

اسکریپت ندارد (storage حافظه). در صورت نیاز configs را کپی کنید.

## ۱۰) DoD

- [ ] `/health` → OK
- [ ] سرویس demo در UI trace دارد

[`INSTALLATION-MASTER-GUIDE.md`](../../INSTALLATION-MASTER-GUIDE.md)
