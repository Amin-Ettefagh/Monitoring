# MOLAB — Lab URLs and credentials (example)

> **Lab only.** These are documented local lab defaults for learning on `127.0.0.1`.  
> **Change all passwords, tokens, and secrets before any non-lab or production-like use.**  
> Do not treat this file as a production secret store.

> Install master (FA): [`docs/fa/INSTALLATION-MASTER-GUIDE.md`](./docs/fa/INSTALLATION-MASTER-GUIDE.md) · (EN): [`docs/en/INSTALLATION-MASTER-GUIDE.md`](./docs/en/INSTALLATION-MASTER-GUIDE.md)  
> Full tool catalog: [`docs/en/MONITORING-CATALOG.md`](./docs/en/MONITORING-CATALOG.md) / [`docs/fa/MONITORING-CATALOG.md`](./docs/fa/MONITORING-CATALOG.md)  
> Wave start: `.\scripts\start-all.ps1`  
> Apply demo login and showcase dashboard: `.\scripts\setup-demo.ps1`

## Demo login

| Field | Value |
|---|---|
| User | `amin` |
| Password | `154@Amin` |
| Showcase dashboard | http://127.0.0.1:23000/d/molab-demo-showcase |
| Demo app | http://127.0.0.1:28081 |

Email-based UIs (SigNoz, Uptrace, GlitchTip) use `amin@molab.local` with the same password. Prometheus, Jaeger, Zipkin, Kibana, and SkyWalking have no built-in login.

## Demo and shared infrastructure

| Tool | URL / endpoint | User | Password / token |
|---|---|---|---|
| Demo API | http://127.0.0.1:28000 | — | — |
| Demo Nginx | http://127.0.0.1:28081 | — | — |
| Demo RabbitMQ | http://127.0.0.1:25672 | `amin` | `154@Amin` |
| Demo Postgres | `127.0.0.1:25433` | `demo_user` | `ChangeMe_Demo_Pg_2026!` |
| Demo Redis | `127.0.0.1:26379` | — | `ChangeMe_Demo_Redis_2026!` |

## Classic monitoring / metrics / infra

| Tool | URL / endpoint | User | Password / token |
|---|---|---|---|
| **Zabbix** | http://127.0.0.1:28080 | `amin` | `154@Amin` |
| Zabbix Server | `127.0.0.1:28051` | — | — |
| **Prometheus** | http://127.0.0.1:29090 | — | no auth |
| Alertmanager | http://127.0.0.1:29093 | — | no auth |
| cAdvisor | http://127.0.0.1:28082 | — | no auth |
| **Blackbox** | http://127.0.0.1:29115 | — | no auth |
| **Grafana** | http://127.0.0.1:23000 | `amin` | `154@Amin` |
| **Uptime Kuma** | http://127.0.0.1:23001 | `amin` | `154@Amin` |
| **VictoriaMetrics** | http://127.0.0.1:8428 | — | no auth |
| **InfluxDB** | http://127.0.0.1:8086 | `amin` | `154@Amin` |
| Influx Token | — | — | `molab-influx-lab-token-change-me-32chars` |
| **Nagios** | http://127.0.0.1:28087/nagios/ | `amin` | `154@Amin` |
| **Thanos Query** | http://127.0.0.1:29091 | — | no auth |
| Thanos Sidecar | HTTP `:29095` · gRPC `:29094` | — | — |
| **Netdata** | http://127.0.0.1:28199 | `amin` | `154@Amin` |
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
| **SigNoz** | http://127.0.0.1:23301 | `amin@molab.local` | `154@Amin` |
| **Uptrace** | http://127.0.0.1:23431 | `amin@molab.local` | `154@Amin` |
| **Sentry folder = GlitchTip** | http://127.0.0.1:28088 | `amin@molab.local` | `154@Amin` |
| **SkyWalking UI** | http://127.0.0.1:28091 | — | no auth |
| SkyWalking OAP | HTTP `:28090` · gRPC `:28180` | — | — |
| **Dozzle** | http://127.0.0.1:28089 | `amin` | `154@Amin` |

## No official Docker path

| Tool | Status |
|---|---|
| **PRTG** | Windows/VM only — `prtg/docs/installation.md` / `prtg/docs/installation.en.md` |
| Datadog / New Relic / Dynatrace / Splunk Cloud | SaaS — see `docs/en/MONITORING-CATALOG.md` |

## Start all

```powershell
.\scripts\start-all.ps1
.\scripts\setup-demo.ps1
```
