# Install dozzle — MOLAB Lab (English)

> Persian twin: [`installation.md`](./installation.md) · Master guide: [`docs/en/INSTALLATION-MASTER-GUIDE.md`](../../docs/en/INSTALLATION-MASTER-GUIDE.md) · Credentials: [`ACCESS.example.md`](../../ACCESS.example.md)

## 1) Intro

Lightweight live Docker log UI filtered to `molab-*` containers for lab debugging.



## 2) Prerequisites

| Resource | Lab value |
| --- | --- |
| RAM | ~64–128M |
| Host port | `28089` |
| Network | `molab_demo_net` |
| Other | Docker socket access |

## 3) Pinned images

| Service | Image |
| --- | --- |
| dozzle | amir20/dozzle:v8.12.4 |

## 4) `.env`

```powershell
cd dozzle
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| DOZZLE_PORT | 28089 |
| DEMO_NETWORK | molab_demo_net |

## 5) Start / Stop / Health

```text
`docker compose up -d`
```

```powershell
cd ..\shared-demo-app
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 }

cd ..\dozzle
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
```

## 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Dozzle | http://127.0.0.1:28089 | — | no auth (lab) |

## 7) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:28089 -UseBasicParsing
```

## 8) Troubleshooting

| Issue | Fix |
| --- | --- |
| No containers listed | Start molab-* stacks; check DOZZLE filter and socket mount |
| Permission denied on socket | Docker Desktop file sharing / socket settings |

## 9) Backup

Stateless UI — no data backup required

## 10) Definition of Done

- [ ] UI loads
- [ ] At least one `molab-*` container log stream visible

**Lab-only credentials** — change passwords before any non-lab use.
