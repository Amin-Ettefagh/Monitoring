# Install opentelemetry — MOLAB Lab (English)

> Persian twin: [`installation.md`](./installation.md) · Master guide: [`docs/en/INSTALLATION-MASTER-GUIDE.md`](../../docs/en/INSTALLATION-MASTER-GUIDE.md) · Credentials: [`ACCESS.example.md`](../../ACCESS.example.md)

## 1) Intro

OpenTelemetry Collector Contrib: receives OTLP on host and exports to sinks (including Jaeger) per `configs/application/otel-collector.yaml`.

> App endpoint example: `OTEL_EXPORTER_OTLP_ENDPOINT=http://127.0.0.1:24417`

## 2) Prerequisites

| Resource | Lab value |
| --- | --- |
| RAM | limit 384M |
| Host ports | `24417`, `24418`, `28889` |
| Networks | `molab_demo_net`, **`molab_jaeger_net`** (Jaeger must be running) |

## 3) Pinned images

| Service | Image |
| --- | --- |
| otel-collector | otel/opentelemetry-collector-contrib:0.114.0 |

## 4) `.env`

```powershell
cd opentelemetry
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| COMPOSE_PROJECT_NAME | molab-otel |
| DEMO_NETWORK | molab_demo_net |
| Host OTLP ports | pinned in compose: 24417 / 24418 |

## 5) Start / Stop / Health

```text
start.ps1 / health-check.ps1 / stop.ps1
```

```powershell
cd ..\shared-demo-app
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 }

cd ..\opentelemetry
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
```

## 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| OTLP gRPC | 127.0.0.1:24417 | — | no auth |
| OTLP HTTP | 127.0.0.1:24418 | — | no auth |
| Collector metrics | 127.0.0.1:28889 | — | — |

## 7) Smoke test

```powershell
docker compose ps
docker logs molab-otel-collector --tail 30
```

## 8) Troubleshooting

| Issue | Fix |
| --- | --- |
| Restart loop | Start Jaeger first; check otel-collector.yaml exporter endpoint |
| molab_jaeger_net not found | Bring up jaeger stack |

## 9) Backup

No script; config is in git; no dedicated data volume

## 10) Definition of Done

- [ ] Container stably Running
- [ ] Test span via Collector visible in Jaeger

**Lab-only credentials** — change passwords before any non-lab use.
