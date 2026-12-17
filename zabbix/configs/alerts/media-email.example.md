# نمونه تنظیم Media Type ایمیل در Zabbix

1. Administration → Media types → Email
2. SMTP server آزمایشگاه را وارد کنید (مثلاً Mailpit محلی)
3. Users → Admin → Media → Add
4. Actions → Trigger actions → Report problems to Zabbix administrators را فعال کنید

برای آزمایش بدون SMTP واقعی، از Webhook یا اسکریپت لاگ‌کننده در `alertscripts` استفاده کنید.
