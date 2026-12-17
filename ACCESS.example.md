# MOLAB — Lab URLs and credentials (example)

> **Lab only.** These are documented local lab defaults for learning on `127.0.0.1`.  
> **Change all passwords, tokens, and secrets before any non-lab or production-like use.**  
> Do not treat this file as a production secret store.

> Install master (FA): [`docs/fa/INSTALLATION-MASTER-GUIDE.md`](./docs/fa/INSTALLATION-MASTER-GUIDE.md) · (EN): [`docs/en/INSTALLATION-MASTER-GUIDE.md`](./docs/en/INSTALLATION-MASTER-GUIDE.md)  
> Full tool catalog: [`docs/en/MONITORING-CATALOG.md`](./docs/en/MONITORING-CATALOG.md) / [`docs/fa/MONITORING-CATALOG.md`](./docs/fa/MONITORING-CATALOG.md)  
> Wave start: `.\scripts\start-all.ps1`

## Demo and shared infrastructure

| Tool | URL / endpoint | User | Password / token |
|---|---|---|---|
| Demo API | http://127.0.0.1:28000 | — | — |
| Demo Nginx | http://127.0.0.1:28081 | — | — |
| Demo RabbitMQ | http://127.0.0.1:25672 | `demo_mq` | `ChangeMe_Demo_Mq_2026!` |
| Demo Postgres | `127.0.0.1:25433` | `demo_user` | `ChangeMe_Demo_Pg_2026!` |
| Demo Redis | `127.0.0.1:26379` | — | `ChangeMe_Demo_Redis_2026!` |

## Classic monitoring / metrics / infra

| Tool | URL / endpoint | User | Password / token |
|---|---|---|---|
| **Zabbix** | http://127.0.0.1:28080 | `Admin` | `Molab_Secure_9x!Qp72` |
| Zabbix Server | `127.0.0.1:28051` | — | — |
| **Prometheus** | http://127.0.0.1:29090 | — | no auth |
| Alertmanager | http://127.0.0.1:29093 | — | no auth |
| cAdvisor | http://127.0.0.1:28082 | — | no auth |
| **Blackbox** | http://127.0.0.1:29115 | — | no auth |
| **Grafana** | http://127.0.0.1:23000 | `admin` | `Molab_Graf_9x!Qp72` |
| **Uptime Kuma** | http://127.0.0.1:23001 | first login | suggested `admin` / `Molab_Kuma_9x!Qp72` |
| **VictoriaMetrics** | http://127.0.0.1:8428 | — | no auth |
| **InfluxDB** | http://127.0.0.1:8086 | `molab` | `Molab_Influx_9x!Qp72` |
| Influx Token | — | — | `molab-influx-lab-token-change-me-32chars` |
| **Nagios** | http://127.0.0.1:28087/nagios/ | `nagiosadmin` | `Molab_Nagios_9x!Qp72` |
| **Thanos Query** | http://127.0.0.1:29091 | — | no auth |
| Thanos Sidecar | HTTP `:29095` · gRPC `:29094` | — | — |
| **Netdata** | http://127.0.0.1:28199 | — | no auth |
| Postgres Exporter | http://127.0.0.1:29187/metrics | — | — |
| Redis Exporter | http://127.0.0.1:29121/metrics | — | — |

## Logs / tracing / APM / errors

| Tool | URL / endpoint | User | Password / token |
|---|---|---|---|
| **Loki** | http://127.0.0.1:23100 | — | via Grafana |
| **Jaeger** | http://127.0.0.1:16686 | — | no auth |
| **Zipkin** | http://127.0.0.1:9411 | — | no auth |
| **Grafana Tempo** | http://127.0.0.1:23200 | — | OTLP `:24347`/`:24348` |
| **OTel Collector** | OTLP `:24417` / `:24418` | — | — |
| **Elasticsearch** | http://127.0.0.1:29200 | — | security off |
| **Kibana** | http://127.0.0.1:25601 | — | no auth |
| **SigNoz** | http://127.0.0.1:23301 | first UI signup | — |
| **Uptrace** | http://127.0.0.1:23431 | `admin@uptrace.local` | `admin` |
| **Sentry folder = GlitchTip** | http://127.0.0.1:28088 | first UI signup | open registration |
| **SkyWalking UI** | http://127.0.0.1:28091 | — | no auth |
| SkyWalking OAP | HTTP `:28090` · gRPC `:28180` | — | — |
| **Dozzle** | http://127.0.0.1:28089 | — | logs for `molab-*` containers |

## No official Docker path

| Tool | Status |
|---|---|
| **PRTG** | Windows/VM only — `prtg/docs/installation.md` / `prtg/docs/installation.en.md` |
| Datadog / New Relic / Dynatrace / Splunk Cloud | SaaS — see `docs/en/MONITORING-CATALOG.md` |

## Start all

```powershell
.\scripts\start-all.ps1
```
