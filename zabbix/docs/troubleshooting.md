# عیب‌یابی Zabbix (تجربه واقعی Lab)

## ۱) Host not found در لاگ Server
**علائم:** `cannot send list of active checks ... host [molab-zabbix-agent] not found`  
**علت:** Agent قبل از ایجاد Host در UI/API بالا آمده.  
**راه‌حل:** اجرای `scripts/bootstrap-zabbix.ps1` یا ساخت Host هم‌نام با `Hostname` Agent.

## ۲) Zabbix server agent روی 127.0.0.1 در دسترس نیست
**علائم:** Interface Unavailable روی Host پیش‌فرض `Zabbix server`  
**علت:** داخل container سرور Agent روی localhost نیست.  
**راه‌حل Lab:** Interface به DNS `molab-zabbix-agent` تغییر داده شد.

## ۳) تغییر رمز Admin شکست می‌خورد
**علائم:** `must not contain user's name, surname or username`  
**علت:** سیاست رمز Zabbix 7  
**راه‌حل:** رمزی بدون زیررشته `Admin`/`Zabbix`؛ همراه `current_passwd`.

## ۴) حساب موقتاً قفل می‌شود
**راه‌حل:**
```powershell
docker exec molab-zabbix-postgres psql -U zabbix -d zabbix `
  -c "UPDATE users SET attempt_failed=0, attempt_clock=0 WHERE username='Admin';"
```

## ۵) شبکه demo پیدا نمی‌شود
Compose به `external: molab_demo_net` وابسته است. اول Demo را start کنید.

## ۶) loadgen با خطای `set: illegal option`
علت CRLF در Windows. فایل `scripts/loadgen.sh` باید LF باشد (`_fix_loadgen.py`).

## دستورهای تشخیص
```powershell
docker compose ps
docker logs molab-zabbix-server --tail 100
docker exec molab-zabbix-agent zabbix_agent2 -t agent.ping
curl http://127.0.0.1:28080/
```

## نکات امنیتی
- UI فقط روی `127.0.0.1` bind شده
- رمزها در `.env` (gitignore)
- در اسکرین‌شات‌ها رمز plaintext نمایش داده نشود
