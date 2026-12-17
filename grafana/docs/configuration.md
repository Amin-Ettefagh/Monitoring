# پیکربندی Grafana

## ورود اولیه
| فیلد | مقدار |
|---|---|
| URL | http://127.0.0.1:23000 |
| کاربر | `admin` (یا `GRAFANA_ADMIN_USER`) |
| رمز | مقدار `GRAFANA_ADMIN_PASSWORD` در `.env` |

رمز در `.env` واقعی نگه‌داری می‌شود؛ نمونه در `.env.example`.

## منبع داده Prometheus
فایل: `configs/provisioning/datasources/prometheus.yaml`
```yaml
url: http://molab-prometheus:9090
uid: molab-prometheus
```

برای تست از داخل کانتینر Grafana (پس از Prometheus):
```powershell
docker exec molab-grafana wget -qO- http://molab-prometheus:9090/-/healthy
```

## داشبوردها
| فایل | عنوان | متریک‌های نمونه |
|---|---|---|
| `infrastructure-overview.json` | Infrastructure Overview | `up`, `node_cpu_*` |
| `docker-containers.json` | Docker Containers | `container_*` |
| `linux-server.json` | Linux Server | `node_*` |
| `api-performance.json` | API Performance | `demo_http_*` |

## هشدارها
- Contact point: `molab-webhook-stub` (webhook)
- Rule: `MOLAB Prometheus target down` — `min(up) < 1`

## شبکه‌ها
Compose سه شبکه دارد:
1. `molab_grafana_net` — داخلی
2. `molab_demo_net` — external
3. `molab_prometheus_net` — external (در صورت نبود ایجاد می‌شود)