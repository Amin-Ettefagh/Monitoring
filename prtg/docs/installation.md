# نصب PRTG روی Windows (مسیر رسمی)

> **هشدار:** جایگزین `docker compose up` نیست. وضعیت: `UNSUPPORTED_DOCKER`.

## ۱) معرفی

PRTG Network Monitor برای مانیتورینگ Infra/Network. در MOLAB فقط مسیر نصب Windows/VM مستند شده است.

## ۲) پیش‌نیازها

| منبع | حداقل پیشنهادی |
|---|---|
| RAM اختصاصی VM | 4 GB (جدای از Docker Desktop) |
| CPU | 2 هسته |
| Disk | 20 GB |
| OS | Windows Server 2019+ یا Windows 10/11 64-bit |

## ۳) Image

ندارد. `.env.example` فقط placeholder برای آینده/VM است.

## ۴) `.env.example` (placeholder)

| متغیر | نقش |
|---|---|
| `PRTG_HOSTNAME` | `prtg.lab.local` |
| `PRTG_WEB_PORT` | `8080` |
| `PRTG_TRIAL_EDITION` | `prtg100` |

## ۵) نصب / Stop / Health

1. دانلود از [Paessler PRTG](https://www.paessler.com/download/prtg-download) — **PRTG 100** یا Trial  
2. اجرای installer با Run as Administrator — **Install a PRTG Core Server**  
3. سرویس `PRTG Core Server` در `services.msc` = Running  
4. مرورگر: `https://localhost` (یا پورت setup)

توقف: Stop سرویس یا Uninstall.

## ۶) URL و Credential

| مورد | مقدار |
|---|---|
| UI | `https://localhost` |
| کاربر پیش‌فرض | `prtgadmin` |
| رمز | در setup تعیین می‌شود |

هدف Lab: سنسور HTTP به `http://127.0.0.1:28081` — **بدون Auto-Discovery کل LAN**.

## ۷) Smoke test

- سرویس Running  
- سنسور HTTP Demo سبز

## ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| تداخل RAM با Docker | VM جدا |
| لایسنس | PRTG 100 = حداکثر 100 سنسور |
| Wine / Windows Container | پشتیبانی نمی‌شود — استفاده نکنید |

## ۹) Backup

Backup داخلی PRTG یا snapshot VM.

## ۱۰) DoD

- [ ] PRTG Core Running
- [ ] سنسور HTTP به `28081` سبز
- [ ] بدون Auto-Discovery کل LAN

[`INSTALLATION-MASTER-GUIDE.md`](../../INSTALLATION-MASTER-GUIDE.md) · [`ACCESS.md`](../../ACCESS.md)
