# آزمایش و اعتبارسنجی Zabbix

## سناریوهای اجراشده

| سناریو | نتیجه | جزئیات واقعی |
|---|---|---|
| UI Availability | PASS | HTTP 200 روی `http://127.0.0.1:28080` |
| Agent Connectivity | PASS | `agent.ping = 1` |
| API Latency | PASS | `/api/v1/slow` حدود ۶۵۰ms |
| HTTP Error | PASS | `/api/v1/error` → 500 |
| CPU Load | PASS | `/api/v1/cpu-burn` |
| Database Load | PASS | ۲۰ event از طریق API |
| Container Restart | PASS | `molab-demo-worker` پس از restart = running |
| Alert Test | PASS | با stop کردن `molab-zabbix-agent-demo` مشکل `Linux: Zabbix agent is not available (for 3m)` ثبت شد |
| Service Down (nginx) | SKIPPED | مخرب برای محیط شلوغ؛ روش در زیر |
| Network Failure | SKIPPED | `docker network disconnect` اختیاری |
| Memory/Disk stress | LIMITED | Itemهای Agent موجود؛ stress پرریسک روی Host مشترک |

خروجی ماشین‌خوان: `reports/test-results.json`

## تست دستی Alert (اجرا شد)
```powershell
docker stop molab-zabbix-agent-demo
# صبر ۳–۵ دقیقه تا Trigger Agent unavailable
# Monitoring → Problems
docker start molab-zabbix-agent-demo
```

## تست اختیاری Service Down
```powershell
docker stop molab-demo-nginx
# Web scenario باید Fail شود
docker start molab-demo-nginx
```

## بررسی صحت داده
- Dashboard: Host availability = 3 Available
- CPU utilization روی Global view نمایش داده شد (~۱۹٪ برای Zabbix server)
- Map `MOLAB Overview`: هر ۳ Host = OK
