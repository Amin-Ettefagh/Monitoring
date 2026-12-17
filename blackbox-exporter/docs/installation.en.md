# Install blackbox-exporter — MOLAB Lab (English)

> Persian twin: [`installation.md`](./installation.md) · Master guide: [`docs/en/INSTALLATION-MASTER-GUIDE.md`](../../docs/en/INSTALLATION-MASTER-GUIDE.md) · Credentials: [`ACCESS.example.md`](../../ACCESS.example.md)

## 1) Intro

HTTP/TCP/ICMP probe exporter for Prometheus; probes Demo API/Nginx from outside the app containers.



## 2) Prerequisites

| Resource | Lab value |
| --- | --- |
| RAM | limit 128M |
| Host port | `29115` |
| Networks | `molab_demo_net` + `molab_prometheus_net` (external) |
| Dependency | Demo running; Prometheus preferred for scrape |

## 3) Pinned images

| Service | Image |
| --- | --- |
| blackbox | prom/blackbox-exporter:v0.25.0 |

## 4) `.env`

```powershell
cd blackbox-exporter
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| BLACKBOX_PORT | 29115 |
| DEMO_NETWORK | molab_demo_net |
| COMPOSE_PROJECT_NAME | molab-blackbox |

## 5) Start / Stop / Health

```text
start.ps1 / health-check.ps1 / stop.ps1 / backup.ps1
```

```powershell
cd ..\shared-demo-app
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 }

cd ..\blackbox-exporter
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
```

## 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Metrics | http://127.0.0.1:29115/metrics | — | no auth |
| In-network | molab-blackbox:9115 | — | — |

## 7) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:29115/metrics -UseBasicParsing
Invoke-WebRequest "http://127.0.0.1:29115/probe?target=http://molab-demo-nginx&module=http_2xx" -UseBasicParsing
```

## 8) Troubleshooting

| Issue | Fix |
| --- | --- |
| External network missing | Start Demo and/or Prometheus first |
| Stopping Blackbox → red Prom target | Expected; start again |

## 9) Backup

`.\scripts\backup.ps1` (mostly configs)

## 10) Definition of Done

- [ ] `/metrics` returns 200
- [ ] Blackbox job UP in Prometheus

**Lab-only credentials** — change passwords before any non-lab use.
