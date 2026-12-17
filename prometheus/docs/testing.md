# تست Prometheus Stack

## تست خودکار

```powershell
cd prometheus
.\scripts\health-check.ps1
```

انتظار: `targets_up` برابر تعداد jobهای فعال (شامل postgres/redis exporters) و همه `health=up`.

## تست دستی

### ۱) آماده بودن Prometheus

```powershell
Invoke-RestMethod http://127.0.0.1:29090/-/ready
Invoke-RestMethod http://127.0.0.1:29090/-/healthy
```

### ۲) متریک Demo API

```powershell
Invoke-RestMethod "http://127.0.0.1:29090/api/v1/query?query=demo_http_requests_total"
```

### ۳) موفقیت پروب

```powershell
Invoke-RestMethod "http://127.0.0.1:29090/api/v1/query?query=probe_success{job=`"blackbox-http`"}"
```

مقدار باید `1` باشد.

### ۴) قوانین بارگذاری‌شده

```powershell
Invoke-RestMethod http://127.0.0.1:29090/api/v1/rules
```

سه rule در گروه `molab_lab_alerts` انتظار می‌رود.

### ۵) سناریوی InstanceDown (اختیاری)

Blackbox را موقتاً stop کنید (فقط در Lab):

```powershell
cd blackbox-exporter
.\scripts\stop.ps1
```

پس از ~۲ دقیقه در Prometheus → Alerts باید هشدارهای مرتبط با `up` یا probe دیده شود. سپس Blackbox را دوباره start کنید.

## معیار پذیرش این Lab

- [x] همه containerها healthy
- [x] Targets سبز در UI
- [x] داده واقعی از `molab-demo-api`
- [x] فایل rules بارگذاری شده
- [x] اسکرین‌شات Targets در `screenshots/`