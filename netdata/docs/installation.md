# نصب Netdata — Lab

> نسخه انگلیسی: [`installation.en.md`](./installation.en.md) · مرجع مادر: [`docs/fa/INSTALLATION-MASTER-GUIDE.md`](../../docs/fa/INSTALLATION-MASTER-GUIDE.md) · دسترسی: [`ACCESS.example.md`](../../ACCESS.example.md)

## ۱) معرفی

مانیتورینگ بلادرنگ Host/Container برای ماشین Lab و namespace Docker Desktop (وابسته به mount و دسترسی collector).

## ۲) پیش‌نیازها

| منبع | مقدار |
|---|---|
| RAM | حدود ۰٫۵–۱ GB |
| پورت Host | `28199` |
| شبکه | `molab_demo_net` |

## ۳) Image پین‌شده

`netdata/netdata:v2.2.6`

## ۴) `.env`

```powershell
cd netdata
Copy-Item .env.example .env
```

| متغیر | پیش‌فرض |
|---|---|
| `NETDATA_PORT` | `28199` |
| `DEMO_NETWORK` | `molab_demo_net` |

## ۵) Start / Stop / Health

```powershell
docker compose up -d
docker compose ps
docker compose down
```

## ۶) URL

http://127.0.0.1:28199 — بدون auth در Lab

## ۷) Smoke

```powershell
Invoke-WebRequest http://127.0.0.1:28199/api/v1/info -UseBasicParsing
```

## ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| متریک Host محدود در Docker Desktop | طبیعی است (محدودیت WSL2/Desktop) |
| پورت اشغال | `NETDATA_PORT` را عوض کنید یا 28199 را آزاد کنید |

## ۹) Backup

عمدتاً config در Compose؛ چارت‌ها زنده هستند.

## ۱۰) DoD

- [ ] `/api/v1/info` OK
- [ ] Dashboard باز می‌شود
- [ ] نمودار CPU/حافظه زیر بار Demo حرکت می‌کند
