# Monitoring / Observability tool catalog

> Covers tools **installed in the MOLAB Docker lab** and notable **market options** (SaaS / heavy / licensed).

## A) Installed in MOLAB (Docker)

| Tool | Category | UI port | Path |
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
| OpenTelemetry Collector | Pipeline | 24417 / 24418 | `opentelemetry/` |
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

### Why GlitchTip instead of official Sentry self-hosted?

Official Sentry self-hosted needs Kafka + ClickHouse + Snuba + Relay + many workers (dozens of services). For this lab, **GlitchTip** provides Sentry SDK–compatible error tracking with four light services. DSNs look like Sentry DSNs.

## B) Market options — no full Docker lab path

| Tool | Category | Why not full Docker lab | Suggested local alternative |
|---|---|---|---|
| Sentry Cloud / full self-hosted | Errors | Too heavy / cloud account | `sentry/` GlitchTip |
| Datadog | Full-stack SaaS | Agent + SaaS license | Prometheus / SigNoz |
| New Relic | APM SaaS | License + cloud ingest | Uptrace / SigNoz |
| Dynatrace | Full-stack | Proprietary OneAgent | SkyWalking / SigNoz |
| Splunk / Splunk Observability | Logs/SIEM | Heavy / licensed | Elastic Stack / SigNoz |
| Grafana Cloud | LGTM SaaS | Cloud | Grafana / Loki / Tempo local |
| PagerDuty / Opsgenie | Incident | SaaS alerting | Alertmanager |
| Checkmk / Icinga | Classic | Optional later | Nagios / Zabbix |

## C) Role map

| Role | Lab tools |
|---|---|
| Infra / Host | Zabbix, Netdata, Nagios, cAdvisor, Node Exporter |
| Metrics | Prometheus, VictoriaMetrics, Influx, Thanos |
| Logs | Loki, ELK, Dozzle |
| Traces | Jaeger, Zipkin, Tempo, OTel |
| APM / Errors | SigNoz, Uptrace, SkyWalking, GlitchTip (`sentry/`) |
| Synthetic | Blackbox, Uptime Kuma |
| Viz | Grafana |
| Windows Network | PRTG (outside Docker) |

Persian twin: [`docs/fa/MONITORING-CATALOG.md`](../fa/MONITORING-CATALOG.md)
