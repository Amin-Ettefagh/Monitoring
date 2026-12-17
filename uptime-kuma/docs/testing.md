# تست Uptime Kuma

```powershell
.\scripts\health-check.ps1
```

## انتظار
- کانتینر `healthy`
- صفحه login یا dashboard با HTTP 200
- پس از bootstrap: سه مانیتور (یا دو مانیتور اگر ping غیرفعال)

## تست از داخل شبکه دمو
```powershell
docker run --rm --network molab_demo_net curlimages/curl:8.11.1 -fsS http://molab-demo-nginx/health
```

## Ping
اگر مانیتور ICMP قرمز است، در Lab معمولاً به‌خاطر محدودیت `CAP_NET_RAW` است — HTTP و TCP باید سبز باشند.