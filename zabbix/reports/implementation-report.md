# گزارش پیاده‌سازی Zabbix — MOLAB

**تاریخ:** 2026-12-09  
**نسخه:** Zabbix 7.0.9 (alpine) + PostgreSQL 16.6  
**وضعیت:** ✅ Complete بر اساس معیار پذیرش

---

## آدرس‌ها
| مورد | مقدار |
|---|---|
| Web UI | http://127.0.0.1:28080 |
| Server | 127.0.0.1:28051 |
| کاربر | Admin |
| رمز | مقدار `.env` → `ZABBIX_ADMIN_PASSWORD` (= `Molab_Secure_9x!Qp72` در Lab) |

---

## Definition of Done

| معیار | وضعیت |
|---|---|
| Docker Compose آماده | ✅ |
| Containerها اجرا و healthy | ✅ |
| Health Check موفق | ✅ |
| UI در دسترس | ✅ |
| تنظیمات اولیه (رمز، Host، Template) | ✅ |
| منبع داده واقعی (Agent + Web scenario) | ✅ |
| داده واقعی در داشبورد | ✅ |
| Alert آزمایش شده | ✅ (`agent not available`) |
| تست‌های اصلی | ✅ (جزئیات testing.md) |
| اسکرین‌شات واقعی | ✅ |
| مستند فارسی | ✅ `docs/*` |
| Start/Stop مشخص | ✅ scripts |
| Backup/Restore مستند | ✅ `scripts/backup.*` |
| مشکلات/محدودیت‌ها ثبت شده | ✅ |

---

## مشکلات و راه‌حل‌ها
1. تداخل پورت با Zabbix موجود → استفاده از `28080/28051`
2. رمز سیاست Zabbix 7 → رمز بدون زیررشته Admin/Zabbix
3. Host پیش‌فرض Server به 127.0.0.1 → تغییر Interface به Agent container
4. Active checks قبل از ایجاد Host → bootstrap API
5. Disk C تنگ + ۱۳۶ container موجود → Resource limit و اجرای مرحله‌ای

---

## محدودیت‌های عملی
- PostgreSQL/Redis/RabbitMQ deep monitoring بدون Template اختصاصی: Partial
- Container metrics بومی: Partial (بدون docker.sock plugin در این Lab)
- Notification ایمیل واقعی: نیاز SMTP خارجی (Action فعال است)

---

## مسیر مستندات
- `../README.md`
- `../docs/architecture.md`
- `../docs/installation.md`
- `../docs/configuration.md`
- `../docs/testing.md`
- `../docs/troubleshooting.md`
- `../docs/screenshots.md`
- `capability-matrix.md`
- `test-results.json`

---

## پیشنهاد Production
- Proxy جدا برای DMZ
- HA برای Server/DB
- Backup زمان‌بندی‌شده + تست Restore
- Media Type واقعی + Escalation
- جداسازی شبکه و TLS روی Frontend
