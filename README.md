# MOLAB — Monitoring & Observability Lab

> Hands-on lab for infrastructure monitoring, metrics, logs, distributed tracing, APM, and error tracking with Docker Desktop.

![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?logo=docker&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Windows%20%2F%20Docker%20Desktop-0078D4)
![PowerShell](https://img.shields.io/badge/PowerShell-Automation-5391FE)
![Purpose](https://img.shields.io/badge/Purpose-Learning%20%26%20Lab-13A89E)
![License](https://img.shields.io/badge/License-MIT-green)

**Repository:** [https://github.com/Amin-Ettefagh/Monitoring](https://github.com/Amin-Ettefagh/Monitoring)

MOLAB is a modular learning environment for implementing, testing, and comparing Monitoring and Observability tools. All stacks share a common demo application so you can inspect metrics, logs, traces, infrastructure health, and application behavior in a repeatable scenario.

**This repository is for education and local lab use only.** Do not deploy it to production without independent hardening. Lab credentials are placeholders — change them before any non-lab use.

**Persian docs:** [`README.fa.md`](./README.fa.md)

---

## Contents

- [Quick start](#quick-start)
- [Requirements](#requirements)
- [Architecture](#architecture)
- [Tool catalog & ports](#tool-catalog--ports)
- [Documentation](#documentation)
- [Security](#security)
- [Contributing](#contributing)
- [License](#license)

---

## Quick start

```powershell
git clone https://github.com/Amin-Ettefagh/Monitoring.git
Set-Location Monitoring

docker version
docker compose version
```

Start the shared demo, Prometheus, and Grafana:

```powershell
Copy-Item shared-demo-app\.env.example shared-demo-app\.env
Set-Location shared-demo-app; .\scripts\start.ps1; Set-Location ..

Copy-Item prometheus\.env.example prometheus\.env
Set-Location prometheus; .\scripts\start.ps1; Set-Location ..

Copy-Item grafana\.env.example grafana\.env
# Align GRAFANA_ADMIN_PASSWORD with ACCESS.example.md before first start
Set-Location grafana; .\scripts\start.ps1; Set-Location ..
```

| Service | URL |
|---|---|
| Demo API | http://127.0.0.1:28000 |
| Demo app | http://127.0.0.1:28081 |
| Prometheus | http://127.0.0.1:29090 |
| Grafana | http://127.0.0.1:23000 |
| Showcase dashboard | http://127.0.0.1:23000/d/molab-demo-showcase |

Lab UI login for the demo: `amin` / `154@Amin` (see [`ACCESS.example.md`](./ACCESS.example.md)). After stacks are up, run `.\scripts\setup-demo.ps1`.

Wave start for all Docker lab stacks:

```powershell
.\scripts\start-all.ps1
```

Lab URLs and placeholder credentials: [`ACCESS.example.md`](./ACCESS.example.md)  
Full install master (EN): [`docs/en/INSTALLATION-MASTER-GUIDE.md`](./docs/en/INSTALLATION-MASTER-GUIDE.md)

---

## Requirements

| Item | Lab requirement |
|---|---|
| OS | Windows 10/11 + Docker Desktop (Linux containers) |
| Docker Engine | ≥ 24 |
| Docker Compose | Plugin `docker compose` ≥ 2.20 |
| Shell | PowerShell (some folders also have Bash scripts) |
| Free RAM | ≥ 8 GB for Demo + a few medium stacks |
| Free disk | ≥ 15 GB for images and volumes |
| Ports | Lab range mainly `28xxx` / `29xxx` / `23xxx`, bound to `127.0.0.1` |

Environment snapshot: [`PHASE0-ENVIRONMENT-REPORT.md`](./PHASE0-ENVIRONMENT-REPORT.md)

---

## Architecture

### Shared demo application

```mermaid
flowchart LR
    Loadgen[Load Generator] --> Nginx[Nginx Reverse Proxy]
    Client[HTTP Client] --> Nginx
    Nginx --> API[FastAPI]
    API --> PG[(PostgreSQL)]
    API --> Redis[(Redis)]
    API --> MQ[RabbitMQ]
    MQ --> Worker[Background Worker]
```

### Observability reference flow

```mermaid
flowchart TB
    A["Targets: API / Host / Container / DB"] --> B["Agents / Exporters / SDK / Probes"]
    B --> C["Collection: Pull / Push / OTLP"]
    C --> D["Filter / Batch / Enrich / Sample"]
    D --> M["Metrics TSDB"]
    D --> L["Log Store"]
    D --> T["Trace Backend"]
    M --> G["Dashboards / Query / Rules"]
    L --> G
    T --> G
    G --> R["Alerting / Incident Response"]
```

Stacks are independent. Some compete; others complement. This diagram is a reference architecture, not a claim that every backend is wired together at once.

| Docker network | Role |
|---|---|
| `molab_demo_net` | Shared demo + most tools |
| `molab_prometheus_net` | Prometheus-dependent stacks |
| `molab_jaeger_net` | OTel Collector ↔ Jaeger |

---

## Tool catalog & ports

| Category | Tool | Host UI / API | Status |
|---|---|---|---|
| Target | Shared Demo | 28000 / 28081 | Complete |
| Infra | Zabbix | 28080 | Complete |
| Infra | Nagios | 28087 | Complete |
| Infra | Netdata | 28199 | Complete |
| Network | PRTG | Windows / VM only | Limited |
| Metrics | Prometheus + Alertmanager | 29090 / 29093 | Complete |
| Synthetic | Blackbox Exporter | 29115 | Complete |
| Export | Postgres / Redis Exporters | 29187 / 29121 | Complete |
| Visualization | Grafana | 23000 | Complete |
| Uptime | Uptime Kuma | 23001 | Complete |
| TSDB | VictoriaMetrics | 8428 | Complete |
| TSDB | InfluxDB | 8086 | Complete |
| Metrics Query | Thanos (sidecar + query) | 29091 | Complete |
| Logs | Loki | 23100 | Complete |
| Logs/Search | Elastic Stack | 25601 / 29200 | Complete |
| Live logs | Dozzle | 28089 | Complete |
| Tracing | Jaeger | 16686 | Complete |
| Tracing | Zipkin | 9411 | Complete |
| Tracing | Grafana Tempo | 23200 | Complete |
| Pipeline | OpenTelemetry Collector | 24417 / 24418 | Complete |
| Unified APM | SigNoz | 23301 | Complete |
| APM | Uptrace | 23431 | Complete |
| APM | Apache SkyWalking | 28091 | Complete |
| Errors | **GlitchTip** (Sentry-compatible) in `sentry/` | 28088 | Complete |

> The `sentry/` folder runs **GlitchTip**, not official Sentry self-hosted. It accepts Sentry SDK / DSN workflows with a much lighter Docker footprint.

Full catalog (lab + market SaaS notes): [`docs/en/MONITORING-CATALOG.md`](./docs/en/MONITORING-CATALOG.md)

---

## Documentation

| Document | Language | Purpose |
|---|---|---|
| [`README.fa.md`](./README.fa.md) | FA | Full Persian project guide |
| [`docs/en/INSTALLATION-MASTER-GUIDE.md`](./docs/en/INSTALLATION-MASTER-GUIDE.md) | EN | Install every stack (images, ports, smoke, DoD) |
| [`docs/fa/INSTALLATION-MASTER-GUIDE.md`](./docs/fa/INSTALLATION-MASTER-GUIDE.md) | FA | Same master guide in Persian |
| [`docs/en/MONITORING-CATALOG.md`](./docs/en/MONITORING-CATALOG.md) | EN | Tool roles and market options |
| [`docs/en/COMPARISON.md`](./docs/en/COMPARISON.md) | EN | Capability comparison |
| [`docs/en/FINAL-REPORT.md`](./docs/en/FINAL-REPORT.md) | EN | Completion status |
| [`docs/en/ACCESS.md`](./docs/en/ACCESS.md) | EN | Points to credential example |
| [`ACCESS.example.md`](./ACCESS.example.md) | FA/EN table | Lab URLs and placeholder credentials |
| [`docs/en/README.md`](./docs/en/README.md) | EN | English docs index |
| [`docs/fa/README.md`](./docs/fa/README.md) | FA | Persian docs index |
| `<tool>/docs/installation.md` | FA | Per-stack install |
| `<tool>/docs/installation.en.md` | EN | Per-stack install (English) |

---

## Security

- Credentials in `.env.example` / `ACCESS.example.md` are **lab defaults only**. Change them before any shared or production-like use.
- Real `.env` files and secrets are gitignored — do not commit them.
- Host ports bind to `127.0.0.1` by design.
- Elastic Stack runs with xpack security disabled for local lab convenience.

---

## Contributing

See [`CONTRIBUTING.md`](./CONTRIBUTING.md) (English) and [`CONTRIBUTING.fa.md`](./CONTRIBUTING.fa.md) (Persian).

---

## License

MIT — see [`LICENSE`](./LICENSE).
