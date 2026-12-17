# نصب Dozzle — Lab

> نسخه انگلیسی: [`installation.en.md`](./installation.en.md) · مرجع مادر: [`docs/fa/INSTALLATION-MASTER-GUIDE.md`](../../docs/fa/INSTALLATION-MASTER-GUIDE.md) · دسترسی: [`ACCESS.example.md`](../../ACCESS.example.md)

## ۱) معرفی

UI سبک برای مشاهده زنده لاگ کانتینرهای Docker با فیلتر `molab-*` — مناسب دیباگ Lab.

## ۲) پیش‌نیازها

| منبع | مقدار |
|---|---|
| RAM | حدود ۶۴–۱۲۸M |
| پورت Host | `28089` |
| شبکه | `molab_demo_net` |
| دیگر | دسترسی به Docker socket |

## ۳) Image پین‌شده

`amir20/dozzle:v8.12.4`

## ۴) `.env`

```powershell
cd dozzle
Copy-Item .env.example .env
```

| متغیر | پیش‌فرض |
|---|---|
| `DOZZLE_PORT` | `28089` |
| `DEMO_NETWORK` | `molab_demo_net` |

## ۵) Start / Stop

```powershell
docker compose up -d
docker compose down
```

## ۶) URL

http://127.0.0.1:28089 — بدون auth در Lab

## ۷) Smoke

```powershell
Invoke-WebRequest http://127.0.0.1:28089 -UseBasicParsing
```

## ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| لیست کانتینر خالی | استک‌های `molab-*` را start کنید؛ فیلتر و mount سوکت را چک کنید |
| Permission denied روی socket | تنظیمات Docker Desktop / اشتراک فایل |

## ۹) Backup

بدون داده پایدار — لازم نیست.

## ۱۰) DoD

- [ ] UI باز می‌شود
- [ ] حداقل یک stream لاگ `molab-*` دیده می‌شود
