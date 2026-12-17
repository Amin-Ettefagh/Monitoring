# معماری Nagios در آزمایشگاه MOLAB

## ۱. معرفی

**Nagios Core** موتور کلاسیک مانیتورینگ Availability است: Host/Service، وضعیت OK/WARNING/CRITICAL، اعلان و تاریخچه رویداد.

### نقش در MOLAB
- مکمل **Zabbix** (UI مدرن‌تر) و **Prometheus** (متریک‌های pull)
- تمرکز این Lab روی **HTTP check** برای `molab-demo-nginx`

### تفاوت با ابزارهای مشابه
| در برابر | تفاوت |
|---|---|
| Zabbix | Nagios سبک‌تر، مدل Host/Service کلاسیک، Template دستی‌تر |
| Prometheus | Nagios رویدادمحور و check command است نه TSDB زمانی |
| Uptime Kuma | Nagios عمیق‌تر برای dependency و escalation |

---

## ۲. معماری این Lab

```text
  مرورگر (127.0.0.1:28086)
           │
           ▼
   ┌───────────────────┐
   │   molab-nagios    │  Apache + Nagios 4.4.14 (jasonrivers)
   │   UI: /nagios/    │
   └─────────┬─────────┘
             │ check_http
             │ molab_demo_net (external)
             ▼
   ┌───────────────────┐
   │ molab-demo-nginx  │  /health
   └───────────────────┘
```

### اجزا
| جزء | توضیح |
|---|---|
| Image | `jasonrivers/nagios:4.4.14` (digest-pinned) |
| تنظیمات سفارشی | `configs/conf.d/molab-demo.cfg` → `/opt/nagios/etc/conf.d` |
| شبکه | فقط `molab_demo_net` |

### جریان داده
1. Nagios طبق schedule سرویس `HTTP /health` را با `check_http` اجرا می‌کند.
2. نتیجه در UI، CGI و لاگ `/opt/nagios/var/nagios.log` ثبت می‌شود.
3. Host check نیز با همان `check_http` روی `/health` انجام می‌شود (به‌جای ping).

---

## ۳. تصمیم‌های طراحی

- **بدون NRPE جدا:** فقط سرویس‌های Demo روی شبکه Docker مشترک.
- **Timezone:** `Asia/Tehran` از `.env`.
- **رمز UI:** از متغیر `NAGIOSADMIN_PASS` در entrypoint ایمیج تنظیم می‌شود.