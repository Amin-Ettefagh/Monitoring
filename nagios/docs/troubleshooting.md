# عیب‌یابی Nagios

## شبکه `molab_demo_net` یافت نشد

```powershell
cd ..\shared-demo-app
docker compose up -d
```

## سرویس HTTP CRITICAL

1. از داخل Nagios تست کنید:
   ```powershell
   docker exec molab-nagios /opt/nagios/libexec/check_http -H molab-demo-nginx -u /health -f follow
   ```
2. اگر `Could not resolve host` دیدید، نام کانتینر nginx را بررسی کنید:
   ```powershell
   docker ps --filter name=molab-demo-nginx
   ```

## UI باز نمی‌شود / 502

```powershell
docker logs molab-nagios --tail 80
docker compose restart nagios
```

## خطای اعتبارسنجی config

```powershell
docker exec molab-nagios /opt/nagios/bin/nagios -v /opt/nagios/etc/nagios.cfg
```

خطوط `Error` را در `configs/conf.d/` اصلاح کنید.

## رمز ورود

رمز از `.env` فقط در **اولین** ساخت کانتینر اعمال می‌شود. پس از تغییر `NAGIOSADMIN_PASS`:

```powershell
docker compose up -d --force-recreate nagios
```