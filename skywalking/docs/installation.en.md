# Install skywalking — MOLAB Lab (English)

> Persian twin: [`installation.md`](./installation.md) · Master guide: [`docs/en/INSTALLATION-MASTER-GUIDE.md`](../../docs/en/INSTALLATION-MASTER-GUIDE.md) · Credentials: [`ACCESS.example.md`](../../ACCESS.example.md)

## 1) Intro

Apache SkyWalking APM: OAP server + UI for service topology and traces (agent instrumentation is separate).



## 2) Prerequisites

| Resource | Lab value |
| --- | --- |
| RAM | ~1–1.5 GB |
| Ports | UI `28091`; OAP HTTP `28090`; OAP gRPC `28180` |
| Network | `molab_demo_net` |

## 3) Pinned images

| Service | Image |
| --- | --- |
| oap | apache/skywalking-oap-server:10.1.0 |
| ui | apache/skywalking-ui:10.1.0 |

## 4) `.env`

```powershell
cd skywalking
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| SKYWALKING_UI_PORT | 28091 |
| SKYWALKING_OAP_HTTP_PORT | 28090 |
| SKYWALKING_OAP_GRPC_PORT | 28180 |
| DEMO_NETWORK | molab_demo_net |

## 5) Start / Stop / Health

```text
`docker compose up -d`
```

```powershell
cd ..\shared-demo-app
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 }

cd ..\skywalking
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
```

## 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| SkyWalking UI | http://127.0.0.1:28091 | — | no auth |
| OAP HTTP/gRPC | 127.0.0.1:28090 / 28180 | — | — |

## 7) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:28091 -UseBasicParsing
```

## 8) Troubleshooting

| Issue | Fix |
| --- | --- |
| Empty topology | Instrument an app with SkyWalking agent pointing at OAP gRPC 28180 |
| OAP not healthy | Check OAP logs and free RAM |

## 9) Backup

Config/state per compose volumes

## 10) Definition of Done

- [ ] UI loads
- [ ] OAP healthcheck passes
- [ ] Instrumented service appears after agent traffic

**Lab-only credentials** — change passwords before any non-lab use.
