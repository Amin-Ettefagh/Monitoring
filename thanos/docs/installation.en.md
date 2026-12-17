# Install thanos — MOLAB Lab (English)

> Persian twin: [`installation.md`](./installation.md) · Master guide: [`docs/en/INSTALLATION-MASTER-GUIDE.md`](../../docs/en/INSTALLATION-MASTER-GUIDE.md) · Credentials: [`ACCESS.example.md`](../../ACCESS.example.md)

## 1) Intro

Current lab stack: **Thanos Sidecar + Query** on the Prometheus TSDB. **MinIO / store / compact are not in compose**; optional LTS object-store is separate.



## 2) Prerequisites

| Resource | Lab value |
| --- | --- |
| RAM | sidecar 384M + query 512M |
| Ports | Query `29091`; Sidecar gRPC `29094`; Sidecar HTTP `29095` |
| Network | `molab_prometheus_net` |
| Volume | external `molab_prometheus_data` |
| Dependency | prometheus/ first |

## 3) Pinned images

| Service | Image |
| --- | --- |
| thanos | quay.io/thanos/thanos:v0.36.1 |

## 4) `.env`

```powershell
cd thanos
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| THANOS_QUERY_PORT | 29091 |
| THANOS_SIDECAR_GRPC_PORT | 29094 |
| THANOS_SIDECAR_HTTP_PORT | 29095 |
| PROMETHEUS_NETWORK | molab_prometheus_net |
| DEMO_NETWORK | molab_demo_net |

## 5) Start / Stop / Health

```text
start.ps1 / health-check.ps1 / stop.ps1
```

```powershell
cd ..\shared-demo-app
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 }

cd ..\thanos
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
```

## 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Thanos Query | http://127.0.0.1:29091 | — | no auth |
| Sidecar HTTP | http://127.0.0.1:29095 | — | no auth |
| Sidecar gRPC | 127.0.0.1:29094 | — | — |

## 7) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:29091/-/healthy -UseBasicParsing
Invoke-WebRequest http://127.0.0.1:29091/-/ready -UseBasicParsing
Invoke-WebRequest http://127.0.0.1:29091/api/v1/stores -UseBasicParsing
```

## 8) Troubleshooting

| Issue | Fix |
| --- | --- |
| Prometheus network/volume missing | Start prometheus first |
| Query without store | Sidecar health and link to molab-prometheus:9090 |

## 9) Backup

No script — use prometheus/scripts/backup.ps1 (same TSDB)

## 10) Definition of Done

- [ ] Query healthy/ready
- [ ] stores includes sidecar
- [ ] metric query succeeds

**Lab-only credentials** — change passwords before any non-lab use.
