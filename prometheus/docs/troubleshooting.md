# عیب‌یابی Prometheus

## شبکه `molab_demo_net` یافت نشد

ابتدا Demo را اجرا کنید:

```powershell
cd shared-demo-app
.\scripts\start.ps1
```

## Target `molab-demo-api` down

- Container `molab-demo-api` باید healthy باشد.
- Prometheus باید به `molab_demo_net` متصل باشد (`docker inspect molab-prometheus`).

## Targetهای Blackbox down

- `molab-blackbox` باید روی همان شبکه demo باشد.
- نام DNS داخل compose: `molab-demo-nginx` نه `nginx`.

## Node Exporter بدون متریک CPU

روی بعضی میزبان‌های Windows/WSL2 mount `/proc` محدود است. در Lab همچنان container healthy می‌ماند؛ برای Production از node_exporter روی میزبان لینوکسی یا windows_exporter استفاده کنید.

## cAdvisor unhealthy

نیاز به `privileged: true` و دسترسی docker.sock دارد. در Docker Desktop معمولاً پس از ۳۰ ثانیه سالم می‌شود.

## پورت در اشغال

پورت‌ها فقط روی `127.0.0.1` bind شده‌اند. با `netstat -ano | findstr 29090` فرآیند متداخل را پیدا کنید.

## Reload پیکربندی

```powershell
Invoke-WebRequest -Method POST http://127.0.0.1:29090/-/reload -UseBasicParsing
```

اگر خطا داد، لاگ:

```powershell
docker logs molab-prometheus --tail 80
```