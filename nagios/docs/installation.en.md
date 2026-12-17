# Install nagios — MOLAB Lab (English)

> Persian twin: [`installation.md`](./installation.md) · Master guide: [`docs/en/INSTALLATION-MASTER-GUIDE.md`](../../docs/en/INSTALLATION-MASTER-GUIDE.md) · Credentials: [`ACCESS.example.md`](../../ACCESS.example.md)

## 1) Intro

Nagios Core in Docker for classic host/service monitoring; Demo config under `configs/conf.d`, state in volume `molab_nagios_var`.



## 2) Prerequisites

| Resource | Lab value |
| --- | --- |
| RAM | limit 768M |
| Port | `28087` |
| Network | `molab_demo_net` (external) |
| Dependency | shared-demo-app first |

## 3) Pinned images

| Service | Image |
| --- | --- |
| nagios | jasonrivers/nagios:4.4.14 |

## 4) `.env`

```powershell
cd nagios
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| NAGIOS_PORT | 28087 |
| NAGIOSADMIN_USER | nagiosadmin |
| NAGIOSADMIN_PASS | Molab_Nagios_9x!Qp72 |
| NAGIOS_TIMEZONE | Asia/Tehran |
| DEMO_NETWORK | molab_demo_net |

## 5) Start / Stop / Health

```text
start.ps1 / health-check.ps1 / stop.ps1
```

```powershell
cd ..\shared-demo-app
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 }

cd ..\nagios
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
```

## 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Nagios | http://127.0.0.1:28087/nagios/ | nagiosadmin | Molab_Nagios_9x!Qp72 |

## 7) Smoke test

```powershell
$user = "nagiosadmin"; $pass = "Molab_Nagios_9x!Qp72"
$b64 = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("${user}:${pass}"))
Invoke-WebRequest "http://127.0.0.1:28087/nagios/" -Headers @{ Authorization = "Basic $b64" } -UseBasicParsing
```

## 8) Troubleshooting

| Issue | Fix |
| --- | --- |
| molab_demo_net not found | Start Demo first |
| 401 | Basic Auth with .env values |

## 9) Backup

No script — copy configs/ and volume molab_nagios_var

## 10) Definition of Done

- [ ] UI login succeeds
- [ ] healthcheck healthy
- [ ] Demo services visible in Nagios

**Lab-only credentials** — change passwords before any non-lab use.
