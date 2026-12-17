# معماری PRTG و چرا Docker نیست

## PRTG چیست؟

**PRTG Network Monitor** (Paessler) پلتفرم تجاری مانیتورینگ زیرساخت است که روی **هسته ویندوز** (Windows Service) اجرا می‌شود و با مفهوم **سنسور** (Sensor) هر متریک/بررسی را اندازه می‌گیرد.

## اجزای معماری رسمی

```text
┌─────────────────────────────────────────────┐
│  Windows Server / Windows 10/11 (64-bit)    │
│  ┌─────────────┐    ┌─────────────────────┐ │
│  │ PRTG Core   │◄──►│ Probe (اختیاری/راه دور)│
│  │ Web UI :443/80│  │ سنسورهای SNMP/HTTP/… │ │
│  └──────┬──────┘    └─────────────────────┘ │
│         │ SQL (SQLite/PostgreSQL enterprise) │
│         ▼                                   │
│   سنسورها روی Device / Group               │
└─────────────────────────────────────────────┘
```

- **Core Server**: موتور polling، قوانین، هشدار، وب‌سرور
- **Probe**: برای شبکه‌های جدا یا بار (در نسخه‌های بزرگ)
- **Sensor**: کوچک‌ترین واحد (مثلاً Ping، HTTP، Windows CPU)
- **Maps**: نمایش توپولوژی
- **Notifications**: ایمیل، SMS، webhook

## چرا Linux Docker پشتیبانی نشده است؟

1. **وابستگی به سرویس‌های ویندوز** — WMI، Performance Counters، برخی سنسورهای AD
2. **لایسنس و نصب** — installer مبتنی بر Windows، به‌روزرسانی با Setup رسمی
3. **Probe مبتنی بر ویندوز** — Remote Probe رسمی برای Linux به‌عنوان جایگزین Core نیست
4. **پشتیبانی Paessler** — مستندات رسمی مسیر Docker/Linux برای Production ندارد

## جایگزین در این Lab

- **Zabbix** (`zabbix/`) — Docker-friendly، شبیه all-in-one
- **Prometheus + Grafana** — متن‌باز، cloud-native
- **PRTG** — فقط روی **VM ویندوز** یا نصب بومی همین Host ویندوز شما

## اتصال به Demo App

پس از نصب PRTG روی Windows:

- HTTP Advanced Sensor → `http://127.0.0.1:28081/health`
- HTTP → `http://127.0.0.1:28000/docs`