# عیب‌یابی Uptime Kuma

## bootstrap شکست خورد — Python نیست
- Python 3 را نصب کنید، یا
- `pip install uptime-kuma-api` و `python scripts/bootstrap_kuma.py` را با env از `.env` اجرا کنید، یا
- setup و مانیتورها را دستی در UI انجام دهید.

## مانیتور HTTP down
- Demo بالا باشد: `docker ps` شامل `molab-demo-nginx`
- URL داخل Kuma باید hostname داخلی باشد نه `127.0.0.1`

## RabbitMQ Port down
- `molab-demo-rabbitmq` healthy باشد
- پورت `5672` روی شبکه داخلی (نه پورت map شده host `25671`)

## Reset کامل
```powershell
.\scripts\stop.ps1
docker volume rm molab_uptime_kuma_data
.\scripts\start.ps1
.\scripts\bootstrap-kuma.ps1
```