# کاتالوگ ابزارهای Monitoring / Observability

> این سند هم ابزارهای **نصب‌شده در Lab** و هم گزینه‌های **مطرح بازار** (SaaS/سنگین) را پوشش می‌دهد.  
> نسخهٔ ساخت‌یافته: [`docs/fa/MONITORING-CATALOG.md`](./docs/fa/MONITORING-CATALOG.md) · [`docs/en/MONITORING-CATALOG.md`](./docs/en/MONITORING-CATALOG.md) · دسترسی: [`ACCESS.example.md`](./ACCESS.example.md)

## الف) نصب‌شده در MOLAB (Docker)

| ابزار | دسته | پورت UI | مسیر |
|---|---|---|---|
| Shared Demo | Target | 28000 / 28081 | `shared-demo-app/` |
| Zabbix | Infra | 28080 | `zabbix/` |
| Prometheus + Alertmanager | Metrics | 29090 / 29093 | `prometheus/` |
| Blackbox | Synthetic | 29115 | `blackbox-exporter/` |
| Grafana | Visualization | 23000 | `grafana/` |
| Uptime Kuma | Uptime | 23001 | `uptime-kuma/` |
| Loki | Logs | 23100 | `loki/` |
| Jaeger | Traces | 16686 | `jaeger/` |
| Zipkin | Traces | 9411 | `zipkin/` |
| VictoriaMetrics | TSDB | 8428 | `victoriametrics/` |
| InfluxDB | TSDB | 8086 | `influxdb/` |
| OpenTelemetry Collector | Pipeline | 24417/24418 | `opentelemetry/` |
| Elastic Stack | Logs/Search | 25601 / 29200 | `elastic-stack/` |
| SigNoz | Unified APM | 23301 | `signoz/` |
| Uptrace | APM | 23431 | `uptrace/` |
| Nagios | Classic | 28087 | `nagios/` |
| Thanos | Metrics Query | 29091 | `thanos/` |
| Postgres/Redis Exporter | Exporters | 29187 / 29121 | `exporters/` |
| **Sentry-compatible (GlitchTip)** | Errors/APM | **28088** | `sentry/` |
| **Netdata** | Real-time Infra | **28199** | `netdata/` |
| **Grafana Tempo** | Traces | **23200** | `tempo/` |
| **Apache SkyWalking** | APM | **28091** UI | `skywalking/` |
| **Dozzle** | Docker Logs UI | **28089** | `dozzle/` |
| PRTG | Infra (Windows) | — | `prtg/` docs only |

### چرا GlitchTip به‌جای Sentry self-hosted؟
Self-hosted رسمی Sentry نیاز به Kafka + ClickHouse + Snuba + Relay + چندین Worker دارد (ده‌ها سرویس). برای Lab، **GlitchTip** با API سازگار Sentry SDK همان نقش Error Tracking را با ۴ سرویس سبک می‌دهد. DSN شبیه Sentry ساخته می‌شود.

## ب) مطرح بازار — بدون Docker Lab کامل (SaaS / سنگین / لایسنس)

| ابزار | دسته | چرا در Lab Docker نیست | مسیر پیشنهادی |
|---|---|---|---|
| **Sentry Cloud / Self-Hosted کامل** | Errors | Self-hosted خیلی سنگین؛ Cloud نیاز حساب | `sentry/` (جایگزین سازگار) |
| **Datadog** | Full-stack SaaS | Agent + SaaS؛ لایسنس | Agent روی VM اختیاری |
| **New Relic** | APM SaaS | لایسنس + ingest ابری | — |
| **Dynatrace** | Full-stack | OneAgent proprietary | — |
| **AppDynamics** | APM Enterprise | لایسنس Cisco | — |
| **Splunk / Splunk Observability** | Logs/SIEM | خیلی سنگین / لایسنس | ELK/SigNoz جایگزین Lab |
| **Elastic Observability Cloud** | SaaS | ابری | `elastic-stack/` محلی |
| **Honeycomb** | Traces/Events | SaaS | Tempo/Jaeger محلی |
| **Lightstep / ServiceNow Cloud Observability** | Traces | SaaS | — |
| **Chronosphere** | Metrics | SaaS | VictoriaMetrics محلی |
| **Grafana Cloud** | LGTM SaaS | ابری | Grafana/Loki/Tempo محلی |
| **PagerDuty / Opsgenie** | Incident | SaaS alerting | Alertmanager محلی |
| **Checkmk / Icinga / Sensu** | Classic | اختیاری بعدی | نزدیک Nagios/Zabbix |
| **Graylog / OpenSearch Dashboards** | Logs | تداخل با ELK | `elastic-stack/` |
| **Pinpoint / Scouter** | APM Java | کمتر رایج از SkyWalking | `skywalking/` |
| **eBPF: Pixie / Parca / Beyla** | Kernel/Profiling | نیاز لینوکس واقعی | آینده |

## ج) نقشهٔ نقش‌ها

| نقش | ابزار Lab |
|---|---|
| Infra / Host | Zabbix, Netdata, Nagios, cAdvisor, Node Exporter |
| Metrics | Prometheus, VictoriaMetrics, Influx, Thanos |
| Logs | Loki, ELK, Dozzle |
| Traces | Jaeger, Zipkin, Tempo, OTel |
| APM / Errors | SigNoz, Uptrace, SkyWalking, Sentry(GlitchTip) |
| Synthetic | Blackbox, Uptime Kuma |
| Viz | Grafana |
| Windows Network | PRTG (خارج Docker) |
