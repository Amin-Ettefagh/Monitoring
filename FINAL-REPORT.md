# گزارش نهایی پروژه (وضعیت جاری)

**به‌روزرسانی:** 2026-12-15

## خلاصه اجرایی

Lab کامل Observability روی Docker Desktop: **+۲۵ استک** (به‌اضافه Demo)، شامل Sentry-compatible، Netdata، Tempo، SkyWalking و Dozzle.  
مراجع: [`ACCESS.example.md`](./ACCESS.example.md) · [`docs/fa/INSTALLATION-MASTER-GUIDE.md`](./docs/fa/INSTALLATION-MASTER-GUIDE.md) · [`docs/en/INSTALLATION-MASTER-GUIDE.md`](./docs/en/INSTALLATION-MASTER-GUIDE.md) · [`docs/en/FINAL-REPORT.md`](./docs/en/FINAL-REPORT.md)

## وضعیت ابزارها

| ابزار | Complete؟ | مسیر |
|---|---|---|
| Shared Demo App | ✅ | `shared-demo-app/` |
| Zabbix 7.0.9 | ✅ | `zabbix/` |
| Prometheus stack | ✅ | `prometheus/` |
| Blackbox Exporter | ✅ | `blackbox-exporter/` |
| Grafana | ✅ | `grafana/` |
| Uptime Kuma | ✅ | `uptime-kuma/` |
| Loki + Promtail | ✅ | `loki/` |
| Jaeger / Zipkin | ✅ | `jaeger/`, `zipkin/` |
| VictoriaMetrics | ✅ | `victoriametrics/` |
| InfluxDB 2.x | ✅ | `influxdb/` |
| OpenTelemetry Collector | ✅ | `opentelemetry/` |
| Elastic Stack 8.15 | ✅ | `elastic-stack/` |
| SigNoz | ✅ | `signoz/` |
| Uptrace | ✅ | `uptrace/` |
| Nagios | ✅ | `nagios/` |
| Thanos (sidecar+query) | ✅ | `thanos/` |
| Postgres/Redis Exporters | ✅ | `exporters/` |
| **Sentry (GlitchTip)** | ✅ | `sentry/` |
| **Netdata** | ✅ | `netdata/` |
| **Grafana Tempo** | ✅ | `tempo/` |
| **Apache SkyWalking** | ✅ | `skywalking/` |
| **Dozzle** | ✅ | `dozzle/` |
| PRTG | ⚠️ Limited (Windows) | `prtg/` |
| Datadog/New Relic/Dynatrace/Splunk Cloud | 📚 فقط کاتالوگ | `MONITORING-CATALOG.md` |

## محدودیت‌ها

- Sentry رسمی self-hosted عمداً با **GlitchTip** جایگزین شد (سبک + سازگار SDK)
- SaaSهای تجاری در Docker کامل نمی‌آیند
- Thanos بدون object-store LTS (اختیاری در `docker-compose.full.yml.optional`)
- مصرف بالای RAM با همه استک‌های همزمان
