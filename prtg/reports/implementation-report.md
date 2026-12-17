# گزارش پیاده‌سازی PRTG — آزمایشگاه MOLAB

| فیلد | مقدار |
|---|---|
| **status** | `LIMITED` / `UNSUPPORTED_DOCKER` |
| **تاریخ** | 2026-04-09 |
| **پلتفرم هدف Lab** | Windows (نصب بومی) یا Windows VM |
| **Docker Linux** | ❌ پشتیبانی رسمی برای Production ندارد |

## خلاصه

Paessler **PRTG Network Monitor** محصول ویندوز-محور است. نسخه رسمی برای نصب روی **Windows Server** یا **Windows 10/11** ارائه می‌شود. اجرای پایدار PRTG داخل **کانتینر Linux** یا Wine برای محیط Production توصیه **نمی‌شود** و در این Lab عمداً **docker-compose ارائه نشده** تا تصور پشتیبانی رسمی ایجاد نشود.

## آنچه تحویل داده شد

- مستندات فارسی: معماری، نصب Trial روی Windows، سنسورها، Discovery، Maps، Alerts
- `.env.example` به‌عنوان placeholder برای سناریوی VM
- مسیر مقایسه با Zabbix/Prometheus در docs

## وضعیت اجرا

| مؤلفه | UP/DOWN | توضیح |
|---|---|---|
| PRTG Docker | N/A | عمداً پیاده‌سازی نشد |
| PRTG Windows Installer | دستی | نیاز به دانلود از Paessler + نصب محلی |
| اتصال به `molab-demo` | Partial | از طریق HTTP Sensor روی `127.0.0.1:28081` پس از نصب Windows |

## توصیه Lab

1. یک **Windows VM** (Hyper-V / VMware) با حداقل 4 GB RAM اختصاصی برای PRTG
2. نصب Trial **PRTG 100** (100 سنسور رایگان)
3. Auto-Discovery محدود به subnet آزمایشگاه — از اسکن کل شبکه خودداری کنید

## ریسک‌های رد شده

- **Wine / Windows container experimental**: ناپایدار، بدون پشتیبانی سنسور Probe
- **فیک docker-compose**: گمراه‌کننده برای DevOps