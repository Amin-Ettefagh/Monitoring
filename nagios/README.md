# Nagios Core — MOLAB Lab

| مورد | مقدار |
|---|---|
| UI | http://127.0.0.1:28087/nagios/ |
| Image | `jasonrivers/nagios:4.4.14` |
| شبکه | `molab_demo_net` |
| Login | `nagiosadmin` / `Molab_Nagios_9x!Qp72` |

```powershell
Copy-Item .env.example .env
.\scripts\start.ps1
.\scripts\health-check.ps1
```

مستندات: [`docs/installation.md`](./docs/installation.md) · [`../INSTALLATION-MASTER-GUIDE.md`](../INSTALLATION-MASTER-GUIDE.md) · [`../ACCESS.md`](../ACCESS.md)
