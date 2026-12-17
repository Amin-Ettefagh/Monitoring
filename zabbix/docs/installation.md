# نصب و راه‌اندازی Zabbix

## ۱) معرفی

مانیتورینگ زیرساخت: Server + Web + PostgreSQL + دو Agent2 (Host lab و کنار Demo).

## ۲) پیش‌نیازها

| منبع | مقدار |
|---|---|
| RAM | ~2 GB |
| پورت‌ها | `28080`, `28051` |
| شبکه | `molab_demo_net` (اجباری) |

## ۳) Imageهای پین‌شده

| Image | Tag |
|---|---|
| zabbix-server-pgsql | `alpine-7.0.9` |
| zabbix-web-nginx-pgsql | `alpine-7.0.9` |
| zabbix-agent2 | `alpine-7.0.9` |
| postgres | `16.6-alpine` |

## ۴) `.env`

```powershell
cd zabbix
Copy-Item .env.example .env
```

| متغیر | نقش |
|---|---|
| `POSTGRES_PASSWORD` | رمز DB |
| `ZABBIX_WEB_PORT` / `SERVER_PORT` | `28080` / `28051` |
| `ZABBIX_ADMIN_USER` / `PASSWORD` | `Admin` / `Molab_Secure_9x!Qp72` |
| `PHP_TZ` | `Asia/Tehran` |
| `DEMO_NETWORK` | `molab_demo_net` |

## ۵) Start / Stop / Health

```powershell
cd ..\shared-demo-app
.\scripts\start.ps1

cd ..\zabbix
.\scripts\start.ps1
.\scripts\bootstrap-zabbix.ps1 -NewPassword "Molab_Secure_9x!Qp72"
.\scripts\health-check.ps1
.\scripts\stop.ps1
```

## ۶) URL و Credential

| آدرس | کاربر | رمز |
|---|---|---|
| http://127.0.0.1:28080 | `Admin` | `Molab_Secure_9x!Qp72` |

[`ACCESS.md`](../../ACCESS.md)

## ۷) Smoke test

```powershell
Invoke-WebRequest http://127.0.0.1:28080/ -UseBasicParsing
docker exec molab-zabbix-agent zabbix_agent2 -t agent.ping
```

## ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| `molab_demo_net not found` | Demo را start کنید |
| Web دیر بالا می‌آید | start_period؛ لاگ server/web |

## ۹) Backup

```powershell
.\scripts\backup.ps1
```

## ۱۰) DoD

- [ ] UI login موفق
- [ ] agents `agent.ping = 1`
- [ ] Host/Item Demo (پس از bootstrap) داده دارد

[`INSTALLATION-MASTER-GUIDE.md`](../../INSTALLATION-MASTER-GUIDE.md)
