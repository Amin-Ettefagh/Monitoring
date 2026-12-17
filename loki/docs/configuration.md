# پیکربندی — Loki

## فایل‌ها

- `configs/loki-config.yml` — تک‌گره TSDB + filesystem، retention ۷ روز
- `configs/promtail-config.yml` — `docker_sd_configs` با mount فقط‌خواندنی روی `docker.sock`

## فیلتر Demo

Job `molab-demo-filter` فقط کانتینرهایی که نامشان با `molab-demo-` شروع می‌شود را برچسب `lab=molab-demo` می‌زند.

## Promtail و امنیت

سوکت Docker **فقط read-only** mount شده است. Promtail نمی‌تواند کانتینر ایجاد/حذف کند.

## کاوش نمونه

```powershell
.\scripts\send-query.ps1 -Query '{compose_project="molab-demo"}'
```