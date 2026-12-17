# برنامه اجرای مرحله‌ای

## اصل اجرا

1. هر ابزار در پوشه مستقل است.
2. تا معیار پذیرش (DoD) یک ابزار کامل نشود، ابزار بعدی شروع نمی‌شود.
3. محیط آزمایش مشترک (`shared-demo-app`) همیشه قبل از تست ابزارها بالا است.
4. اسکرین‌شات‌ها فقط از اجرای واقعی گرفته می‌شوند.

---

## فازها

### فاز صفر — بررسی محیط ✅
- بررسی OS / Docker / Compose / CPU / RAM / Disk / پورت‌ها
- خروجی: `PHASE0-ENVIRONMENT-REPORT.md`

### فاز اول — ساختار پروژه ✅
- ساخت درخت پوشه‌ها
- فایل‌های مادر: README، برنامه اجرا، اسکلت مستندات
- طراحی نقشه پورت و نام Network/Volume

### فاز دوم — پیاده‌سازی ابزارها (ترتیب الزامی)

| # | ابزار | پوشه | وابستگی | تخمین منابع |
|---|---|---|---|---|
| 0 | Shared Demo App | `shared-demo-app/` | — | ~1.5 GB RAM |
| 1 | Zabbix | `zabbix/` | Demo | ~1.5–2 GB |
| 2 | Prometheus stack | `prometheus/` | Demo | ~1 GB |
| 3 | Grafana | `grafana/` | Prometheus | ~512 MB |
| 4 | Uptime Kuma | `uptime-kuma/` | Demo | ~256 MB |
| 5 | Blackbox Exporter | `blackbox-exporter/` | Prometheus | ~128 MB |
| 6 | Nagios Core | `nagios/` | Demo | ~512 MB |
| 7 | PRTG | `prtg/` | Windows/VM | متغیر / لایسنس |
| 8 | ELK Stack | `elastic-stack/` | Demo | ~4–6 GB |
| 9 | Loki | `loki/` | Grafana | ~1 GB |
| 10 | Jaeger | `jaeger/` | Demo + OTel | ~1 GB |
| 11 | Zipkin | `zipkin/` | Demo | ~512 MB |
| 12 | SigNoz | `signoz/` | Demo | ~4–6 GB |
| 13 | VictoriaMetrics | `victoriametrics/` | Demo | ~1 GB |
| 14 | Thanos | `thanos/` | Prometheus | ~1–2 GB |
| 15 | InfluxDB | `influxdb/` | Demo | ~1 GB |
| 16 | OpenTelemetry Collector | `opentelemetry/` | Demo | ~512 MB |
| 17 | Uptrace | `uptrace/` | Demo + OTel | ~2 GB |

### فاز سوم — مستندسازی
پس از هر ابزار: docs فارسی + screenshots + reports

### فاز چهارم — مقایسه نهایی
به‌روزرسانی `MASTER-MONITORING-GUIDE.md` و `COMPARISON.md`

### فاز پنجم — گزارش نهایی
تکمیل `FINAL-REPORT.md`

---

## معیار پذیرش هر ابزار (DoD)

- [ ] Docker Compose آماده
- [ ] Containerها سالم (health)
- [ ] UI در دسترس
- [ ] تنظیمات اولیه انجام شده
- [ ] منبع داده واقعی متصل
- [ ] داده واقعی در داشبورد
- [ ] حداقل یک Alert تست شده
- [ ] تست‌های سناریویی اجرا شده
- [ ] اسکرین‌شات واقعی
- [ ] مستند فارسی کامل
- [ ] Start/Stop/Backup/Restore مستند
- [ ] مشکلات و محدودیت‌ها ثبت شده

---

## برنامه جلسه جاری

1. ✅ فاز صفر و اول
2. 🔄 ساخت و اجرای `shared-demo-app`
3. 🔄 پیاده‌سازی کامل Zabbix تا DoD
4. گزارش کوتاه وضعیت Zabbix
5. توقف تا تأیید کاربر برای ابزار بعدی (طبق دستور مأموریت)
