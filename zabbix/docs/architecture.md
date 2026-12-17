# معماری Zabbix در آزمایشگاه MOLAB

## ۱. معرفی

**Zabbix** یک پلتفرم متن‌باز مانیتورینگ زیرساخت و اپلیکیشن است که Metrics، Availability، Trigger و Alert را در یک سیستم یکپارچه ارائه می‌دهد.

### چه مشکلی را حل می‌کند؟
- دید متمرکز به سلامت Host/Service
- تشخیص قطعی و آستانه‌های عملکردی
- هشدار و تاریخچه Problems

### تفاوت با ابزارهای مشابه
| در برابر | تفاوت کلیدی |
|---|---|
| Prometheus | Pull/PromQL و exporter-centric نیست؛ Agent + Templates + UI کامل دارد |
| Nagios | مدرن‌تر، History/Dashboard قوی‌تر، Template اکوسیستم غنی‌تر |
| PRTG | متن‌باز و Docker-friendly؛ PRTG لایسنس/ویندوزمحور است |

### مزایا
- UI کامل بدون Grafana اجباری
- Template آماده (Linux/Windows/DB/Network)
- Trigger و Action داخلی
- Proxy برای شبکه‌های جدا

### محدودیت‌ها
- مانیتورینگ Container بومی محدود (نیاز Docker plugin)
- Logs در سطح `log[]` است نه Log Analytics کامل
- APM/Tracing توزیع‌شده بومی ندارد

---

## ۲. معماری این Lab

```text
                    ┌──────────────────────┐
                    │  molab-zabbix-web    │  :28080 → UI/API
                    │  nginx + PHP         │
                    └──────────┬───────────┘
                               │ DB
                    ┌──────────▼───────────┐
                    │ molab-zabbix-postgres│  volume: molab_zabbix_pg
                    └──────────▲───────────┘
                               │
                    ┌──────────┴───────────┐
   :28051 ←─────────│ molab-zabbix-server  │───────┐
                    └──────────┬───────────┘       │
                               │ poll 10050        │
              ┌────────────────┼────────────────┐  │
              ▼                ▼                ▼  │
     zabbix-agent     zabbix-agent-demo   (demo net)│
     (self metrics)   (near demo-app)              │
              │                │                    │
              └──────── molab_demo_net ─────────────┘
                         │
              demo-api / nginx / postgres / redis / rabbitmq
```

### جریان داده
1. Agent2 متریک سیستم را جمع می‌کند.
2. Server به‌صورت Passive (یا Active از Agent) داده می‌گیرد.
3. داده در PostgreSQL ذخیره می‌شود.
4. Trigger روی Itemها ارزیابی می‌شود.
5. Problem در UI ظاهر می‌شود؛ Action می‌تواند Notification بفرستد.
6. Dashboard/Map/Graph از History می‌خوانند.

### اجزای اصلی نسخه Lab
| جزء | نسخه Image |
|---|---|
| Server / Web / Agent2 | `alpine-7.0.9` |
| PostgreSQL | `16.6-alpine` |

### شبکه‌ها
- `molab_zabbix_net` — داخلی Zabbix
- `molab_demo_net` (external) — اتصال به Demo App

### Alerting
- Triggerهای Template `Linux by Zabbix agent`
- Action پیش‌فرض: `Report problems to Zabbix administrators` (فعال شد)
- Web Scenario: `Demo API Health` روی `http://molab-demo-nginx/health`
