# جدول مقایسه‌ای ابزارها (در حال تکمیل)

> نصب کامل: [`docs/en/INSTALLATION-MASTER-GUIDE.md`](./docs/en/INSTALLATION-MASTER-GUIDE.md) · دسترسی: [`ACCESS.example.md`](./ACCESS.example.md) · فارسی: [`docs/fa/COMPARISON.md`](./docs/fa/COMPARISON.md)

| ابزار | دسته | Metrics | Logs | Traces | Alert | Dashboard | نصب | منابع تقریبی Lab | وضعیت |
|---|---|---|---|---|---|---|---|---|---|
| Shared Demo | Target | — | محدود | قابل افزودن | — | — | آسان | ~1.5GB | ✅ Complete |
| Zabbix | Infra | قوی | محدود | خیر | قوی | قوی | متوسط | ~2GB | ✅ Complete |
| Prometheus | Metrics | قوی | خیر | خیر | Alertmanager | با Grafana | آسان | ~1GB | ✅ Complete |
| Blackbox | Synthetic | Probe | خیر | خیر | Prometheus | Grafana | آسان | ~0.1GB | ✅ Complete |
| Grafana | Viz | از DS | Loki | Jaeger/... | بله | بسیار قوی | آسان | ~0.5GB | ✅ Complete |
| Uptime Kuma | Synthetic | Uptime | خیر | خیر | قوی | Status page | بسیار آسان | ~0.25GB | ✅ Complete |
| Loki | Logs | خیر | قوی | خیر | با Grafana | Grafana | متوسط | ~1GB | ✅ Complete |
| Jaeger | Traces | محدود | خیر | قوی | محدود | UI | آسان | ~0.5GB | ✅ Complete |
| Zipkin | Traces | محدود | خیر | متوسط | محدود | UI | آسان | ~0.4GB | ✅ Complete |
| VictoriaMetrics | TSDB | بسیار قوی | خیر | خیر | با VMAlert | Grafana/vmui | آسان | ~1GB | ✅ Complete |
| InfluxDB | TSDB | قوی | خیر | خیر | Tasks | UI/Grafana | متوسط | ~1GB | ✅ Complete |
| Nagios | Classic | متوسط | محدود | خیر | قوی | ضعیف | متوسط | ~0.75GB | ✅ Complete |
| Thanos | Query/Sidecar | قوی | خیر | خیر | غیرمستقیم | Query UI | متوسط | ~0.9GB | ✅ Complete |
| OTel Collector | Pipeline | بله | بله | بله | خیر | خیر | متوسط | ~0.4GB | ✅ Complete |
| ELK | Logs | محدود | بسیار قوی | محدود | Watcher | Kibana | سخت | 4–6GB | ✅ Complete |
| SigNoz | Unified | قوی | قوی | قوی | قوی | قوی | متوسط | 4–6GB | ✅ Complete |
| Uptrace | APM | قوی | متوسط | قوی | متوسط | خوب | متوسط | ~3GB | ✅ Complete |
| Exporters | DB metrics | قوی | خیر | خیر | با Prom | Grafana | آسان | ~0.2GB | ✅ Complete |
| PRTG | Infra/Net | قوی | محدود | خیر | قوی | متوسط | لایسنس/ویندوز | متغیر | ⚠️ Limited |

*به‌روزرسانی: 2026-12-15 — داده Lab از compose و ACCESS؛ نه benchmark رسمی. Thanos فعلی sidecar+query (بدون object-store LTS).*
