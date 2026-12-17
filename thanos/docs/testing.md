# آزمایش Thanos

## health-check

```powershell
cd thanos
.\scripts\health-check.ps1
```

## PromQL از Query

```powershell
Invoke-RestMethod "http://127.0.0.1:29094/api/v1/query?query=up"
```

باید حداقل target `prometheus` و در صورت بالا بودن Demo، `molab-demo-api` دیده شود.

## مقایسه با Prometheus داخلی

```powershell
# مستقیم
Invoke-RestMethod "http://127.0.0.1:29095/api/v1/query?query=up"
# از طریق Thanos
Invoke-RestMethod "http://127.0.0.1:29094/api/v1/query?query=up"
```

نتایج برای داده تازه باید نزدیک باشند.

## MinIO

1. Console: http://127.0.0.1:29001
2. ورود با `MINIO_ROOT_USER` / `MINIO_ROOT_PASSWORD`
3. bucket `thanos` پس از چند ساعت (پس از cut block) object خواهد داشت.

## UI Query

مرورگر: http://127.0.0.1:29094 — تب Stores باید sidecar و store را healthy نشان دهد.