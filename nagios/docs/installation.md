# نصب و راه‌اندازی Nagios

## پیش‌نیازها
- Docker + Compose، شبکه `molab_demo_net`، پورت `28087`، حدود ۵۱۲–۷۶۸MB RAM

## Image
`jasonrivers/nagios:4.4.14`

## اجرا
```powershell
cd shared-demo-app; .\scripts\start.ps1
cd ..\nagios
Copy-Item .env.example .env
.\scripts\start.ps1
.\scripts\health-check.ps1
```

## پورت و ورود
- UI: http://127.0.0.1:28087/nagios/
- کاربر: `nagiosadmin` / رمز از `.env` (`Molab_Nagios_9x!Qp72`)

## اهداف
- `molab-demo-nginx` HTTP `/health`
- `molab-demo-api` HTTP `/health:8000`
- `host.docker.internal:28081` fallback

شبکه: `molab_nagios_net` + external `molab_demo_net`
