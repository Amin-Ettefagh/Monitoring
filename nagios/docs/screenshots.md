# راهنمای اسکرین‌شات — Nagios

مسیر پیشنهادی ذخیره: `nagios/docs/images/`

| # | صفحه | فایل پیشنهادی | توضیح |
|---|---|---|---|
| 1 | Tacit Overview | `01-tactical-overview.png` | وضعیت کلی Host/Service |
| 2 | Host Detail | `02-host-molab-demo-nginx.png` | Host UP و آخرین check |
| 3 | Service Status | `03-service-http-health.png` | سرویس `HTTP /health` سبز |
| 4 | Service Problems | `04-problems-optional.png` | (اختیاری) پس از stop nginx |

## نحوه گرفتن

1. http://127.0.0.1:28086/nagios/
2. ورود با credentialهای `ACCESS.md`
3. از Tactical Overview یا Services شروع کنید.

برای سناریوی قرمز، `molab-demo-nginx` را موقتاً stop کنید و پس از recovery دوباره capture بگیرید.