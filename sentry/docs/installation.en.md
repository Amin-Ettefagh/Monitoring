# Install sentry (GlitchTip — Sentry-compatible) — MOLAB Lab (English)

> Persian twin: [`installation.md`](./installation.md) · Master guide: [`docs/en/INSTALLATION-MASTER-GUIDE.md`](../../docs/en/INSTALLATION-MASTER-GUIDE.md) · Credentials: [`ACCESS.example.md`](../../ACCESS.example.md)

## 1) Intro

The `sentry/` folder runs **GlitchTip** (`glitchtip/glitchtip:v4.2.2`), not official Sentry self-hosted. Official Sentry needs Kafka + ClickHouse + Snuba + Relay + many workers. GlitchTip accepts **Sentry SDK / DSN** workflows with a light Postgres + Redis + web + worker footprint.

> Always document this folder as GlitchTip (Sentry-compatible) in both languages.

## 2) Prerequisites

| Resource | Lab value |
| --- | --- |
| RAM | ~1–1.5 GB |
| Host port | `28088` |
| Network | `molab_demo_net` |

## 3) Pinned images

| Service | Image |
| --- | --- |
| postgres | postgres:16.6-alpine |
| redis | redis:7.4.2-alpine |
| glitchtip web/worker | glitchtip/glitchtip:v4.2.2 |

## 4) `.env`

```powershell
cd sentry
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| SENTRY_UI_PORT | 28088 |
| POSTGRES_PASSWORD | Molab_Sentry_Pg_9x!Qp72 |
| SECRET_KEY | change-me-molab-sentry-secret-key-32chars |
| DEMO_NETWORK | molab_demo_net |

## 5) Start / Stop / Health

```text
scripts/start.ps1 or `docker compose up -d`
```

```powershell
cd ..\shared-demo-app
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 }

cd ..\sentry
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
```

## 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| GlitchTip UI | http://127.0.0.1:28088 | first UI signup | open registration |

## 7) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:28088/api/0/ -UseBasicParsing
```

## 8) Troubleshooting

| Issue | Fix |
| --- | --- |
| API not ready | Wait for migrations; check web/worker logs |
| DSN rejected | Create org/project in UI after signup; use GlitchTip DSN with Sentry SDK |

## 9) Backup

Volumes for GlitchTip Postgres/Redis (compose project volumes)

## 10) Definition of Done

- [ ] `/api/0/` responds
- [ ] Signup + project + DSN created
- [ ] Controlled lab exception appears as an issue

**Lab-only credentials** — change passwords before any non-lab use.
