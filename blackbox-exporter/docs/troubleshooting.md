# عیب‌یابی Blackbox

## probe_success 0 برای nginx

- `molab-demo-nginx` باید healthy باشد.
- از داخل شبکه demo نام host باید `molab-demo-nginx` باشد (نام container).

## DNS / connection refused

Blackbox باید روی `molab_demo_net` باشد:

```powershell
docker inspect molab-blackbox --format "{{json .NetworkSettings.Networks}}"
```

## پورت 29115 در دسترس نیست

فقط localhost bind شده است. از همان ماشین تست کنید.

## تغییر ماژول

پس از ویرایش `blackbox.yml`:

```powershell
docker compose restart blackbox
```