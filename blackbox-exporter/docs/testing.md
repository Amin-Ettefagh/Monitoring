# تست Blackbox Exporter

## health-check.ps1

```powershell
cd blackbox-exporter
.\scripts\health-check.ps1
```

## چک‌های مورد انتظار

| تست | نتیجه |
|---|---|
| `/-/healthy` | پاسخ مثبت |
| probe nginx | `probe_success 1` در خروجی متریک |
| probe api | `probe_success 1` |

## یکپارچگی با Prometheus

پس از راه‌اندازی Prometheus:

```powershell
Invoke-RestMethod "http://127.0.0.1:29090/api/v1/query?query=probe_success{job=`"blackbox-http`"}"
```

هر سری زمانی باید value=1 داشته باشد.