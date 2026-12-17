# Uptime Kuma (MOLAB)

وضعیت: **Ready** — synthetic monitoring برای Demo.

| مورد | مقدار |
|---|---|
| UI | http://127.0.0.1:23001 |
| Image | `louislam/uptime-kuma:1.23.16` |
| ورود | `UPTIME_KUMA_ADMIN_*` در `.env` |
| Bootstrap | `.\scripts\bootstrap-kuma.ps1` (Socket.IO via `uptime-kuma-api`) |

مستندات: [`docs/installation.md`](docs/installation.md)