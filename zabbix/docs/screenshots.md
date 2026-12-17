# راهنمای اسکرین‌شات‌های Zabbix

همه تصاویر از اجرای واقعی Lab گرفته شده‌اند و در پوشه `../screenshots/` قرار دارند.

| فایل | مرحله | چه چیزی را نشان می‌دهد | نتیجه مورد انتظار | نتیجه واقعی |
|---|---|---|---|---|
| `01-project-structure.png` | طراحی | درخت فایل‌های zabbix | ساختار استاندارد Lab | ثبت شد |
| `02-docker-compose.png` | پیاده‌سازی | محتوای Compose | سرویس‌های pin‌شده | ثبت شد |
| `03-containers-running.png` | راه‌اندازی | `docker compose ps` | همه Up/healthy | ثبت شد |
| `04-service-logs.png` | راه‌اندازی | لاگ web/server | بدون خطای بحرانی | ثبت شد |
| `05-health-check.png` | اعتبارسنجی | خروجی health script | WEB_OK + agent.ping | ثبت شد |
| `06-login-page.png` | UI | صفحه Login | فرم Admin | موفق |
| `07-main-dashboard.png` | UI | Global view | Host availability + CPU | ۳ Available، CPU نمایش داده شد |
| `08-data-source.png` | Map/منبع | Map MOLAB Overview | ۳ Host OK | موفق |
| `09-host-monitoring.png` | پیکربندی | لیست Hosts | Agentها + Template | ۳ Host با Items/Triggers |
| `10-custom-dashboard.png` | نمودار/Map | نمای Map یا Graph | داده واقعی | Map با وضعیت OK |
| `11-alert-configuration.png` | Alert | Problems / Trigger actions | Action Enabled / Problem | Action Enabled + Problem ثبت شد |
| `12-final-test.png` | تست نهایی | Problems/Latest data | تشخیص مشکل Agent | Problem مشاهده و Resolve شد |

### توضیح تکمیلی تصاویر کلیدی
- **06:** ورود با کاربر Admin (رمز در تصویر ماسک است).
- **07:** داشبورد عملی با داده واقعی، نه mock.
- **09:** Hostهای `molab-zabbix-agent` و `molab-demo-host` با Template Linux.
- **08/10:** Map سفارشی `MOLAB Overview`.
- **11:** Trigger Action فعال و/یا Problem آزمایشی.
