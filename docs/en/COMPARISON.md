# Tool comparison table

> Full install: [`INSTALLATION-MASTER-GUIDE.md`](./INSTALLATION-MASTER-GUIDE.md) · Access: [`ACCESS.example.md`](../../ACCESS.example.md)

| Tool | Category | Metrics | Logs | Traces | Alert | Dashboard | Install | Approx lab resources | Status |
|---|---|---|---|---|---|---|---|---|---|
| Shared Demo | Target | — | limited | addable | — | — | easy | ~1.5GB | Complete |
| Zabbix | Infra | strong | limited | no | strong | strong | medium | ~2GB | Complete |
| Prometheus | Metrics | strong | no | no | Alertmanager | with Grafana | easy | ~1GB | Complete |
| Blackbox | Synthetic | probe | no | no | Prometheus | Grafana | easy | ~0.1GB | Complete |
| Grafana | Viz | via DS | Loki | Jaeger/... | yes | very strong | easy | ~0.5GB | Complete |
| Uptime Kuma | Synthetic | uptime | no | no | strong | status page | very easy | ~0.25GB | Complete |
| Loki | Logs | no | strong | no | with Grafana | Grafana | medium | ~1GB | Complete |
| Jaeger | Traces | limited | no | strong | limited | UI | easy | ~0.5GB | Complete |
| Zipkin | Traces | limited | no | medium | limited | UI | easy | ~0.4GB | Complete |
| Tempo | Traces | no | no | strong | via Grafana | Grafana | easy | ~0.5GB | Complete |
| VictoriaMetrics | TSDB | very strong | no | no | with VMAlert | Grafana/vmui | easy | ~1GB | Complete |
| InfluxDB | TSDB | strong | no | no | tasks | UI/Grafana | medium | ~1GB | Complete |
| Nagios | Classic | medium | limited | no | strong | weak | medium | ~0.75GB | Complete |
| Thanos | Query/Sidecar | strong | no | no | indirect | Query UI | medium | ~0.9GB | Complete |
| OTel Collector | Pipeline | yes | yes | yes | no | no | medium | ~0.4GB | Complete |
| ELK | Logs | limited | very strong | limited | Watcher | Kibana | hard | 4–6GB | Complete |
| SigNoz | Unified | strong | strong | strong | strong | strong | medium | 4–6GB | Complete |
| Uptrace | APM | strong | medium | strong | medium | good | medium | ~3GB | Complete |
| SkyWalking | APM | strong | limited | strong | medium | UI | medium | ~1.5GB | Complete |
| GlitchTip (`sentry/`) | Errors | limited | via issues | no | yes | UI | easy | ~1GB | Complete |
| Netdata | Infra RT | strong | limited | no | yes | strong | easy | ~0.5–1GB | Complete |
| Dozzle | Live logs | no | containers | no | no | UI | easy | ~0.1GB | Complete |
| Exporters | DB metrics | strong | no | no | with Prom | Grafana | easy | ~0.2GB | Complete |
| PRTG | Infra/Net | strong | limited | no | strong | medium | license/Windows | variable | Limited |

*Updated: 2026-12-17 — lab data from compose and ACCESS.example; not an official benchmark. Current Thanos is sidecar+query (no object-store LTS).*

Persian twin: [`docs/fa/COMPARISON.md`](../fa/COMPARISON.md)
