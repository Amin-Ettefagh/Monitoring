# نصب Sentry-compatible (GlitchTip) — Lab

> نسخه انگلیسی: [`installation.en.md`](./installation.en.md) · مرجع مادر: [`docs/fa/INSTALLATION-MASTER-GUIDE.md`](../../docs/fa/INSTALLATION-MASTER-GUIDE.md) · دسترسی: [`ACCESS.example.md`](../../ACCESS.example.md)

## ۱) معرفی

پوشه `sentry/` در این Lab **GlitchTip** را اجرا می‌کند (`glitchtip/glitchtip:v4.2.2`)، نه Sentry self-hosted رسمی.  
Sentry رسمی به Kafka + ClickHouse + Snuba + Relay و ده‌ها سرویس نیاز دارد. GlitchTip با **Sentry SDK / DSN** سازگار است و برای آزمایشگاه سبک‌تر است (Postgres + Redis + web + worker).

## ۲) پیش‌نیازها

| منبع | مقدار |
|---|---|
| RAM | حدود ۱–۱٫۵ GB |
| پورت Host | `28088` |
| شبکه | `molab_demo_net` |

## ۳) Imageهای پین‌شده

| سرویس | Image |
|---|---|
| postgres | `postgres:16.6-alpine` |
| redis | `redis:7.4.2-alpine` |
| web / worker | `glitchtip/glitchtip:v4.2.2` |

## ۴) `.env`

```powershell
cd sentry
Copy-Item .env.example .env
```

| متغیر | پیش‌فرض |
|---|---|
| `SENTRY_UI_PORT` | `28088` |
| `POSTGRES_PASSWORD` | `Molab_Sentry_Pg_9x!Qp72` |
| `SECRET_KEY` | `change-me-molab-sentry-secret-key-32chars` |
| `DEMO_NETWORK` | `molab_demo_net` |

## ۵) Start / Stop / Health

```powershell
.\scripts\start.ps1
# یا: docker compose up -d
docker compose ps
docker compose down
```

## ۶) URL و Credential

| آدرس | Auth |
|---|---|
| http://127.0.0.1:28088 | ثبت‌نام اول UI (ثبت‌نام باز است) |

## ۷) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:28088/api/0/ -UseBasicParsing
```

## ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| API آماده نیست | صبر برای migration؛ لاگ web/worker |
| DSN رد می‌شود | بعد از signup، Organization/Project بسازید و DSN GlitchTip را در SDK بگذارید |

## ۹) Backup

Volumeهای Postgres/Redis همین پروژه Compose.

## ۱۰) DoD

- [ ] `/api/0/` پاسخ می‌دهد
- [ ] Signup + Project + DSN ساخته شده
- [ ] یک Exception کنترل‌شده Lab به‌صورت Issue دیده می‌شود

> فقط Lab — قبل از استفاده غیرآزمایشگاهی رمزها را عوض کنید.
