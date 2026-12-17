# عیب‌یابی — Jaeger

## tracegen لاگ خطای OTLP

- Jaeger healthy باشد: `docker logs molab-jaeger`
- endpoint درست: داخل شبکه `http://molab-jaeger:4317` نه `127.0.0.1`

## UI خالی

چند دقیقه صبر کنید؛ interval پیش‌فرض ۸ ثانیه است.

## تداخل پورت 16686

در `.env` مقدار `JAEGER_UI_PORT` را عوض کنید.