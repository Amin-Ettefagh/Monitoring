# پیکربندی Prometheus

## فایل‌های اصلی

| فایل | نقش |
|---|---|
| `configs/prometheus/prometheus.yml` | scrape jobs و alerting |
| `configs/prometheus/alerts/molab.rules.yml` | قوانین PromQL |
| `configs/alertmanager/alertmanager.yml` | مسیریابی هشدار |

## Scrape Jobs

| Job | هدف |
|---|---|
| `molab-demo-api` | `molab-demo-api:8000/metrics` |
| `node-exporter` | `node-exporter:9100` |
| `cadvisor` | `cadvisor:8080` |
| `blackbox-http` | probe به nginx و API health |
| `blackbox-exporter` | خود exporter |
| `postgres-exporter` | `molab-postgres-exporter:9187` (Demo Postgres) |
| `redis-exporter` | `molab-redis-exporter:9121` (Demo Redis) |

### پروب‌های Blackbox

اهداف ثابت در `prometheus.yml`:

- `http://molab-demo-nginx/health`
- `http://molab-demo-api:8000/health`

Relabel به `molab-blackbox:9115` با پارامتر `module=http_2xx`.

## قوانین هشدار (نمونه PromQL)

| Alert | عبارت |
|---|---|
| `InstanceDown` | `up == 0` |
| `HighCPU` | CPU غیر-idle از node-exporter > 80% |
| `BlackboxProbeFailed` | `probe_success{job="blackbox-http"} == 0` |

بازخوانی پیکربندی پس از ویرایش:

```powershell
Invoke-WebRequest -Method POST -Uri http://127.0.0.1:29090/-/reload -UseBasicParsing
```

(نیاز به `--web.enable-lifecycle` در command — از قبل فعال است.)

## Alertmanager

در Lab فقط receiver داخلی `molab-default` تعریف شده است. برای Production یک `webhook_configs` یا `email_configs` اضافه کنید.