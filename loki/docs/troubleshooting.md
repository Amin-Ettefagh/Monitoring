# عیب‌یابی — Loki

## شبکه `molab_demo_net` پیدا نمی‌شود

Demo را start کنید: `shared-demo-app\scripts\start.ps1`

## Promtail لاگی نمی‌فرستد

- روی Windows، مسیر `docker.sock` باید توسط Docker Desktop در دسترس باشد.
- `docker logs molab-loki-promtail` را بررسی کنید.
- Loki را با `/ready` چک کنید.

## Query خالی

- چند دقیقه صبر کنید تا positions به‌روز شود.
- فیلتر را گسترده‌تر کنید: `{container=~".+"}`

## فضای دیسک

Retention در Loki ۷ روز است؛ volume `molab_loki_data` را دوره‌ای بررسی کنید.