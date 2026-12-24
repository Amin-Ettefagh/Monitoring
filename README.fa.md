# MOLAB — Monitoring & Observability Lab

> آزمایشگاه عملی پایش زیرساخت، متریک، لاگ، ردیابی توزیع‌شده، APM و مدیریت خطا با Docker Desktop

![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?logo=docker&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Windows%20%2F%20Docker%20Desktop-0078D4)
![PowerShell](https://img.shields.io/badge/PowerShell-Automation-5391FE)
![Purpose](https://img.shields.io/badge/Purpose-Learning%20%26%20Lab-13A89E)

MOLAB یک محیط آموزشی و آزمایشگاهی ماژولار برای پیاده‌سازی، تست و مقایسه ابزارهای Monitoring و Observability است. همه ابزارها حول یک برنامه نمونه مشترک سازمان‌دهی شده‌اند تا بتوان متریک‌ها، لاگ‌ها، Traceها، سلامت زیرساخت و رفتار برنامه را در یک سناریوی قابل تکرار بررسی کرد.

این مخزن با هدف یادگیری عملی DevOps، SRE، Infrastructure Monitoring و Observability طراحی شده است؛ **برای استقرار Production بدون سخت‌سازی مستقل مناسب نیست.**

**وضعیت مستند پروژه:** 2026-12-17 · **۲۴ عنوان پوشه/سناریو** شامل Shared Demo، ۲۲ عنوان ابزار/پشته Docker و مسیر Windows برای PRTG. عدد تعداد پوشه‌ها با تعداد Containerها و اجزای داخلی یکسان نیست.

**مخزن GitHub:** [https://github.com/Amin-Ettefagh/Monitoring](https://github.com/Amin-Ettefagh/Monitoring)  
**نسخه انگلیسی (پیش‌فرض GitHub):** [`README.md`](./README.md)

## Contents

- [شروع سریع](#quick-start)
- [پیش‌نیازها و بررسی محیط](#requirements)
- [معماری و جریان داده](#architecture)
- [ساختار مخزن](#repository-structure)
- [کاتالوگ ابزارها و پورت‌ها](#tool-catalog)
- [راه‌اندازی مرحله‌ای](#installation)
- [نصب و آموزش هر ابزار](#tool-guides)
- [سناریوهای عملی و PromQL](#hands-on)
- [توقف، Backup و Restore](#operations)
- [عیب‌یابی](#troubleshooting)
- [امنیت و انتشار در GitHub](#security)
- [مقایسه، وضعیت و محدودیت‌ها](#project-status)
- [مستندات و مشارکت](#documentation)

---

## Quick Start

اگر Docker Desktop آماده است، برای شروع فقط Demo، Prometheus و Grafana را بالا بیاورید. در PowerShell وارد ریشه مخزن شوید:

```powershell
git clone https://github.com/Amin-Ettefagh/Monitoring.git
Set-Location Monitoring

docker version
docker compose version
docker info
```

برای اجرای تکرارپذیر و بدون بازنویسی تنظیمات موجود، این تابع را در **همان نشست PowerShell و از ریشه Monitoring** تعریف کنید:

```powershell
function Start-LabStack {
    param([Parameter(Mandatory = $true)][string]$Name)
    $path = Join-Path (Get-Location) $Name
    if (-not (Test-Path -LiteralPath $path -PathType Container)) {
        throw "Stack folder not found: $path"
    }
    Push-Location -LiteralPath $path
    try {
        if (-not (Test-Path -LiteralPath '.env') -and
            (Test-Path -LiteralPath '.env.example')) {
            Copy-Item -LiteralPath '.env.example' -Destination '.env'
            Write-Warning "Created $path\.env. Review it in your editor and initialize unique lab credentials."
            $confirm = Read-Host 'After reviewing .env, type START to launch this local stack'
            if ($confirm -cne 'START') {
                throw 'Start cancelled; review local configuration first.'
            }
        }
        if (-not (Test-Path -LiteralPath '.\scripts\start.ps1')) {
            throw 'No documented start.ps1 found; follow this stack docs/installation.md.'
        }
        & .\scripts\start.ps1
        if (-not $?) { throw "Start failed: $Name" }
        docker compose ps
        if ($LASTEXITCODE -ne 0) { throw "Compose status failed: $Name" }
    }
    finally { Pop-Location }
}

# ابتدا .env و تنظیمات هر استک را مطابق .env.example بررسی کنید.
Start-LabStack shared-demo-app

# Demo باید سالم باشد؛ در صورت شکست، ادامه ندهید.
Invoke-RestMethod http://127.0.0.1:28000/health
Invoke-RestMethod http://127.0.0.1:28081/health

Start-LabStack prometheus
Start-LabStack grafana
```

- **Demo API:** <http://127.0.0.1:28000>
- **Prometheus:** <http://127.0.0.1:29090> — بخش Targets و Expression Browser
- **Grafana:** <http://127.0.0.1:23000> — بررسی Data Source و ساخت Dashboard

در Prometheus ابتدا عبارت استاندارد `up` را اجرا کنید. اگر بعضی Exporterها هنوز اجرا نشده‌اند، DOWN بودن targetهای مربوط به آن‌ها طبیعی است. بعد از شروع استک‌های لازم، دوباره Targets را بررسی کنید.

> نمونه دستورات طبق راهنمای نصب مستند شده‌اند. پیش از اجرا محتوای فایل `.env.example`، تنظیمات و اسکریپت همان نسخه مخزن را بررسی کنید. رمزها در README تکرار نشده‌اند.

---

## Requirements

| مورد | پیش‌نیاز مستند Lab |
|---|---|
| سیستم عامل | Windows 10/11، Docker Desktop با Linux containers (WSL 2 backend در صورت تنظیم) |
| Docker Engine | 24 یا جدیدتر طبق راهنمای پروژه |
| Docker Compose | Plugin `docker compose`، نسخه 2.20 یا جدیدتر طبق راهنما |
| Shell | PowerShell؛ برخی پوشه‌ها اسکریپت Bash هم دارند |
| RAM آزاد | حداقل پیشنهادی 8GB برای Demo و چند استک متوسط |
| Disk آزاد | حداقل پیشنهادی 15GB؛ برای Image/Volumeهای سنگین فضای بیشتر لازم است |
| دسترسی | اینترنت برای دریافت Imageها از registryهای مورد استفاده؛ اجرای محلی محدود |

قبل از نصب:

```powershell
# وضعیت Docker و context
docker context show
docker version
docker compose version

# وضعیت کانتینرها، شبکه‌ها و مصرف تقریبی فضای Docker
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
docker network ls
docker system df
Get-PSDrive -PSProvider FileSystem

# بررسی وجود پورت مهم (مثلاً 28000)
Get-NetTCPConnection -LocalPort 28000 -ErrorAction SilentlyContinue
```

اگر Docker daemon پاسخ نمی‌دهد، Docker Desktop را باز کنید و منتظر آماده‌شدن Engine بمانید. مطمئن شوید context به محیط موردنظر اشاره می‌کند. در صورت تداخل پورت ابتدا مالک پورت را شناسایی کنید؛ فرایندهای پروژه‌های دیگر را بدون بررسی متوقف نکنید.

**منابع بیشتر:** [گزارش فاز صفر](./PHASE0-ENVIRONMENT-REPORT.md). اعداد سخت‌افزار و Docker در آن گزارش یک Snapshot تاریخی هستند، نه وضعیت فعلی همه سیستم‌ها. اجرای هم‌زمان ELK، SigNoz و Uptrace می‌تواند فشار قابل توجهی به حافظه وارد کند.

---

## Architecture

### Shared Demo Application

تمام ابزارها برای مقایسه و سناریوهای آموزشی یک Target مشترک دارند:

```mermaid
flowchart LR
    Loadgen[Load Generator] --> Nginx[Nginx Reverse Proxy]
    Client[HTTP Client] --> Nginx
    Nginx --> API[FastAPI]
    API --> PG[(PostgreSQL)]
    API --> Redis[(Redis)]
    API --> MQ[RabbitMQ]
    MQ --> Worker[Background Worker]
```

| سرویس | نقش |
|---|---|
| FastAPI | ارائه API نمونه و نقطه بررسی سلامت و عملکرد |
| Nginx | درگاه HTTP و Reverse Proxy |
| PostgreSQL | دیتابیس رابطه‌ای برنامه |
| Redis | کش و داده سریع |
| RabbitMQ | صف پیام |
| Worker | پردازش پس‌زمینه |
| Load Generator | ایجاد ترافیک آزمایشی |

### Observability Architecture

```mermaid
flowchart TB
    A["Targets: API / Host / Container / DB"] --> B["Agents / Exporters / SDK / Probes"]
    B --> C["Collection: Pull / Push / OTLP"]
    C --> D["Filter / Batch / Enrich / Sample"]
    D --> M["Metrics TSDB"]
    D --> L["Log Store"]
    D --> T["Trace Backend"]
    M --> G["Dashboards / Query / Rules"]
    L --> G
    T --> G
    G --> R["Alerting / Incident Response"]
```

**این نمودار معماری مرجع است، نه ادعای اتصال هم‌زمان تمام Backendها در پیاده‌سازی فعلی.** استک‌های پروژه مستقل‌اند؛ برخی رقیب و برخی مکمل یکدیگر هستند.

| سیگنال | سؤال عملیاتی | نمونه |
|---|---|---|
| Metrics | چقدر؟ | نرخ درخواست، p95، CPU، حافظه |
| Logs | چه اتفاقی افتاد؟ | Timeout، Exception، پیام خطا |
| Traces | درخواست از کجا عبور کرد؟ | زمان هر Span و وابستگی سرویس |
| Profiles | کدام بخش کد منابع مصرف می‌کند؟ | CPU/Memory profile؛ در کاتالوگ نظری، نه Backend مستقل پیاده‌شده در Lab |

در مانیتورینگ معمولاً وضعیت و آستانه‌های شناخته‌شده را بررسی می‌کنیم. Observability به تحلیل علت رفتار سیستم از روی شواهد مختلف کمک می‌کند.

### Docker Networks

| شبکه | مسئولیت |
|---|---|
| `molab_demo_net` | شبکه مشترک Demo و ابزارهای منتخب |
| `molab_prometheus_net` | اتصال ابزارهای وابسته به Prometheus طبق Compose |
| `molab_jaeger_net` | اتصال Collector و Jaeger طبق Compose |

**Host port و Container port متفاوت‌اند.** آدرس `127.0.0.1` داخل یک Container به همان Container اشاره دارد، نه میزبان ویندوز. برای اتصال داخلی از نام سرویس یا container alias مستند، پورت داخلی و شبکه مشترک استفاده کنید. برای مثال، Grafana در شبکه مشترک می‌تواند به Prometheus از طریق آدرس داخلی مستند `http://molab-prometheus:9090` متصل شود.

---

## Repository Structure

```text
Monitoring/
├── README.md                 # انگلیسی (پیش‌فرض GitHub)
├── README.fa.md              # همین راهنمای فارسی
├── ACCESS.example.md         # URL و credential نمونه Lab
├── CONTRIBUTING.md / CONTRIBUTING.fa.md
├── LICENSE
├── docs/
│   ├── en/                   # مستندات انگلیسی
│   └── fa/                   # مستندات فارسی
├── scripts/start-all.ps1
├── shared-demo-app/
├── zabbix/ nagios/ netdata/ prtg/
├── prometheus/ blackbox-exporter/ exporters/
├── grafana/ uptime-kuma/ victoriametrics/ influxdb/ thanos/
├── loki/ elastic-stack/ dozzle/
├── jaeger/ zipkin/ tempo/ opentelemetry/
├── signoz/ uptrace/ skywalking/
└── sentry/                   # GlitchTip (سازگار با Sentry SDK)
```

الگوی معمول هر استک:

```text
<tool>/
├── docker-compose.yml
├── .env.example
├── configs/
├── scripts/
├── docs/
│   ├── installation.md       # فارسی
│   └── installation.en.md    # انگلیسی
└── reports/
```

همه پوشه‌ها لزوماً مجموعه یکسانی از فایل‌ها و اسکریپت‌ها ندارند. برای نمونه PRTG مسیر Windows است؛ SigNoz و Uptrace از smoke test مستند استفاده می‌کنند و Script اختصاصی Health برای همه ابزارها وجود ندارد.

---

## Tool Catalog

همه آدرس‌های HTTP زیر برای **Host ویندوز** و اجرای محلی هستند. پورت‌های gRPC، TCP دیتابیس و ingestion الزاماً UI مرورگر نیستند. دسترسی با مقادیر `.env` و تنظیمات اولین ورود انجام می‌شود.

| دسته | ابزار / پوشه | نسخه مستند | دسترسی Host | وضعیت گزارش |
|---|---|---|---|---|
| Target | [Shared Demo](./shared-demo-app/docs/installation.md) | API/Worker 1.0.0 | [API:28000](http://127.0.0.1:28000) · [Nginx:28081](http://127.0.0.1:28081) | Complete |
| Infra | [Zabbix](./zabbix/docs/installation.md) | 7.0.9 | [28080](http://127.0.0.1:28080) · server 28051 | Complete |
| Infra | [Nagios](./nagios/docs/installation.md) | 4.4.14 | [28087/nagios/](http://127.0.0.1:28087/nagios/) | Complete |
| Infra | [Netdata](./netdata/docs/installation.md) | طبق Compose | [28199](http://127.0.0.1:28199) | Complete |
| Network | [PRTG](./prtg/docs/installation.md) | Windows / VM | طبق نصب Windows | Limited |
| Metrics | [Prometheus](./prometheus/docs/installation.md) | 2.55.1 | [29090](http://127.0.0.1:29090) | Complete |
| Synthetic | [Blackbox Exporter](./blackbox-exporter/docs/installation.md) | 0.25.0 | [29115](http://127.0.0.1:29115) | Complete |
| Export | [Postgres/Redis Exporters](./exporters/docs/installation.md) | 0.17.1 / 1.74.0-alpine | [29187/metrics](http://127.0.0.1:29187/metrics) · [29121/metrics](http://127.0.0.1:29121/metrics) | Complete |
| Visualization | [Grafana](./grafana/docs/installation.md) | 11.4.0 | [23000](http://127.0.0.1:23000) | Complete |
| Uptime | [Uptime Kuma](./uptime-kuma/docs/installation.md) | 1.23.16 | [23001](http://127.0.0.1:23001) | Complete |
| Metrics TSDB | [VictoriaMetrics](./victoriametrics/docs/installation.md) | 1.108.1 | [8428](http://127.0.0.1:8428) | Complete |
| Time Series | [InfluxDB](./influxdb/docs/installation.md) | 2.7.11 | [8086](http://127.0.0.1:8086) | Complete |
| Metrics Query | [Thanos](./thanos/docs/installation.md) | 0.36.1 | [29091](http://127.0.0.1:29091) | Complete و محدود به Sidecar/Query |
| Logs | [Loki](./loki/docs/installation.md) | 3.3.2 | [23100](http://127.0.0.1:23100) | Complete |
| Logs/Search | [Elastic Stack](./elastic-stack/docs/installation.md) | 8.15.3 | [Kibana:25601](http://127.0.0.1:25601) · [ES:29200](http://127.0.0.1:29200) | Complete |
| Live Logs | [Dozzle](./dozzle/docs/installation.md) | طبق Compose | [28089](http://127.0.0.1:28089) | Complete |
| Tracing | [Jaeger](./jaeger/docs/installation.md) | 1.62.0 | [16686](http://127.0.0.1:16686) | Complete |
| Tracing | [Zipkin](./zipkin/docs/installation.md) | 3.4.3 | [9411](http://127.0.0.1:9411) | Complete |
| Tracing | [Tempo](./tempo/docs/installation.md) | طبق Compose | [23200](http://127.0.0.1:23200) · Trace API | Complete |
| Pipeline | [OpenTelemetry Collector](./opentelemetry/docs/installation.md) | 0.114.0 | OTLP 24417/24418 · [metrics:28889](http://127.0.0.1:28889/metrics) | Complete |
| Unified APM | [SigNoz](./signoz/docs/installation.md) | 0.55.0 | [23301](http://127.0.0.1:23301) | Complete |
| APM | [Uptrace](./uptrace/docs/installation.md) | 2.0.1 | [23431](http://127.0.0.1:23431) | Complete |
| APM | [SkyWalking](./skywalking/docs/installation.md) | طبق Compose | [28091](http://127.0.0.1:28091) | Complete |
| Errors | [GlitchTip](./sentry/docs/installation.md) | طبق Compose | [28088](http://127.0.0.1:28088) | Complete؛ جایگزین Sentry رسمی |

### Additional Ports

| سرویس | پورت Host / توضیح |
|---|---|
| PostgreSQL Demo | TCP 25433 |
| Redis Demo | TCP 26379 |
| RabbitMQ Demo | AMQP 25671 · [Management 25672](http://127.0.0.1:25672) |
| Alertmanager | [29093](http://127.0.0.1:29093) |
| cAdvisor | [28082](http://127.0.0.1:28082) |
| Jaeger | OTLP gRPC 14317، HTTP 14318؛ ingest 14268 |
| Tempo | OTLP gRPC 24347، HTTP 24348 |
| OTel Collector | OTLP gRPC 24417، HTTP 24418 |
| SigNoz | OTLP gRPC 24317، HTTP 24318 |
| Uptrace | OTLP gRPC 24331 |
| SkyWalking OAP | HTTP 28090، gRPC 28180 |
| Logstash | 25044 و 25000، طبق Compose/config |
| Thanos Sidecar | gRPC 29094، HTTP 29095 |

> پورت‌ها و Tagها از نسخه مستند مخزن استخراج شده‌اند، نه آخرین نسخه منتشرشده محصولات. آخرین مقادیر را با `docker-compose.yml` و `.env.example` همان پوشه تطبیق دهید.

---

## Installation

### روش ۱: اجرای موج‌دار کل آزمایشگاه

اگر ظرفیت کافی دارید، از ریشه مخزن از اسکریپت مستند استفاده کنید:

```powershell
# ابتدا Summary تنظیمات، ظرفیت سیستم و Script را بررسی کنید.
Get-Content .\scripts\start-all.ps1
.\scripts\start-all.ps1
.\scripts\setup-demo.ps1
```

داشبورد نمونه پروژه: [MOLAB Demo Showcase](http://127.0.0.1:23000/d/molab-demo-showcase)  
لاگین نمایش برای UIها: `amin` / `154@Amin` — جزئیات در [`ACCESS.md`](./ACCESS.md).

| موج | استک‌ها |
|---|---|
| 0 | Shared Demo؛ ایجاد molab_demo_net |
| 1 | Prometheus؛ ایجاد شبکه وابسته |
| 2 | Blackbox، Exporters، Zabbix، Jaeger، Zipkin، Uptime Kuma، InfluxDB، Nagios |
| 3 | Grafana، Loki، VictoriaMetrics، Thanos |
| 4 | OpenTelemetry پس از Jaeger |
| 5 | Elastic Stack، SigNoz، Uptrace |

طبق راهنمای مادر، پنج ابزار جدید در موج‌های ۲ و ۵ نیز اضافه شده‌اند؛ جای دقیق هرکدام را از اسکریپت موجود بررسی کنید. PRTG با Docker start-all نصب نمی‌شود.

### روش ۲: اجرای مستقل هر ابزار (پیشنهادی برای یادگیری)

بعد از تعریف تابع `Start-LabStack` در Quick Start، از ریشه مخزن نام ابزار را به آن بدهید. ابتدا وابستگی‌ها را بالا بیاورید و بعد از استارت هر ابزار، Health و داده واقعی را بررسی کنید:

```powershell
Start-LabStack shared-demo-app
Start-LabStack prometheus
Start-LabStack blackbox-exporter
Start-LabStack exporters
Start-LabStack grafana
Start-LabStack uptime-kuma
```

اگر به Bash/Linux نیاز دارید، اسکریپت‌های `.sh` مستند پوشه‌هایی مانند Demo و Zabbix را بررسی کنید. پشتیبانی کامل همه استک‌ها روی توزیع‌های دیگر در گزارش تضمین نشده است.

### الگوی دستی

```powershell
Set-Location prometheus
if (-not (Test-Path .env)) {
    Copy-Item .env.example .env
}
# با Editor تنظیمات .env را قبل از استارت بررسی کنید.
.\scripts\start.ps1
.\scripts\health-check.ps1
docker compose ps
Set-Location ..
```

فایل `.env` را در Git commit نکنید؛ از بازنویسی آن در نصب مجدد اجتناب کنید. مراقبت از config و Volume هنگام تغییر Credential یک استک پایدار مهم است.

---

## Tool Guides

دستورهای `Start-LabStack` از **ریشه مخزن** اجرا می‌شوند. هرجا اسکریپت خاص به صورت `.\scripts\...` آمده است، ابتدا وارد پوشه همان ابزار شوید. Health endpoint صرفاً یک آزمون اولیه است؛ برای پذیرش عملی، **داده قابل مشاهده و معتبر** نیز لازم است.

### 1. Shared Demo App

**نقش:** بستری مشترک برای تولید ترافیک، بررسی API، دیتابیس، کش و صف.

**Imageهای مستند:** PostgreSQL 16.6-alpine، Redis 7.4.2-alpine، RabbitMQ 3.13.7-management-alpine، Nginx 1.27.3-alpine، API و Worker با Tag 1.0.0 و build محلی، Loadgen با curl 8.11.1.

```powershell
Start-LabStack shared-demo-app

Invoke-RestMethod http://127.0.0.1:28000/health
Invoke-RestMethod http://127.0.0.1:28081/health
docker network ls | Select-String 'molab_demo_net'
```

**آموزش:** درخواست‌های API/Nginx را بررسی کنید؛ سپس RabbitMQ Management را روی 25672 و اتصال PostgreSQL و Redis را با تنظیمات `.env` مشاهده کنید. برای تولید بار از Loadgen مستند پروژه استفاده کنید، نه ترافیک غیرقابل کنترل.

**پذیرش:** کانتینرها وضعیت مناسب داشته باشند، Health پاسخ بدهد و شبکه مشترک ساخته شود.

[راهنمای نصب Demo](./shared-demo-app/docs/installation.md)

### 2. Zabbix

**نقش:** Infrastructure، Network و Host Monitoring. Server داده‌ها را جمع و Triggerها را ارزیابی می‌کند؛ Web UI، PostgreSQL و Agent2 اجزای دیگر هستند.

```powershell
Start-LabStack zabbix
Invoke-WebRequest http://127.0.0.1:28080/ -UseBasicParsing
docker exec molab-zabbix-agent zabbix_agent2 -t agent.ping
```

در [Zabbix UI](http://127.0.0.1:28080) با تنظیمات محلی وارد شوید. Hostهای Lab و Demo را بررسی کنید؛ Item داده اندازه‌گیری‌شده، Template مجموعه تنظیمات قابل اشتراک و Trigger شرط رخداد است. در Latest Data بررسی کنید که Itemها داده دریافت می‌کنند. در صورت نیاز و پس از بررسی محتوای فایل، سناریوهای تست Lab را اجرا کنید:

```powershell
Push-Location zabbix
try {
    .\scripts\health-check.ps1
    # اختیاری؛ ابتدا اثر سناریو در Lab را بررسی کنید:
    # .\scripts\test-scenarios.ps1
} finally { Pop-Location }
```

**پذیرش:** UI قابل ورود، Agent ping برابر ۱ و Item مرتبط با Demo دارای داده باشد.

[راهنمای نصب Zabbix](./zabbix/docs/installation.md)

### 3. Prometheus + Alertmanager + Node Exporter + cAdvisor

**نقش:** جمع‌آوری Pull-based متریک‌ها، ذخیره در TSDB، تحلیل PromQL و ارزیابی Alert Rules. Node Exporter داده سیستم عامل و cAdvisor داده کانتینر را فراهم می‌کند؛ Alertmanager اعلان‌ها را مدیریت می‌کند.

**نسخه‌ها:** Prometheus 2.55.1، Alertmanager 0.27.0، Node Exporter 1.8.2 و cAdvisor 0.49.1. Retention پیش‌فرض مستند: 15d.

```powershell
Start-LabStack prometheus
Invoke-WebRequest http://127.0.0.1:29090/-/healthy -UseBasicParsing
Invoke-RestMethod http://127.0.0.1:29090/api/v1/targets
Invoke-WebRequest http://127.0.0.1:29093/-/healthy -UseBasicParsing
```

**آموزش:** [Prometheus Targets](http://127.0.0.1:29090/targets) را بررسی و در Expression Browser عبارت `up` را Query کنید. Sourceهای هنوز خاموش ممکن است DOWN باشند. در Rules شرایط هشدار را بررسی و در [Alertmanager](http://127.0.0.1:29093) وضعیت Alertها را ببینید. در [cAdvisor](http://127.0.0.1:28082) منابع کانتینرها را بررسی کنید.

**پذیرش:** Backend سالم، targetهای فعال scrape موفق و داده قابل Query.

[راهنمای نصب Prometheus](./prometheus/docs/installation.md)

### 4. Blackbox Exporter

**نقش:** آزمون بیرونی HTTP، TCP و ICMP؛ نتیجه به صورت متریک برای Prometheus.

```powershell
Start-LabStack blackbox-exporter
Invoke-WebRequest http://127.0.0.1:29115/metrics -UseBasicParsing

# فقط اگر module و hostname در config همین‌گونه تعریف شده‌اند:
(Invoke-WebRequest 'http://127.0.0.1:29115/probe?target=http://molab-demo-nginx&module=http_2xx' -UseBasicParsing).Content
```

**آموزش:** در خروجی `probe_success` و `probe_duration_seconds` را پیدا کنید. در Prometheus نتیجه هدف را ببینید. `up=1` به معنی پاسخ موفق scrape و `probe_success=1` به معنی عبور هدف از آزمون مشخص است؛ یکی را جای دیگری نگیرید.

**پذیرش:** Exporter قابل scrape و پروب هدف تنظیم‌شده دارای نتیجه منطقی باشد.

[راهنمای نصب Blackbox](./blackbox-exporter/docs/installation.md)

### 5. PostgreSQL & Redis Exporters

**نقش:** تبدیل آمار PostgreSQL و Redis به endpointهای متریک. وابستگی: Demo و Prometheus.

```powershell
Start-LabStack exporters
Invoke-WebRequest http://127.0.0.1:29187/metrics -UseBasicParsing
Invoke-WebRequest http://127.0.0.1:29121/metrics -UseBasicParsing
```

**آموزش:** در Prometheus Targets، Exporterهای PostgreSQL و Redis را پیدا کنید. صرف پاسخ /metrics کافی نیست؛ وضعیت اتصال به DB و وجود آمار واقعی را هم بررسی کنید. متریک‌های اتصال، حافظه، eviction، cache hit/miss و عملیات دیتابیس را مطابق نام‌های واقعی صادرشده در Grafana تحلیل کنید.

**پذیرش:** هر دو endpoint پاسخ می‌دهند و داده هدف در Prometheus قابل مشاهده است.

[راهنمای نصب Exporters](./exporters/docs/installation.md)

### 6. Grafana

**نقش:** Visualization، Dashboard، Explore و تحلیل چند Data Source؛ مخزن اصلی متریک نیست.

```powershell
Start-LabStack grafana
Invoke-RestMethod http://127.0.0.1:23000/api/health

Push-Location grafana
try { .\scripts\verify-login.ps1 }
finally { Pop-Location }
```

**آموزش:** در [Grafana](http://127.0.0.1:23000)، Data Source provision شده Prometheus را بررسی کنید. یک Dashboard بسازید، پنل جدید با Query `up` اضافه کنید و بعد پنل CPU، حافظه، request rate و p95 را با متریک واقعی تنظیم کنید. اگر Loki یا Trace Backend را فعال کرده‌اید، Data Source مربوطه را بررسی و با Explore جست‌وجو کنید.

**پذیرش:** Health دیتابیس Grafana OK، ورود موفق و Query از Data Source دارای نتیجه.

[راهنمای نصب Grafana](./grafana/docs/installation.md)

### 7. Uptime Kuma

**نقش:** Uptime Monitoring، اعلان وضعیت سرویس و Status Page.

```powershell
Start-LabStack uptime-kuma
Invoke-WebRequest http://127.0.0.1:23001 -UseBasicParsing

# در صورت نیاز و پس از بررسی تنظیمات اولیه
Push-Location uptime-kuma
try {
    # .\scripts\bootstrap-kuma.ps1
    .\scripts\health-check.ps1
} finally { Pop-Location }
```

**آموزش:** در [Uptime Kuma](http://127.0.0.1:23001) حساب محلی را در اولین ورود راه‌اندازی کنید. یک HTTP Monitor برای Demo Nginx یا API ایجاد کنید. چون خود Kuma داخل Container است، از آدرس داخلی قابل دسترس در شبکه مشترک طبق config استفاده کنید، نه localhost ویندوز. بازه Probe و روش اعلان را تعیین کرده و Status Page را مشاهده کنید.

**پذیرش:** حداقل یک Monitor روی هدف Demo نتیجه UP داشته باشد.

[راهنمای نصب Uptime Kuma](./uptime-kuma/docs/installation.md)

### 8. Loki + Promtail

**نقش:** جمع‌آوری و تحلیل لاگ کانتینرها. Promtail عامل نسخه مستند Lab و Loki مخزن لاگ است؛ Grafana رابط Query و نمایش.

```powershell
Start-LabStack loki
Invoke-WebRequest http://127.0.0.1:23100/ready -UseBasicParsing

Push-Location loki
try { .\scripts\send-query.ps1 }
finally { Pop-Location }
```

**آموزش:** در Grafana Explore، Loki را انتخاب کنید. Label Browser را باز و Labelهای واقعی کانتینر/سرویس را پیدا کنید. با LogQL رخدادهای خطا را فیلتر کنید:

```logql
{service="demo-api"} |= "ERROR"
```

این Query **نمونه آموزشی** است؛ نام Label و مقدار را با config واقعی تغییر دهید. Promtail برای نسخه مستند Lab است؛ انتخاب عامل مناسب برای نصب جدید و چرخه پشتیبانی آن را جداگانه بررسی کنید.

**پذیرش:** Loki آماده باشد و داده لاگ واقعی یا نمونه مستند در Explore قابل جست‌وجو باشد.

[راهنمای نصب Loki](./loki/docs/installation.md)

### 9. Jaeger

**نقش:** Distributed Tracing؛ نمایش Trace و Span و تحلیل مدت عملیات. نسخه مستند all-in-one 1.62.0 با storage حافظه‌ای و tracegen.

```powershell
Start-LabStack jaeger
Invoke-WebRequest http://127.0.0.1:16686/ -UseBasicParsing
```

**آموزش:** در [Jaeger UI](http://127.0.0.1:16686)، از فهرست Service، tracegen/demo را طبق داده تولیدی انتخاب کنید. Search کنید؛ یک Trace باز کرده، Spanهای والد و فرزند، مدت و Status را ببینید. OTLP Host روی 14317/14318 است.

**پذیرش:** علاوه بر UI، حداقل یک Trace دارای Span قابل مشاهده باشد. داده حافظه‌ای بعد از restart می‌تواند از بین برود.

[راهنمای نصب Jaeger](./jaeger/docs/installation.md)

### 10. Zipkin

**نقش:** Trace Backend و UI سبک؛ نسخه 3.4.3 با storage حافظه‌ای و span-gen.

```powershell
Start-LabStack zipkin
Invoke-RestMethod http://127.0.0.1:9411/health
Push-Location zipkin
try { .\scripts\send-demo-trace.ps1 }
finally { Pop-Location }
```

**آموزش:** [Zipkin](http://127.0.0.1:9411) را باز، سرویس تولیدکننده نمونه را انتخاب و Trace را مشاهده کنید. تفاوت عملیات و Duration را با Jaeger مقایسه کنید.

**پذیرش:** Health پاسخ دهد و داده Trace نمونه در UI دیده شود؛ Backup پایدار داده حافظه‌ای در Lab وجود ندارد.

[راهنمای نصب Zipkin](./zipkin/docs/installation.md)

### 11. VictoriaMetrics

**نقش:** TSDB متریک؛ vmagent برای scrape/remote write، vmui برای تحلیل. نسخه مستند هر دو 1.108.1، retention برابر 15d.

```powershell
Start-LabStack victoriametrics
Invoke-WebRequest http://127.0.0.1:8428/health -UseBasicParsing
```

**آموزش:** [VictoriaMetrics VMUI](http://127.0.0.1:8428/vmui/) را باز کنید. داده ارسال‌شده توسط vmagent را Query کنید و زمان‌بازه، تعداد سری‌ها و نتیجه Query را ببینید. اگر داده نمی‌رسد، scrape config، مقصد remote write و شبکه مشترک را بررسی کنید.

**پذیرش:** Health OK و متریک‌های جمع‌آوری‌شده قابل Query باشند.

[راهنمای نصب VictoriaMetrics](./victoriametrics/docs/installation.md)

### 12. InfluxDB + Telegraf

**نقش:** ذخیره و پردازش Time Series؛ Telegraf 1.32.3 داده جمع و در InfluxDB 2.7.11 می‌نویسد.

```powershell
Start-LabStack influxdb
Invoke-RestMethod http://127.0.0.1:8086/health
docker exec molab-influxdb influx ping
```

**آموزش:** در [InfluxDB UI](http://127.0.0.1:8086) تنظیمات Organization و bucket مستند Lab (`metrics`) را بررسی کنید. از Data Explorer داده Telegraf را مشاهده کنید. Credential و Token باید با .env و config Telegraf هم‌خوان باشند. Setup اولیه روی Volume خالی رخ می‌دهد؛ حذف Volume برای بازنشانی تنظیمات موجب حذف داده خواهد شد.

**پذیرش:** Health، ورود و وجود داده داخل bucket.

[راهنمای نصب InfluxDB](./influxdb/docs/installation.md)

### 13. OpenTelemetry Collector

**نقش:** Telemetry Pipeline؛ Receiver داده دریافت می‌کند، Processor آن را آماده و Exporter به Backend ارسال می‌کند. OTel یک Trace Storage یا Dashboard مستقل نیست.

**وابستگی:** Demo و Jaeger طبق Compose مستند.

```powershell
Start-LabStack opentelemetry
docker logs molab-otel-collector --tail 30
```

**آموزش:** فایل `opentelemetry/configs/application/otel-collector.yaml` را بررسی کنید. قسمت‌های receivers، processors، exporters و service pipelines را پیدا کنید. برای ارسال OTLP از Host، از پورت 24417 (gRPC) یا 24418 (HTTP) استفاده کنید؛ مقصد را مطابق SDK و config مشخص کنید. Trace تست مستند را ارسال و در Jaeger جست‌وجو کنید.

**پذیرش:** Collector در restart loop نباشد و Trace از مسیر Collector در Jaeger دیده شود. اتصال همه Backendها نیازمند config جداست.

[راهنمای نصب OTel](./opentelemetry/docs/installation.md)

### 14. Elastic Stack (ELK)

**نقش:** Elasticsearch برای index و search، Kibana برای رابط تحلیل، Logstash برای پردازش، Filebeat اختیاری برای ارسال لاگ. نسخه 8.15.3 تک‌گره.

```powershell
Start-LabStack elastic-stack
Invoke-RestMethod 'http://127.0.0.1:29200/_cluster/health?pretty'
Invoke-WebRequest http://127.0.0.1:25601 -UseBasicParsing
```

اگر به shipper نیاز دارید، در پوشه `elastic-stack` اسکریپت مستند `start.ps1 -WithShipper` را پس از بررسی config اجرا کنید.

**آموزش:** [Kibana](http://127.0.0.1:25601) را باز کنید، Index/Data View مربوط به داده Lab را ایجاد یا انتخاب کنید و در Discover روی سرویس، Level و زمان فیلتر بزنید. وضعیت yellow در تک‌گره ممکن است مربوط به replica تخصیص‌نیافته باشد؛ علت را بررسی کنید و red را نادیده نگیرید.

**پذیرش:** Cluster و Kibana آماده و حداقل یک سند تست قابل جست‌وجو باشد.

> امنیت xpack در Lab غیرفعال است؛ Elasticsearch و Kibana را عمومی نکنید.

[راهنمای نصب Elastic Stack](./elastic-stack/docs/installation.md)

### 15. SigNoz

**نقش:** پلتفرم Observability یکپارچه Metrics/Logs/Traces و APM بر پایه OpenTelemetry. استک مستند شامل ClickHouse 24.8، ZooKeeper 3.8.4، مهاجرت schema، frontend/query-service 0.55.0 و OTel Collector مربوطه است.

```powershell
Start-LabStack signoz
# Cold start ممکن است 5 تا 10 دقیقه طول بکشد.
Invoke-WebRequest http://127.0.0.1:23301/api/v1/health -UseBasicParsing
```

**آموزش:** [SigNoz](http://127.0.0.1:23301) را باز و حساب محلی را تنظیم کنید. یک برنامه یا نمونه OTel را به پورت‌های 24317/24318 مطابق پروتکل هدایت کنید. در UI سرویس‌ها، Trace، Latency و Error را بررسی کنید. اسکریپت Health جداگانه در راهنمای نسخه موجود نیست؛ از Smoke بالا و Compose status استفاده کنید.

**پذیرش:** frontend healthy، پذیرش OTLP و حداقل یک Span در UI.

[راهنمای نصب SigNoz](./signoz/docs/installation.md)

### 16. Uptrace

**نقش:** APM مبتنی بر OpenTelemetry؛ نسخه 2.0.1 همراه ClickHouse 25.3، PostgreSQL 17 و Redis 7.4.2.

```powershell
Start-LabStack uptrace
Invoke-WebRequest http://127.0.0.1:23431/uptrace/health -UseBasicParsing
```

**آموزش:** [Uptrace](http://127.0.0.1:23431) را باز کنید؛ Project و اتصال OTLP را طبق `.env` و `uptrace.yml` تنظیم کنید. داده نمونه را از طریق endpoint و DSN مستند ارسال و Performance، Trace، خطا و وابستگی را بررسی کنید. Cold start و readiness دیتابیس را در نظر بگیرید.

**پذیرش:** Health و ingest تست موفق؛ نمونه Trace قابل مشاهده.

[راهنمای نصب Uptrace](./uptrace/docs/installation.md)

### 17. PRTG (Windows / VM)

**نقش:** پایش سنسورمحور شبکه و زیرساخت.

این پوشه در Lab وضعیت **Limited / UNSUPPORTED_DOCKER** دارد و برای اجرای Docker رسمی طراحی نشده است. طبق [راهنمای PRTG](./prtg/docs/installation.md)، محیط Windows یا VM مستقل را آماده کنید، نصب‌کننده رسمی را از مسیر مستند دریافت و بر اساس شرایط محصول/لایسنس نصب کنید. برای تست، Device یا HTTP Sensor محدود به Demo Nginx بسازید؛ از Auto-discovery کل LAN بدون اجازه خودداری کنید.

**پذیرش مورد انتظار پس از نصب Windows:** PRTG Core در حال اجرا و HTTP Sensor سبز. این نتیجه در README به عنوان نصب انجام‌شده ادعا نشده است.

### 18. Nagios Core

**نقش:** Host/Service Checks کلاسیک، Plugin، وضعیت و اعلان. نسخه مستند 4.4.14.

```powershell
Start-LabStack nagios
Push-Location nagios
try { .\scripts\health-check.ps1 }
finally { Pop-Location }
```

**آموزش:** در [Nagios](http://127.0.0.1:28087/nagios/) با Credential محلی وارد شوید. بخش Hosts و Services را بررسی کنید و وضعیت‌های OK/WARNING/CRITICAL/UNKNOWN را بشناسید. برای Demo از Checkهای موجود استفاده کنید، نه تست گسترده شبکه خارجی.

**پذیرش:** UI، healthcheck و مشاهده Host/Service مربوط Demo.

[راهنمای نصب Nagios](./nagios/docs/installation.md)

### 19. Thanos

**نقش:** توسعه معماری Prometheus با Sidecar و Query. نسخه 0.36.1. ابتدا Prometheus باید اجرا شده باشد.

```powershell
Start-LabStack thanos
Invoke-WebRequest http://127.0.0.1:29091/-/healthy -UseBasicParsing
Invoke-WebRequest http://127.0.0.1:29091/-/ready -UseBasicParsing
Invoke-RestMethod http://127.0.0.1:29091/api/v1/stores
```

**آموزش:** [Thanos Query](http://127.0.0.1:29091) را باز کنید، Stores و Query متریک را بررسی کنید. Sidecar به Prometheus متصل می‌شود و Query نمای تجمیعی داده را می‌دهد.

**محدودیت:** این Lab تنها Sidecar + Query دارد؛ Object Storage، Store Gateway و Compactor برای LTS کامل فعال نیستند. فایل `docker-compose.full.yml.optional` طبق گزارش مسیر اختیاری توسعه است و نباید بدون بررسی به عنوان استک فعال معرفی شود.

**پذیرش:** Query سالم، Sidecar در Stores ثبت و Query دارای نتیجه.

[راهنمای نصب Thanos](./thanos/docs/installation.md)

### 20. GlitchTip (Sentry-compatible)

**مسیر:** `sentry/` · **UI:** <http://127.0.0.1:28088>

**نقش:** Error Tracking، گروه‌بندی Exception، Stack Trace و Issue. پوشه Sentry در عمل GlitchTip است، نه Sentry رسمی self-hosted.

ابتدا [مستند نصب](./sentry/docs/installation.md) و Compose همان پوشه را بررسی کنید. سپس طبق اسکریپت/دستور مستند استک را اجرا کنید. در UI حساب و Project بسازید، DSN را در تنظیمات SDK سازگار Sentry برنامه تست قرار دهید (نه در Git)، یک Exception کنترل‌شده Lab تولید و Issue را مشاهده کنید.

**پذیرش:** UI، ثبت پروژه و مشاهده Exception نمونه.

### 21. Netdata

**مسیر:** `netdata/` · **UI:** <http://127.0.0.1:28199>

**نقش:** دید بلادرنگ Host/Container و تحلیل سریع CPU، RAM، Disk I/O و Network.

طبق [راهنمای نصب Netdata](./netdata/docs/installation.md) اجرا و Mountها/دسترسی collector را بررسی کنید. در Dashboard، مصرف منابع در بازه تولید بار Demo را مشاهده کنید. دامنه داده Host در Docker Desktop به namespace و mount وابسته است.

**پذیرش:** UI و داده معتبر منابع در طول زمان.

### 22. Grafana Tempo

**مسیر:** `tempo/` · **API:** <http://127.0.0.1:23200> · **OTLP Host:** 24347 / 24348

**نقش:** Trace Backend در اکوسیستم Grafana.

طبق [راهنمای نصب Tempo](./tempo/docs/installation.md) استک و config گیرنده OTLP را بررسی و اجرا کنید. با URL داخلی مستند، Tempo را به عنوان Data Source در Grafana تنظیم کنید. Trace نمونه از SDK/Collector سازگار ارسال و در Grafana Explore با Trace ID بررسی کنید.

**پذیرش:** Tempo دریافت Trace را انجام دهد و Trace از Grafana قابل بازیابی باشد؛ API Tempo لزوماً UI مستقل نیست.

### 23. Apache SkyWalking

**مسیر:** `skywalking/` · **UI:** <http://127.0.0.1:28091> · **OAP:** HTTP 28090، gRPC 28180

**نقش:** APM و Service Map؛ OAP مسئول دریافت و تحلیل داده و UI مسئول نمایش است.

طبق [راهنمای نصب SkyWalking](./skywalking/docs/installation.md) استک را آماده کنید. Agent یا ورودی سازگار را مطابق config برنامه نمونه انتخاب کنید. در UI سرویس، وابستگی، Latency و Trace را بررسی کنید.

**پذیرش:** UI در دسترس و سرویس instrument شده داده ارسال کند.

### 24. Dozzle

**مسیر:** `dozzle/` · **UI:** <http://127.0.0.1:28089>

**نقش:** مشاهده زنده stdout/stderr کانتینرهای Docker؛ مناسب عیب‌یابی سریع.

طبق [راهنمای نصب Dozzle](./dozzle/docs/installation.md) اجرا کنید. در UI کانتینرهای `molab-*` را انتخاب و Log جاری را بررسی کنید. Dozzle جایگزین ذخیره‌سازی تاریخی و retention لاگ در Loki/Elastic نیست.

**پذیرش:** کانتینرهای موردنظر و لاگ واقعی نمایش داده شوند.

### اجرای پنج استک جدید

برای هر کدام از این پوشه‌ها، پس از مطالعه راهنمای همان ابزار، از ریشه مخزن می‌توانید استارت مستند را در صورت وجود اسکریپت بررسی و اجرا کنید:

```powershell
# نام یکی از پوشه‌ها: sentry / netdata / tempo / skywalking / dozzle
$name = 'netdata'
if (Test-Path (Join-Path $name 'scripts\start.ps1')) {
    Start-LabStack $name
} else {
    Write-Host "Follow $name/docs/installation.md for the documented launch command."
}
```

اگر راهنمای همان پوشه صریحاً اجرای مستقیم Compose را توضیح داده و شبکه، env و profileهای لازم آماده هستند، در آن پوشه از دستور مستند `docker compose up -d` استفاده کنید؛ اگر Profile، build یا bootstrap اختصاصی دارد، مطابق همان مستند عمل کنید. سپس `docker compose ps` و لاگ‌ها و پذیرش اختصاصی ابزار را بررسی کنید.

> پنج ابزار ۲۰–۲۴ در گزارش Complete ثبت شده‌اند، اما راهنمای مادر Tag دقیق Image و نام قطعی اسکریپت هر کدام را نشان نمی‌دهد. منبع واقعی اجرای آن‌ها `docs/installation.md`، `docker-compose.yml` و اسکریپت‌های همان پوشه است. پیش از اجرا می‌توانید از داخل پوشه‌ای که Compose دارد، به‌صورت فقط‌خواندنی `docker compose config --services` و `docker compose config --images` را اجرا کنید. برای این ابزارها دستور یا نسخه حدسی در README قرار داده نشده است.

---

## Hands-on

### سناریوی ۱: اولین Dashboard و Query متریک

هدف: ارتباط بین Exporter، Prometheus و Grafana را به صورت عملی درک کنید.

1. Demo، Prometheus، Exporters و Grafana را طبق Quick Start راه‌اندازی کنید.
2. در Prometheus Targets وضعیت scrape را ببینید.
3. در Expression Browser عبارت `up` را اجرا کنید. نتیجه هر target را با Labels مشاهده کنید.
4. در Grafana، Prometheus Data Source را آزمایش کنید و یک پنل `up` بسازید.
5. با انتخاب متریک‌های واقعی CPU/Memory/DB که در Sources وجود دارند، Dashboard را گسترش دهید.

**PromQL تمرینی:**

```promql
# Scrape status
up

# تعداد targetهای در دسترس (به تفکیک job)
sum by (job) (up)

# وضعیت Blackbox target پس از فعال شدن پروب
probe_success

# مدت پروب، برحسب ثانیه
probe_duration_seconds
```

متریک‌های HTTP در مثال‌های بعدی **مفهومی** هستند؛ ابتدا نام و Label واقعی را از endpoint یا UI بررسی کنید.

```promql
# Request rate
sum(rate(http_requests_total[5m]))

# Error ratio (قبل از alert، مخرج غیرصفر و حجم نمونه کافی بررسی شود)
sum(rate(http_requests_total{status=~"5.."}[5m]))
/
sum(rate(http_requests_total[5m]))

# Classic histogram p95 latency
histogram_quantile(0.95,
  sum by (le) (rate(http_request_duration_seconds_bucket[5m]))
)
```

p95 حدود آستانه‌ای را نشان می‌دهد که ۹۵٪ نمونه‌ها در آن مقدار یا کمترند. افزودن `request_id` یا `user_id` به Label متریک می‌تواند cardinality و هزینه را افزایش دهد؛ این شناسه‌ها را در Log/Trace نگه دارید.

### سناریوی ۲: Synthetic Monitoring

1. Demo و Blackbox و/یا Uptime Kuma را اجرا کنید.
2. HTTP endpoint مستند Demo/Nginx را از مسیر مناسب شبکه آزمایش کنید.
3. نتیجه `probe_success`، زمان پاسخ و status را بررسی کنید.
4. در Kuma یک Monitor و Status Page محلی بسازید.
5. در محیط اختصاصی Lab و با برنامه بازیابی، یک اختلال کنترل‌شده مشاهده کنید؛ بدون تغییر در Production.
6. بعد از بازیابی، Probe و شاخص‌های API را دوباره بررسی کنید.

نکته: `up` وضعیت scrape است، نه الزاماً سلامت مسیر واقعی کاربر.

### سناریوی ۳: ردیابی درخواست و شناخت رخداد

1. Jaeger یا Zipkin را اجرا کنید.
2. Trace نمونه تولیدشده توسط helper مستند را در UI باز کنید.
3. Trace ID، Span ID، والد/فرزند، Duration و Status را ببینید.
4. OpenTelemetry Collector را مطابق راهنما به Jaeger متصل کنید.
5. Trace تست را از Collector به مقصد ارسال و در UI تأیید کنید.
6. برای workload واقعی، propagation و instrumentation برنامه را تنظیم کنید و از ساخت Trace نمونه به عنوان شاهد اجرای واقعی API استفاده نکنید.

نمونه مفهومی مسیر:

```text
Trace: POST /order
└── Nginx
    └── API
        ├── Redis read
        ├── PostgreSQL query
        └── RabbitMQ publish
```

### سناریوی ۴: تحلیل کندی API با ترکیب داده‌ها

```mermaid
flowchart LR
    A["Probe / User impact"] --> B["Metrics: RED"]
    B --> C["Infra / DB / Queue"]
    C --> D["Trace / Span"]
    D --> E["Logs / Exceptions"]
    E --> F["Mitigate & verify"]
```

| مرحله | ابزار نمونه | بررسی |
|---|---|---|
| دید بیرونی | Kuma یا Blackbox | Availability و پاسخ معتبر |
| متریک | Prometheus + Grafana | نرخ درخواست، خطا، p95 و زمان شروع |
| زیرساخت | Zabbix/Netdata/cAdvisor/Exporters | حافظه، I/O، اتصال DB و cache |
| Trace | Jaeger/Tempo | Span کند یا خطادار |
| Log | Loki/Kibana/Dozzle | Exception و Context |
| Recovery | Probe و Metric | تأیید بازگشت سرویس به محدوده مورد انتظار |

مثال آموزشی: CPU پایین ولی latency بالا ممکن است از انتظار DB، قفل، Connection Pool، I/O یا وابستگی دیگر باشد. از Trace و Log برای بررسی فرضیه استفاده کنید؛ هم‌زمانی داده‌ها به تنهایی علت قطعی نیست.

### سناریوی ۵: طراحی Alert قابل اقدام

- **SLI:** شاخصی که اندازه می‌گیریم؛ مثلاً نسبت درخواست موفق.
- **SLO:** هدف داخلی، مثلاً 99.9% موفقیت درخواست‌ها در 30 روز.
- **SLA:** توافق سطح سرویس.
- **Error Budget:** سهم شکست قابل تحمل، مثلاً 0.1% درخواست معتبر در مثال بالا.

نمونه قانون آموزشی برای Prometheus (نام metric/labelها را با داده واقعی هماهنگ کنید؛ فایل موجود را بی‌بررسی جایگزین نکنید):

```yaml
groups:
  - name: demo-example
    rules:
      - alert: DemoHighErrorRatio
        expr: |
          (
            sum(rate(http_requests_total{status=~"5.."}[5m]))
            /
            sum(rate(http_requests_total[5m]))
          ) > 0.05
          and
          sum(increase(http_requests_total[5m])) >= 100
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: "Demo API error ratio is elevated"
          description: "Investigate the API, affected dependencies, and recent changes."
```

قبل از افزودن، شرایط، نام metric، label، حجم ترافیک و فایل‌های بارگذاری Rule را بررسی کنید. Rule را با ابزار validation همان نسخه تأیید کنید و در محیط Lab یک اعلان آزمایشی به کانال مجاز بفرستید. Alertmanager برای grouping، deduplication، routing و silence به کار می‌رود. برای Production هدف، آستانه و مالک Incident را بر اساس SLO و اثر کاربر مشخص کنید.

---

## Operations

### بررسی وضعیت و لاگ هر استک

```powershell
# در پوشه ابزار مورد نظر:
docker compose ps
docker compose logs --tail 100
docker compose config --services
docker compose config --images
```

از خروجی کامل `docker compose config` در screenshot، Issue یا CI log عمومی استفاده نکنید؛ ممکن است مقادیر حساس پس از جایگزینی متغیرها دیده شوند.

### Stop / Restart

توقف را از استک‌های وابسته شروع کنید؛ برای مثال Grafana، Loki، Thanos و سایر وابستگی‌ها را پیش از Prometheus یا Demo متوقف کنید.

```powershell
# مثال: در پوشه prometheus
Push-Location prometheus
try {
    Get-Content .\scripts\stop.ps1
    # پس از بررسی رفتار Script و وابستگی‌ها:
    .\scripts\stop.ps1
} finally { Pop-Location }

# برای توقف بدون حذف container/volume، اگر روی Compose همان استک هستید:
# docker compose stop
```

**دستورهای حذف Volume یا prune عمومی بخشی از فرآیند عادی Stop/Restart نیستند.** از `docker compose down -v`، `docker volume prune` یا `docker system prune` بدون بررسی دقیق داده‌ها، دامنه اثر و Backup معتبر استفاده نکنید. این Lab ممکن است با پروژه‌های دیگر Docker Desktop روی یک سیستم مشترک باشد.

### Backup / Restore

| ابزار | مسیر مستند Backup |
|---|---|
| Shared Demo | `backup.ps1` — pg_dump دیتابیس Demo |
| Zabbix، Grafana، Kuma | `backup.ps1`؛ بررسی اسکریپت و خروجی واقعی |
| Prometheus و VictoriaMetrics | `backup.ps1` طبق پوشه؛ روش سازگار با داده TSDB |
| Blackbox و Exporters | `backup.ps1` عمدتاً config |
| Loki | `backup.ps1` |
| Jaeger | Backup عمدتاً config؛ Trace storage حافظه‌ای |
| Zipkin | حافظه‌ای؛ Backup اختصاصی داده ندارد |
| InfluxDB | export/backup دستی مطابق مستند، بدون backup.ps1 در نسخه گزارش |
| OTel | فایل config، بدون Volume داده مستقل |
| Thanos | Backup Prometheus/TSDB همراه config؛ در Lab LTS object store ندارد |
| Elastic، SigNoz، Uptrace، Nagios و PRTG | طبق مستند ابزار از snapshot/export/backup سازگار استفاده کنید؛ اسکریپت بکاپ عمومی تأیید نشده است |
| پنج ابزار جدید | روش Backup را از مستند و Compose همان پوشه مشخص کنید. |

نمونه اجرای Backup مستند Demo:

```powershell
Push-Location shared-demo-app
try { .\scripts\backup.ps1 }
finally { Pop-Location }
```

برای Restore، ابتدا نوع داده و نسخه backend را مشخص کنید، سپس طبق مستند همان ابزار در محیط جداگانه بازیابی و صحت داده و UI را آزمایش کنید. از بازگردانی dump یا volume روی داده فعال بدون Backup و برنامه بازیابی خودداری کنید. فایل Backup ممکن است داده حساس داشته باشد؛ آن را عمومی نکنید.

---

## Troubleshooting

| نشانه | بررسی / راهکار |
|---|---|
| Docker daemon unavailable | Docker Desktop را باز کنید؛ context و آماده بودن Engine را بررسی کنید. |
| External network not found | ابتدا Demo و سپس استک وابسته مانند Prometheus/Jaeger را طبق ترتیب اجرا کنید. |
| Port already allocated | با Get-NetTCPConnection یا ابزار محلی PID و مالک پورت را پیدا کنید؛ به پروژه دیگر آسیب نزنید. |
| Container restarting / unhealthy | Compose logs، صحت .env، dependency health، RAM/Disk و زمان cold start. |
| Prometheus target DOWN | ابتدا استک target را start کنید؛ نام سرویس، پورت داخلی، network و scrape config را بررسی کنید. |
| Exporter پاسخ دارد ولی داده DB نیست | Credential محلی، permission، اتصال DB و متریک وضعیت exporter را بررسی کنید. |
| Grafana No data | Data Source URL و network، بازه زمان، Query و Targetهای Prometheus. |
| Kuma یا Blackbox به Demo نمی‌رسد | localhost داخل کانتینر با Host فرق دارد؛ DNS داخلی، نام سرویس، port و network را بررسی کنید. |
| Loki بدون Log | Promtail config، label/stream، مجوز جمع‌آوری و بازه زمان در Explore. |
| Jaeger/Zipkin پس از restart خالی است | storage حافظه‌ای Lab؛ دوباره Trace نمونه ارسال کنید. |
| OTel در Restart loop | Jaeger و exporter endpoint، receivers/processors/exporters و config Collector. |
| خطای OTLP یا Port conflict | پروتکل gRPC/HTTP و Host port صحیح همان backend را از جدول چک کنید. |
| SigNoz schema migration fail | صبر برای ClickHouse/ZooKeeper، log migrator، RAM و وضعیت OOM. |
| Uptrace unhealthy | ClickHouse/PG/Redis و سازگاری uptrace.yml با .env را بررسی کنید. |
| Elasticsearch yellow/red | shard allocation، heap، disk watermark، RAM؛ yellow تک‌گره را با علت بررسی کنید. |
| Thanos Query بدون Stores | Sidecar، network و اتصال Prometheus را بررسی کنید. |
| Influx setup mismatch | config Telegraf، bucket/token و تنظیم persisted setup؛ Volume را بی‌هدف پاک نکنید. |
| Windows disk کم شده | docker system df، Image، Volume و log مصرف‌کننده را بررسی کنید؛ پاکسازی گسترده بدون برنامه انجام ندهید. |

فرآیند استاندارد عیب‌یابی:

```text
Container state → logs → config/network → health endpoint
→ input/output data → dashboard/query → acceptance
```

---

## Security

> [!WARNING]
> این پروژه برای Lab محلی طراحی شده است. در نسخه مستند، برخی سرویس‌ها بدون احراز هویت هستند و xpack security در Elastic Stack غیرفعال است. هیچ UI، Exporter، Collector یا database آزمایشگاهی را بدون کنترل دسترسی به اینترنت عمومی یا شبکه مشترک غیرمجاز متصل نکنید.

### قبل از انتشار در GitHub

اسناد ارسالی اولیه، از جمله فایل Access و راهنمای نصب مادر، حاوی مقادیر نمونه ورود Lab هستند. **برای مخزن عمومی باید همه نمونه‌های حساس و هر Credential واقعی را از نسخه قابل انتشار حذف یا با placeholder کاملاً غیرحساس جایگزین کنید.** صرف تغییر README، اسناد قبلی یا تاریخچه Git را پاک نمی‌کند.

- `.env.example` فقط باید نام متغیرها و مقدار نمونه غیرحساس داشته باشد؛ فایل `.env` واقعی محلی بماند.
- فایل Access عمومی فقط آدرس و روش دریافت تنظیمات را نشان دهد، نه رمز یا token.
- configها، screenshotها، فایل‌های log، report، dump، DSN، token، API key و backupها را قبل از commit بررسی کنید.
- اگر secret قبلاً commit یا منتشر شده، ابتدا revoke/rotate کنید و سپس پاک‌سازی تاریخچه را با هماهنگی مالک مخزن انجام دهید.
- از Docker socket به عنوان دسترسی حساس یاد کنید؛ mount فقط‌خواندنی به معنی بی‌خطر بودن تمام دسترسی‌های Docker API نیست.
- برای Production به TLS، authentication، RBAC، least privilege، firewall، secret management، PII redaction، retention و HA مستقل نیاز است.

نمونه پیشنهادی برای تکمیل `.gitignore` (اگر وجود دارد، فایل موجود را ادغام کنید):

```gitignore
# Local environment and credentials
.env
.env.*
!.env.example
*.local.env
secrets/
*.pem
*.key

# Generated runtime data
backups/
**/backups/
*.dump
*.tgz
*.log

# Editor and OS noise
.DS_Store
Thumbs.db
.idea/
.vscode/
```

> [!NOTE]
> `.gitignore` فایل‌هایی که پیش‌تر track شده‌اند را از تاریخچه حذف نمی‌کند. اگر فایل Access باید پابرجا بماند، نسخه عمومی آن را sanitize کنید و Credentialها را فقط در مکان خصوصی نگه دارید. فایل‌های config یا report مورد نیاز پروژه را به شکل blanket حذف نکنید.

چک فقط‌خواندنی قبل از commit (فقط نام فایل‌ها، نه چاپ مقدار secret):

```powershell
git status --short
git diff --cached --stat
git ls-files | Select-String '\.env$|\.pem$|\.key$|backups/'
# جست‌وجوی مقدماتی؛ می‌تواند false positive داشته باشد:
git grep -l -I -Ei 'password|secret|api[_-]?key|token|dsn'
```

بهتر است secret scanning معتبر روی مخزن و CI فعال شود؛ خروجی اسکن نیاز به بررسی انسانی دارد. Project URL، نام مالک و مجوز انتشار را خودتان صریحاً تعیین کنید.

---

## Project Status

### وضعیت و مدل انتخاب

مرجع اجرایی [`docs/fa/FINAL-REPORT.md`](./docs/fa/FINAL-REPORT.md) و [`docs/fa/INSTALLATION-MASTER-GUIDE.md`](./docs/fa/INSTALLATION-MASTER-GUIDE.md) است؛ نسخه README وضعیت مستند 2026-12-17 را منعکس می‌کند.

| نیاز | گزینه‌های Lab |
|---|---|
| پایش Infrastructure کلاسیک | Zabbix، Nagios، Netdata |
| شبکه سنسورمحور | PRTG (Windows/VM، Limited) |
| Availability / Synthetic | Blackbox Exporter، Uptime Kuma |
| Metrics و Alert | Prometheus، Alertmanager، Exporters |
| Visualization | Grafana |
| TSDB / Metrics query | VictoriaMetrics، InfluxDB، Thanos |
| Centralized Logs | Loki یا Elastic Stack |
| Live Docker Logs | Dozzle |
| Distributed Tracing | Jaeger، Zipkin یا Tempo |
| Open telemetry pipeline | OpenTelemetry Collector |
| Unified Observability / APM | SigNoz، Uptrace، SkyWalking |
| Error tracking | GlitchTip (Sentry-compatible) |

در محیط واقعی معمولاً بر اساس نیاز **یک ترکیب هدفمند** انتخاب می‌شود، نه همه Backendها با ingest تکراری. برای Microservice کوچک، Prometheus + Grafana + یک Log Backend + یک Trace Backend + OTel می‌تواند معماری پیشنهادی باشد. برای تجهیزات و شعبه، Zabbix با Agent/Proxy و Synthetic monitoring ممکن است مناسب‌تر باشد. معماری Kubernetes یا Cloud سازمانی و HA در این README پیشنهادند، نه پیاده‌سازی تأییدشده Lab.

### منابع تقریبی

| گروه | RAM تخمینی Lab |
|---|---|
| Blackbox، Exporters، Kuma | حدود 0.1–0.25GB به ازای هر گروه/ابزار |
| Grafana، Jaeger، Zipkin | حدود 0.4–0.5GB هرکدام |
| Nagios، Thanos، Prometheus، Loki، VictoriaMetrics، InfluxDB | حدود 0.75–1GB هرکدام، بسته به تنظیم |
| Demo / Zabbix | حدود 1.5 / 2GB |
| Uptrace | حدود 3GB |
| Elastic / SigNoz | حدود 4–6GB هرکدام در جدول مقایسه |

اعداد از [COMPARISON.md](./COMPARISON.md) آمده‌اند؛ برخی برآوردهای limit در راهنمای نصب متفاوت‌اند. این جدول benchmark رسمی، مصرف قطعی یا ظرفیت مورد نیاز Production نیست؛ بار، retention، query، تنظیمات و هم‌زمانی بر مصرف اثر می‌گذارند.

### محدودیت‌های شناخته‌شده

- **PRTG:** فقط مسیر Windows/VM، خارج از استک Docker کامل.
- **GlitchTip:** جایگزین Sentry رسمی self-hosted؛ نه نصب رسمی Sentry.
- **Thanos:** Sidecar + Query بدون Object Storage LTS، Store Gateway و Compactor فعال.
- **Jaeger / Zipkin:** storage حافظه‌ای Lab؛ Traceها ممکن است پس از restart از بین بروند.
- **Elastic Stack:** تک‌گره با تنظیمات امنیتی آزمایشگاهی؛ مناسب انتشار عمومی نیست.
- **SaaSها** مانند Datadog، Dynatrace، New Relic، Splunk Cloud، Sentry Cloud و Grafana Cloud صرفاً در کاتالوگ مطرح شده‌اند.
- **Profiling، AIOps، eBPF و Kubernetes/Cloud سازمانی** در scope نظری یا مسیر توسعه‌اند؛ به عنوان استک اجراشده شمارش نشده‌اند.
- جدول مقایسه نهایی طبق مستندات هنوز در حال تکمیل است. گزارش Complete به Compose، اسکریپت و Smoke مستند اشاره دارد و به معنی benchmark یا تأیید مستقل همه معیارهای DoD نیست.

### Definition of Done

برای هر استک متناسب با نقش آن:

- [ ] Compose و config مستند؛ Dependency و Port مشخص
- [ ] Start و Stop مستقل و قابل تکرار
- [ ] کانتینرها Running/Healthy و UI/API در دسترس
- [ ] Target یا Data Source واقعی/نمونه مستند متصل
- [ ] داده قابل Query یا Probe قابل مشاهده
- [ ] Alert و سناریوی اختلال کنترل‌شده برای ابزارهای دارای این قابلیت
- [ ] Screenshot واقعی (بدون Credential یا داده حساس)
- [ ] Backup/Restore متناسب، همراه محدودیت‌های Storage
- [ ] ثبت نتیجه و محدودیت‌ها در گزارش همان پوشه
- [ ] هیچ Secret واقعی وارد Git نشده باشد

چک‌باکس‌ها معیار پذیرش هستند، نه ادعای اجرای همه آزمون‌ها توسط نویسنده README.

---

## Documentation

| فایل | کاربرد |
|---|---|
| [docs/fa/INSTALLATION-MASTER-GUIDE.md](./docs/fa/INSTALLATION-MASTER-GUIDE.md) | مرجع مادر فارسی: Tag، Port، وابستگی، Script، Smoke و Backup |
| [docs/en/INSTALLATION-MASTER-GUIDE.md](./docs/en/INSTALLATION-MASTER-GUIDE.md) | همان راهنمای مادر به انگلیسی |
| [docs/fa/MONITORING-CATALOG.md](./docs/fa/MONITORING-CATALOG.md) | کاتالوگ ابزارها و گزینه‌های بازار |
| [docs/fa/COMPARISON.md](./docs/fa/COMPARISON.md) | مقایسه قابلیت و برآورد منابع |
| [docs/fa/FINAL-REPORT.md](./docs/fa/FINAL-REPORT.md) | وضعیت مستند و محدودیت‌ها |
| [docs/fa/README.md](./docs/fa/README.md) | فهرست مستندات فارسی |
| [docs/en/README.md](./docs/en/README.md) | فهرست مستندات انگلیسی |
| [ACCESS.example.md](./ACCESS.example.md) | URL و credential نمونه Lab (فقط آزمایشگاه؛ قبل از Production عوض کنید) |
| [MASTER-MONITORING-GUIDE.md](./MASTER-MONITORING-GUIDE.md) | معرفی ابزارها و مقایسه معماری |
| [EXECUTION-PLAN.md](./EXECUTION-PLAN.md) | ترتیب اجرا، فازها و DoD |
| [PHASE0-ENVIRONMENT-REPORT.md](./PHASE0-ENVIRONMENT-REPORT.md) | Snapshot تاریخی محیط |
| `<tool>/docs/installation.md` | نصب فارسی همان استک |
| `<tool>/docs/installation.en.md` | نصب انگلیسی همان استک |

### Contribution

جزئیات: [`CONTRIBUTING.fa.md`](./CONTRIBUTING.fa.md) و [`CONTRIBUTING.md`](./CONTRIBUTING.md).

1. Branch جدا بسازید.
2. محدوده تغییر را به پوشه ابزار مربوط محدود کنید و Tagها را بدون دلیل و تست تغییر ندهید.
3. `.env.example` غیرحساس، وابستگی شبکه، پورت Host و معیار Smoke را مستند کنید.
4. نتیجه اجرای واقعی را با Log یا Screenshot پاک‌سازی‌شده ثبت کنید.
5. تغییرات مرتبط در README، `ACCESS.example.md`، کاتالوگ و راهنمای نصب دو زبانه را هم‌تراز کنید.
6. Pull Request با توضیح مسئله، روش تست، نتیجه و محدودیت‌ها ارسال کنید.

### License

این مخزن تحت مجوز **MIT** است — [`LICENSE`](./LICENSE). قبل از بازنشر عمومی، الزامات مجوز Imageها و ابزارهای شخص ثالث را نیز بررسی کنید.
