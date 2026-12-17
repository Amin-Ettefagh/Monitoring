# عیب‌یابی Grafana

## شبکه molab_demo_net یافت نشد
Demo را اول start کنید:
```powershell
cd shared-demo-app; .\scripts\start.ps1
```

## Datasource خطا / No data
- آیا `molab-prometheus` روی `molab_prometheus_net` در حال اجراست؟
- نام سرویس باید دقیقاً `molab-prometheus` باشد (در stack آینده prometheus/).
- تا قبل از Prometheus، رفتار «No data» طبیعی است.

## رمز ورود کار نمی‌کند
اگر volume قبلاً با رمز دیگر ساخته شده:
```powershell
.\scripts\stop.ps1
docker volume rm molab_grafana_data   # فقط در محیط Lab — داده از بین می‌رود
.\scripts\start.ps1
```

## Healthcheck ناموفق
```powershell
docker logs molab-grafana --tail 80
```
خطاهای provisioning در لاگ مشخص است.

## پورت 23000 اشغال
در `.env` مقدار `GRAFANA_PORT` را تغییر دهید و `GRAFANA_ROOT_URL` را هم‌خوان کنید.