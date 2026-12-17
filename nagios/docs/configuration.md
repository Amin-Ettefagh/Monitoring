# پیکربندی Nagios

## فایل‌های سفارشی

| مسیر محلی | داخل کانتینر |
|---|---|
| `configs/conf.d/*.cfg` | `/opt/nagios/etc/conf.d/` |

ایمیج `jasonrivers/nagios` از `cfg_dir=/opt/nagios/etc/conf.d` در `nagios.cfg` استفاده می‌کند؛ فایل‌های جدید بدون ویرایش `nagios.cfg` بارگذاری می‌شوند.

## مانیتور Demo Nginx

فایل `molab-demo.cfg` شامل:

- **Host:** `molab-demo-nginx` با آدرس DNS داخلی Docker
- **Service:** `HTTP /health` با `check_http!-u /health -f follow`
- **Host check:** همان HTTP (ICMP روی شبکه Docker معمولاً در دسترس نیست)

## اعمال تغییرات

```powershell
docker exec molab-nagios /opt/nagios/bin/nagios -v /opt/nagios/etc/nagios.cfg
docker compose restart nagios
```

## گسترش

برای `molab-demo-api` می‌توانید سرویس مشابه با `-p 8000 -u /health` اضافه کنید. برای PostgreSQL/Redis از pluginهای `check_tcp` یا NRPE در فاز بعدی استفاده کنید.