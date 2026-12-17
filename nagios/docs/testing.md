# آزمایش Nagios

## چک خودکار

```powershell
cd nagios
.\scripts\health-check.ps1
```

انتظار:
- HTTP 200 روی `/nagios/` با Basic Auth
- خروجی `check_http` داخل کانتینر با کد 0

## چک دستی UI

1. مرورگر: http://127.0.0.1:28086/nagios/
2. ورود با `NAGIOSADMIN_USER` / `NAGIOSADMIN_PASS`
3. **Hosts → molab-demo-nginx** باید UP باشد
4. **Service Detail → HTTP /health** باید OK باشد

## سناریوی خرابی (اختیاری)

```powershell
docker stop molab-demo-nginx
# پس از ۲–۴ دقیقه سرویس CRITICAL می‌شود
docker start molab-demo-nginx
```

## اعتبارسنجی پیکربندی

```powershell
docker exec molab-nagios /opt/nagios/bin/nagios -v /opt/nagios/etc/nagios.cfg
```

باید پیام «Things look okay» نمایش داده شود.