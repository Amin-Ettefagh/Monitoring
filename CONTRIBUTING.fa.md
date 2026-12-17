# مشارکت در MOLAB

از کمک شما برای بهبود این آزمایشگاه Monitoring و Observability سپاسگزاریم.

## محدوده

- تغییرات کوچک و متمرکز ترجیح داده می‌شود (یک استک یا یک موضوع مستند در هر PR).
- بدون تأیید start/health/smoke، Tagهای Image پین‌شده را تغییر ندهید.
- Secret واقعی، فایل `.env` محلی یا credential production را commit نکنید.
- پورت‌های Host را در بازه Lab مستند نگه دارید و مگر دلیل روشن، روی `127.0.0.1` bind کنید.

## جریان کار

1. از شاخه پیش‌فرض، branch بسازید یا fork کنید.
2. محلی `.env.example` را به `.env` کپی کنید؛ هرگز `.env` را commit نکنید.
3. وقتی رفتار یا پورت عوض می‌شود، هر دو زبان را به‌روز کنید:
   - `<tool>/docs/installation.md` و `<tool>/docs/installation.en.md`
   - در صورت نیاز `docs/fa/*` و `docs/en/*`
   - در صورت تغییر URL یا پیش‌فرض Lab: `ACCESS.example.md`
4. قبل از PR، `scripts/start.ps1` / `health-check.ps1` (یا smoke مستند) را اجرا کنید.
5. PR را با شرح تغییر، روش تست و محدودیت‌های Lab باز کنید.

## زبان مستندات

| مخاطب | فایل‌های اصلی |
|---|---|
| انگلیسی (پیش‌فرض GitHub) | `README.md`، `docs/en/*`، `*/docs/installation.en.md` |
| فارسی | `README.fa.md`، `docs/fa/*`، `*/docs/installation.md` |

## امنیت

پیش‌فرض‌های `ACCESS.example.md` فقط برای Lab هستند. خارج از استفاده محلی حتماً رمزها را عوض کنید. پوشه `sentry/` مربوط به **GlitchTip** (سازگار با Sentry SDK) است، نه Sentry self-hosted رسمی.

## پرسش

Issue را در مخزن [Amin-Ettefagh/Monitoring](https://github.com/Amin-Ettefagh/Monitoring) ثبت کنید.
