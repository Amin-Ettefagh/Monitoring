# راهنمای مادر Monitoring & Observability

> نصب عملی هر ابزار: [`INSTALLATION-MASTER-GUIDE.md`](./INSTALLATION-MASTER-GUIDE.md) — آدرس‌ها: [`ACCESS.md`](./ACCESS.md)

## ۱. معرفی ابزارها و وضعیت Lab

| ابزار | دسته | وضعیت Lab | یادداشت |
|---|---|---|---|
| shared-demo-app | Test target | ✅ Complete | شبکه `molab_demo_net` |
| Zabbix | Infrastructure Monitoring | ✅ Complete | 7.0.9 |
| Prometheus | Metrics | ✅ Complete | + Alertmanager, node/cAdvisor |
| Blackbox Exporter | Synthetic Probes | ✅ Complete | |
| Grafana | Visualization | ✅ Complete | 11.4 provisioning |
| Uptime Kuma | Synthetic / Uptime | ✅ Complete | |
| Grafana Loki | Logging | ✅ Complete | + Promtail |
| Jaeger | Tracing | ✅ Complete | memory storage |
| Zipkin | Tracing | ✅ Complete | |
| VictoriaMetrics | Metrics TSDB | ✅ Complete | + vmagent |
| InfluxDB | Time Series | ✅ Complete | + Telegraf |
| OpenTelemetry Collector | Telemetry Pipeline | ✅ Complete | OTLP 24417/24418 |
| ELK Stack | Logging | ✅ Complete | ES/Kibana/Logstash |
| SigNoz | APM / Unified OTel | ✅ Complete | UI 23301 |
| Uptrace | APM / OTel | ✅ Complete | UI 23431 |
| Nagios Core | Classic Monitoring | ✅ Complete | UI 28087 |
| Thanos | Metrics Query/Sidecar | ✅ Complete | Query 29091 |
| Exporters | Postgres/Redis | ✅ Complete | 29187 / 29121 |
| PRTG | Infrastructure / Network | ⚠️ Limited | Windows/VM؛ بدون Docker |

**Complete** = compose + scripts + smoke documented و در Lab قابل اجرا.  
**Limited** = محدودیت پلتفرم (مثلاً PRTG فقط Windows).

## ۲–۱۸. بخش‌های مقایسه‌ای

جداول معماری، جمع‌آوری داده، Metrics/Logs/Traces، Alerting، Dashboard، Storage، Scalability، Resource، Complexity، Use-case و معماری‌های پیشنهادی سازمانی / Microservices / Kubernetes / Swarm پس از تکمیل حداقل Prometheus + Grafana + Loki + یک APM پایدار تکمیل و قفل می‌شوند.

تا آن زمان مرجع وضعیت اجرایی: [`EXECUTION-PLAN.md`](./EXECUTION-PLAN.md)، [`FINAL-REPORT.md`](./FINAL-REPORT.md) و گزارش‌های هر پوشه `*/reports/`.

*به‌روزرسانی وضعیت: 2026-12-15*