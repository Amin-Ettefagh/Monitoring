# پیکربندی Uptime Kuma

## متغیرهای `.env`
| متغیر | پیش‌فرض | توضیح |
|---|---|---|
| `UPTIME_KUMA_PORT` | `23001` | پورت UI |
| `UPTIME_KUMA_ADMIN_USER` | `molab_kuma` | کاربر admin |
| `UPTIME_KUMA_ADMIN_PASSWORD` | (در example) | رمز قوی |
| `KUMA_MONITOR_NGINX_URL` | `http://molab-demo-nginx/health` | از شبکه دمو |
| `KUMA_MONITOR_RABBITMQ_HOST` | `molab-demo-rabbitmq` | hostname |
| `KUMA_MONITOR_PING_HOST` | `molab-demo-nginx` | ping |
| `KUMA_MONITOR_ENABLE_PING` | `1` | `0` برای غیرفعال کردن ping |

## bootstrap مجدد
اسکریپت مانیتور تکراری اضافه نمی‌کند (بر اساس name).

## Setup دستی (جایگزین bootstrap)
1. باز کردن http://127.0.0.1:23001
2. فرم اولین کاربر — همان مقادیر `.env`
3. افزودن مانیتورها طبق جدول architecture