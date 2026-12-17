# Install prtg — MOLAB Lab (English)

> Persian twin: [`installation.md`](./installation.md) · Master guide: [`docs/en/INSTALLATION-MASTER-GUIDE.md`](../../docs/en/INSTALLATION-MASTER-GUIDE.md) · Credentials: [`ACCESS.example.md`](../../ACCESS.example.md)

## 1) Intro

PRTG Network Monitor — **no official Docker image**; Windows/VM install path. Lab status: `UNSUPPORTED_DOCKER`.

> Discovery target for lab: HTTP `http://127.0.0.1:28081` — do not auto-discover the whole LAN.

## 2) Prerequisites

| Resource | Lab value |
| --- | --- |
| VM RAM | 4 GB (preferably separate from Docker Desktop) |
| CPU | 2 cores |
| Disk | 20 GB |
| OS | Windows Server 2019+ or Windows 10/11 64-bit |

## 3) Pinned images

No official Docker image for this path.

## 4) `.env`

| Variable | Default / role |
| --- | --- |
| PRTG_HOSTNAME | prtg.lab.local |
| PRTG_WEB_PORT | 8080 |
| PRTG_TRIAL_EDITION | prtg100 |

## 5) Start / Stop / Health

```text
Windows installer / services.msc (no docker compose)
```

## 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| PRTG UI | https://localhost (or setup port) | prtgadmin | set during setup |

## 7) Smoke test

```powershell
Service Running; HTTP sensor to Demo Nginx green
```

## 8) Troubleshooting

| Issue | Fix |
| --- | --- |
| RAM conflict with Docker | Use a separate VM |
| License | PRTG 100 = max 100 sensors |

## 9) Backup

Built-in PRTG backup / VM snapshot

## 10) Definition of Done

- [ ] PRTG Core Running
- [ ] HTTP sensor to Demo green
- [ ] No full-LAN auto-discovery

**Lab-only credentials** — change passwords before any non-lab use.
