# Final project report (current status)

**Updated:** 2026-12-17

## Executive summary

Full Observability lab on Docker Desktop: **25+ stacks** (plus Demo), including Sentry-compatible GlitchTip, Netdata, Tempo, SkyWalking, and Dozzle.

References: [`ACCESS.example.md`](../../ACCESS.example.md) · [`INSTALLATION-MASTER-GUIDE.md`](./INSTALLATION-MASTER-GUIDE.md) · [`MONITORING-CATALOG.md`](./MONITORING-CATALOG.md)

## Tool status

| Tool | Complete? | Path |
|---|---|---|
| Shared Demo App | Yes | `shared-demo-app/` |
| Zabbix 7.0.9 | Yes | `zabbix/` |
| Prometheus stack | Yes | `prometheus/` |
| Blackbox Exporter | Yes | `blackbox-exporter/` |
| Grafana | Yes | `grafana/` |
| Uptime Kuma | Yes | `uptime-kuma/` |
| Loki + Promtail | Yes | `loki/` |
| Jaeger / Zipkin | Yes | `jaeger/`, `zipkin/` |
| VictoriaMetrics | Yes | `victoriametrics/` |
| InfluxDB 2.x | Yes | `influxdb/` |
| OpenTelemetry Collector | Yes | `opentelemetry/` |
| Elastic Stack 8.15 | Yes | `elastic-stack/` |
| SigNoz | Yes | `signoz/` |
| Uptrace | Yes | `uptrace/` |
| Nagios | Yes | `nagios/` |
| Thanos (sidecar+query) | Yes | `thanos/` |
| Postgres/Redis Exporters | Yes | `exporters/` |
| **Sentry folder = GlitchTip** | Yes | `sentry/` |
| **Netdata** | Yes | `netdata/` |
| **Grafana Tempo** | Yes | `tempo/` |
| **Apache SkyWalking** | Yes | `skywalking/` |
| **Dozzle** | Yes | `dozzle/` |
| PRTG | Limited (Windows) | `prtg/` |
| Datadog/New Relic/Dynatrace/Splunk Cloud | Catalog only | `MONITORING-CATALOG.md` |

## Limitations

- Official Sentry self-hosted was intentionally replaced with **GlitchTip** (light + SDK-compatible)
- Commercial SaaS tools do not ship as complete Docker lab stacks
- Thanos without object-store LTS (optional path may exist in optional compose files)
- High RAM usage if all stacks run concurrently

Persian twin: [`docs/fa/FINAL-REPORT.md`](../fa/FINAL-REPORT.md)
