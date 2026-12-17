# پیکربندی Blackbox

## فایل `configs/blackbox.yml`

ماژول `http_2xx` برای health endpointهای Demo استفاده می‌شود:

- `valid_status_codes: [200]`
- `timeout: 10s`
- `follow_redirects: true`

## اتصال به Prometheus

تعریف job در `prometheus/configs/prometheus/prometheus.yml`:

- job `blackbox-http` با relabel به `molab-blackbox:9115`
- job `blackbox-exporter` برای متریک‌های خود exporter

## افزودن هدف جدید

1. URL را به `static_configs.targets` در `blackbox-http` اضافه کنید.
2. Prometheus را reload کنید یا container را restart کنید.

## تست دستی پروب

```powershell
$u = "http://127.0.0.1:29115/probe?module=http_2xx&target=http%3A%2F%2Fmolab-demo-api%3A8000%2Fhealth"
Invoke-WebRequest $u -UseBasicParsing | Select-Object -ExpandProperty Content | Select-String probe_success
```