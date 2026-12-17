# Install zipkin — MOLAB Lab (English)

> Persian twin: [`installation.md`](./installation.md) · Master guide: [`docs/en/INSTALLATION-MASTER-GUIDE.md`](../../docs/en/INSTALLATION-MASTER-GUIDE.md) · Credentials: [`ACCESS.example.md`](../../ACCESS.example.md)

## 1) Intro

Lightweight tracing backend with UI; internal span-gen via curl for demo data. Storage: `mem`.



## 2) Prerequisites

| Resource | Lab value |
| --- | --- |
| RAM | limit 384M (+64M span-gen) |
| Port | `9411` |
| Network | `molab_demo_net` |

## 3) Pinned images

| Service | Image |
| --- | --- |
| zipkin | openzipkin/zipkin:3.4.3 |
| zipkin-span-gen | curlimages/curl:8.11.1 |

## 4) `.env`

```powershell
cd zipkin
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| ZIPKIN_HTTP_PORT | 9411 |
| DEMO_NETWORK | molab_demo_net |
| COMPOSE_PROJECT_NAME | molab-zipkin |

## 5) Start / Stop / Health

```text
start.ps1 / health-check.ps1 / send-demo-trace.ps1 / stop.ps1 (no dedicated backup.ps1)
```

```powershell
cd ..\shared-demo-app
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 }

cd ..\zipkin
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
```

## 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Zipkin | http://127.0.0.1:9411 | — | no auth |

## 7) Smoke test

```powershell
Invoke-RestMethod http://127.0.0.1:9411/health
.\scripts\send-demo-trace.ps1
```

## 8) Troubleshooting

| Issue | Fix |
| --- | --- |
| Empty traces | Run send-demo-trace.ps1 or wait for span-gen |
| Port 9411 busy | Free the conflicting process |

## 9) Backup

None (mem). Copy configs if needed.

## 10) Definition of Done

- [ ] `/health` → OK
- [ ] `molab-demo` (or similar) visible in UI

**Lab-only credentials** — change passwords before any non-lab use.
