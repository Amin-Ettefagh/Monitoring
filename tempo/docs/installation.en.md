# Install tempo — MOLAB Lab (English)

> Persian twin: [`installation.md`](./installation.md) · Master guide: [`docs/en/INSTALLATION-MASTER-GUIDE.md`](../../docs/en/INSTALLATION-MASTER-GUIDE.md) · Credentials: [`ACCESS.example.md`](../../ACCESS.example.md)

## 1) Intro

Grafana Tempo single-binary trace backend with OTLP receivers. Pair with Grafana Explore for Trace ID lookup.



## 2) Prerequisites

| Resource | Lab value |
| --- | --- |
| RAM | ~512M |
| Ports | HTTP `23200`; OTLP gRPC `24347`; OTLP HTTP `24348` |
| Networks | `molab_demo_net`, `molab_grafana_net` |

## 3) Pinned images

| Service | Image |
| --- | --- |
| tempo | grafana/tempo:2.7.1 |

## 4) `.env`

```powershell
cd tempo
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| TEMPO_HTTP_PORT | 23200 |
| TEMPO_OTLP_GRPC_PORT | 24347 |
| TEMPO_OTLP_HTTP_PORT | 24348 |
| DEMO_NETWORK | molab_demo_net |
| GRAFANA_NETWORK | molab_grafana_net |

## 5) Start / Stop / Health

```text
`docker compose up -d`
```

```powershell
cd ..\shared-demo-app
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 }

cd ..\tempo
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
```

## 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Tempo ready | http://127.0.0.1:23200/ready | — | no auth |
| OTLP | 127.0.0.1:24347 / 24348 | — | — |

## 7) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:23200/ready -UseBasicParsing
```

## 8) Troubleshooting

| Issue | Fix |
| --- | --- |
| Grafana cannot query Tempo | Add datasource `http://molab-tempo:3200` on shared grafana net |
| No traces | Send OTLP to 24347/24348 from SDK/Collector |

## 9) Backup

Config under configs/; data volume per compose

## 10) Definition of Done

- [ ] `/ready` OK
- [ ] OTLP accepted
- [ ] Trace visible in Grafana Explore

**Lab-only credentials** — change passwords before any non-lab use.
