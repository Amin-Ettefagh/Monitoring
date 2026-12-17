# پیکربندی عملی Zabbix

## ۱. تغییر رمز Admin
رمز پیش‌فرض `zabbix` است. در Zabbix 7 سیاست رمز سخت‌گیرانه است:
- نباید شامل نام کاربری / نام / نام خانوادگی باشد (`Admin`, `Zabbix`, ...)
- نیاز به `current_passwd` هنگام تغییر رمز خود کاربر

در Lab با API تغییر داده شد به مقدار `.env` → `ZABBIX_ADMIN_PASSWORD`.

## ۲. Hostها
| Host | Interface DNS | Template |
|---|---|---|
| `molab-zabbix-agent` | `molab-zabbix-agent:10050` | Linux by Zabbix agent |
| `molab-demo-host` | `molab-zabbix-agent-demo:10050` | Linux by Zabbix agent |
| `Zabbix server` | به `molab-zabbix-agent` اصلاح شد | Linux + Zabbix server health |

گروه: `MOLAB Demo` + `Linux servers`

## ۳. Web Scenario
روی `molab-demo-host`:
- نام: `Demo API Health`
- URL: `http://molab-demo-nginx/health`
- Expected status: `200`

## ۴. Map
نام: `MOLAB Overview` — شامل سه Host بالا (وضعیت OK مشاهده شد).

## ۵. Alert / Action
Action پیش‌فرض `Report problems to Zabbix administrators` فعال شد (`status=0`).

برای Notification واقعی، Media Type (Email/Webhook) و Media روی کاربر لازم است. نمونه در `configs/alerts/`.

## ۶. داشبورد
`Global view` پیش‌فرض:
- Top hosts by CPU
- Host availability (۳ Available)
- Problems by severity
- Current problems
- System information

## ۷. اتصال به Demo App
Zabbix از طریق شبکه مشترک `molab_demo_net` به Nginx/API دسترسی دارد. مانیتورینگ عمیق PostgreSQL/Redis/RabbitMQ نیاز به Template اختصاصی یا UserParameter دارد و در Lab به‌صورت **Partial** مستند شده است.
