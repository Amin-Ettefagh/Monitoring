# جزوه جامع تسلط و متن ارائه مانیتورینگ و مشاهده‌پذیری

**ارائه‌دهنده: امین اتفاق | پروژه: MOLAB — Monitoring & Observability Lab**

**هماهنگ با پاورپوینت ۴۳ اسلایدی | زمان ارائه اصلی: ۲۰ دقیقه**

این جزوه دو بخش مستقل دارد. بخش اول را برای یادگیری و دفاع فنی بخوان؛ بخش دوم متن گفتاری آماده ارائه است و دقیقاً با شماره اسلایدهای پاورپوینت نهایی هماهنگ شده است. لازم نیست تمام جزئیات بخش اول را در جلسه بیان کنی.

> **مرز ادعاها:** وضعیت اجرا و نسخه‌ها بر اساس مستندات پروژه و گزارش ۱۵ دسامبر ۲۰۲۶ توضیح داده شده‌اند، نه آزمایش زنده مجدد. اعداد مثال‌های آموزشی با نتایج واقعی آزمایشگاه اشتباه نشوند. PRTG مستند و محدود به Windows/VM است؛ در پوشه `sentry` جایگزین GlitchTip وجود دارد؛ Thanos فقط Sidecar + Query است. ۲۷ اسلاید اصلی و ۱۶ اسلاید ضمیمه داریم.

---

# بخش اول — دانش مورد نیاز برای تسلط کامل

## ۱. فلسفه مانیتورینگ؛ قبل از حفظ نام ابزارها

فرض کن یک API فروشگاهی داریم که کاربران می‌گویند کند شده، ولی CPU سرور تنها ۲۰٪ است. آیا نتیجه می‌گیریم سیستم سالم است؟ خیر. شاید Connection Pool دیتابیس پر شده باشد، Redis زمان پاسخ بالایی داشته باشد، یک سرویس خارجی timeout بدهد یا کاربران پشت صف منتظر بمانند.

**Monitoring (پایش)** یعنی به‌صورت مستمر اطلاعات وضعیت سیستم را جمع‌آوری، پردازش و ارزیابی کنیم تا خرابی، افت عملکرد، ازدحام و تغییرات غیرعادی را تشخیص دهیم. نمونه: نرخ خطای API بالا رفته یا سایت از بیرون پاسخ نمی‌دهد.

**Observability (مشاهده‌پذیری)** یعنی با استفاده از داده‌های خروجی سیستم بتوانیم درباره حالت داخلی و رفتار آن استدلال کنیم؛ حتی در مواجهه با مسئله‌ای که از قبل برایش نمودار یا هشدار خاص طراحی نکرده‌ایم. نمونه: بررسی Trace یک درخواست و کشف طولانی‌شدن فراخوانی دیتابیس و سپس دیدن Exception مرتبط در Log.

این دو **رقیب نیستند**. Monitoring به ما می‌گوید چه زمانی و کجا باید نگران شویم؛ Observability ابزار تحلیل علت را فراهم می‌کند، اما علت را به‌تنهایی تضمین یا اثبات نمی‌کند. برای اثبات، باید فرضیه را با شواهد و آزمایش کنترل‌شده تأیید کنیم.

### چرا برای سازمان اهمیت دارد؟

- **Availability:** دستیابی واقعی کاربر به سرویس.
- **Reliability:** رفتار قابل اتکا در طول زمان، نه صرفاً روشن بودن ماشین.
- **Performance:** سرعت پاسخ، توان پردازش، تأخیر و توزیع آن‌ها.
- **Capacity Planning:** پیش‌بینی نیاز CPU، حافظه، دیسک، شبکه و صف.
- **Incident Management:** کشف سریع، تشخیص و کاهش اثر اختلال.
- **Business Impact:** اتصال اختلال فنی به پرداخت ناموفق، سفارش معطل یا کاربر ناراضی.

**MTTD** (Mean Time to Detect) متوسط زمان کشف اختلال است؛ **MTTR** بسته به تعریف تیم می‌تواند Mean Time to Restore/Recover یا Repair باشد. در جلسه دقیق بگو منظورت زمان بازیابی سرویس است. کاهش این شاخص‌ها هدف عملی مانیتورینگ است، نه افزایش صرف تعداد داشبورد.

### تکامل ابزارها

| نسل | تمرکز | دلیل گذار |
|---|---|---|
| سیستم‌های کلاسیک شبکه | Ping، SNMP، وضعیت Host | سالم بودن شبکه به معنی سالم بودن برنامه نیست. |
| Infrastructure Monitoring | CPU، RAM، Disk، Process | منابع ماشین فقط بخشی از تصویرند. |
| APM | تراکنش، Latency، Exception، Dependency | با افزایش سرویس‌ها، دید تراکنش و وابستگی اهمیت می‌یابد. |
| Cloud و Container | منابع پویا، چرخه عمر کانتینر و workload | IP و تعداد instance ثابت نیستند. |
| Observability | هم‌بستگی Metrics، Logs و Traces؛ Profiling | تشخیص مسائل پیچیده و ناشناخته با شواهد ترکیبی. |
| AIOps | ناهنجاری، گروه‌بندی رخداد، پیش‌بینی | کمک به تحلیل حجم زیاد داده؛ بدون حذف اعتبارسنجی انسانی. |

### چهار جفت مفهومی که اشتباه گرفته می‌شوند

| مفهوم | معنی | مثال |
|---|---|---|
| Black-box | از بیرون، مانند کاربر | HTTP probe، تست DNS، اعتبار TLS |
| White-box | شناخت داده داخلی | زمان Query، عمق صف، مصرف حافظه |
| Active | خود سامانه پایش آزمون تولید می‌کند | Ping، درخواست آزمایشی به API |
| Passive | داده رخداد طبیعی سیستم را دریافت می‌کند | Log درخواست واقعی، Trap |
| Pull | جمع‌آورنده خودش از هدف داده می‌خواند | scrape در Prometheus |
| Push | تولیدکننده/عامل داده را می‌فرستد | OTLP به Collector، ارسال log |
| Synthetic | تجربه مصنوعی و کنترل‌شده | Login آزمایشی یا HTTP monitor |
| RUM | تجربه واقعی کاربر | اندازه‌گیری زمان بارگذاری و تعامل مرورگر |

نکته: Active/Passive و Pull/Push دقیقاً یک دسته‌بندی نیستند؛ اولی درباره تولید آزمون است و دومی درباره جهت انتقال داده.

---

## ۲. Telemetry: داده خامی که رفتار سیستم را قابل فهم می‌کند

### ۲.۱ Metrics — «چه مقدار و در چه زمانی؟»

متریک یک اندازه‌گیری عددی در زمان مشخص است. مثلاً تعداد درخواست، نرخ درخواست در ثانیه، درصد CPU، تعداد خطا، تاخیر API یا عمق صف.

در TSDB یا Time-Series Database، نام متریک، مجموعه Labelها، Timestamp و مقدار کنار هم ذخیره می‌شوند. مجموعه یکتای نام متریک و Labelها یک سری زمانی را تعیین می‌کند.

| نوع | رفتار | مثال |
|---|---|---|
| Counter | تعداد تجمعی؛ معمولاً افزایشی تا reset | تعداد درخواست‌ها، Exceptionها |
| Gauge | مقدار لحظه‌ای؛ می‌تواند افزایش یا کاهش یابد | RAM آزاد، Queue depth |
| Histogram | تعداد نمونه در bucketها، sum و count | توزیع زمان پاسخ |
| Summary | شمارش و sum و معمولاً quantileهای محاسبه‌شده در کلاینت | p95 محلی؛ quantileها عموماً به شکل ساده بین instanceها قابل تجمیع نیستند |

**Cardinality:** تعداد سری‌های زمانی یکتا. اگر ۱۰ سرویس × ۵ مسیر × ۳ وضعیت پاسخ داشته باشی، تا ۱۵۰ ترکیب می‌سازی؛ افزودن شناسه صد هزار کاربر می‌تواند تعداد سری‌ها را به‌شدت بالا ببرد. پس `service`، `method`، `route` قالب‌بندی‌شده و `status` Label مناسب‌تری هستند؛ `user_id`، `request_id` و URL خام با شناسه پویا بهتر است در Log/Trace نگه‌داری شوند.

**میانگین کافی نیست.** اگر ۹۵ درخواست در ۱۰۰ms و ۵ درخواست در ۱۰ ثانیه پاسخ داده شوند، میانگین ۵۹۵ms است ولی تجربه گروه کوچکی بسیار بد است. p50 میانه است؛ p95 آستانه‌ای است که تقریباً ۹۵٪ نمونه‌ها در آن مقدار یا کمترند؛ p99 انتهای توزیع را دقیق‌تر نشان می‌دهد. مقدار تخمینی percentile تابع نوع metric، bucket و حجم نمونه است.

### ۲.۲ Logs — «چه اتفاقی افتاده؟»

لاگ ثبت یک رخداد همراه با زمان و زمینه است. نمونه آموزشی:

```json
{
  "timestamp": "2026-12-15T10:00:00Z",
  "severity": "ERROR",
  "service.name": "demo-api",
  "trace_id": "example-trace-id",
  "message": "database query timed out",
  "error.type": "TimeoutError"
}
```

لاگ ساختاریافته برای فیلتر، جست‌وجو و تحلیل از متن آزاد بهتر است. Levelهای رایج شامل DEBUG، INFO، WARN و ERROR هستند. در تولید باید حجم و retention را کنترل کرد و هیچ رمز، توکن، اطلاعات پرداخت یا PII غیرضروری وارد سیستم لاگ نشود.

### ۲.۳ Traces — «درخواست دقیقاً از چه مسیری رفت؟»

Trace مسیر یک درخواست واحد است؛ Span واحد عملیات در آن مسیر است. هر Span دارای نام عملیات، زمان شروع/پایان، والد، وضعیت و attribute است. Trace ID شناسه مشترک مسیر و Span ID شناسه همان عملیات است. Context Propagation انتقال context بین سرویس‌هاست؛ مثلاً از Gateway به API، دیتابیس و Worker.

مثال مفهومی (نه نتیجه اندازه‌گیری MOLAB):

```text
Trace: POST /order
└── Nginx
    └── FastAPI
        ├── Redis read
        ├── PostgreSQL query (طولانی)
        └── RabbitMQ publish
            └── Worker process (وابسته به propagation)
```

درخواست واقعی ممکن است عملیات موازی یا asynchronous داشته باشد؛ مجموع مدت همه Spanها همیشه برابر زمان کل Trace نیست. برای تشخیص علت، Span کند، مسیر بحرانی، وضعیت، attribute و لاگ مرتبط را بررسی می‌کنیم. Queue و Worker به propagation مناسب context نیاز دارند و در ارتباط‌های ناهمگام ممکن است با span links مدل شوند.

### ۲.۴ Profiles، Events و Baggage

- **Profiling:** نمونه‌برداری مصرف CPU، allocation یا حافظه در تابع‌ها؛ پاسخ «دقیقاً کدام بخش کد منابع می‌برد؟». در پروژه فعلی backend مستقل profiling مستند نشده است.
- **Event:** رخدادی مثل Deploy یا تغییر پیکربندی؛ برای مقایسه تغییر رفتار پیش و پس از تغییر.
- **Baggage:** اطلاعات زمینه‌ای قابل انتقال همراه context، نه مخزن جداگانه داده. اطلاعات حساس در آن قرار نده.

### ۲.۵ چطور سیگنال‌ها با هم کار می‌کنند؟

۱. Dashboard نشان می‌دهد p95 بالا رفته. ۲. Trace کند نشان می‌دهد کدام بخش زمان بیشتری برده. ۳. Log همان Trace یا همان سرویس/بازه خطا را توضیح می‌دهد. ۴. متریک دیتابیس و Queue فرضیه را تکمیل می‌کند. ۵. Eventهای deploy و در صورت نیاز Profile را بررسی می‌کنیم. ۶. بعد از رفع مشکل همان شاخص‌ها را دوباره می‌سنجیم.

**هشدار:** هم‌زمانی افزایش خطا با deploy دلیل قطعی نیست؛ فقط فرضیه‌ای برای بررسی است.

---

## ۳. شاخص‌های مهم؛ چگونه سلامت سیستم را عددی می‌کنیم؟

### Golden Signals

- **Latency:** زمان پاسخ، بهتر است موفق و ناموفق و p50/p95/p99 جدا بررسی شوند.
- **Traffic:** حجم تقاضا، مثلاً درخواست بر ثانیه یا پیام بر دقیقه.
- **Errors:** نرخ ناکامی؛ صرفاً HTTP 500 نیست، پاسخ 200 با محتوای نامعتبر هم می‌تواند شکست کسب‌وکار باشد.
- **Saturation:** میزان نزدیک شدن به محدودیت ظرفیت؛ عمق صف، pool exhaustion، throttling، I/O latency.

### RED و USE

| چارچوب | کاربرد | شاخص |
|---|---|---|
| RED | سرویس و API | Rate، Errors، Duration |
| USE | منبع مانند CPU، Disk یا Network | Utilization، Saturation، Errors |

مثلاً برای API ابتدا RED را بررسی می‌کنیم، سپس برای Host و دیتابیس USE را دنبال می‌کنیم. CPU پایین لزوماً عملکرد مطلوب نیست؛ ممکن است سرویس منتظر I/O باشد.

| لایه | شاخص‌هایی که باید بلد باشی |
|---|---|
| CPU | utilization، load، iowait، throttling |
| حافظه | available، مصرف، swap، OOM kill |
| دیسک | فضای آزاد، inode، IOPS، throughput، latency |
| شبکه | RTT، packet loss، DNS، TLS، throughput و خطا |
| PostgreSQL | connection pool، active sessions، lock، slow query، replication lag |
| Redis | used memory، eviction، hit ratio، blocked/connected clients |
| RabbitMQ/صف | queue depth، نرخ ورود/خروج، consumer lag، redelivery و dead-letter (در صورت پشتیبانی) |
| کانتینر | مصرف نسبت به limit، restart، OOM، وضعیت health |
| API | RPS، نرخ خطا، latency percentile، timeout، وضعیت endpoint |
| کسب‌وکار | موفقیت پرداخت، ایجاد سفارش، زمان تکمیل فرایند |

### SLI، SLO، SLA و Error Budget

- **SLI (Service Level Indicator):** اندازه‌گیری؛ مانند نسبت درخواست موفق به کل درخواست معتبر.
- **SLO (Service Level Objective):** هدف داخلی قابل اندازه‌گیری؛ مثلاً دست‌کم ۹۹٫۹٪ درخواست معتبر موفق در ۳۰ روز.
- **SLA (Service Level Agreement):** توافق سطح سرویس با مشتری؛ می‌تواند پیامد قراردادی داشته باشد.
- **Error Budget:** مقدار شکست قابل تحمل در چارچوب SLO.

مثال: ۱۰۰٬۰۰۰ درخواست معتبر در یک دوره و SLO موفقیت ۹۹٫۹٪ → بودجه ۱۰۰ درخواست ناموفق. اگر ۷۰ درخواست ناموفق ثبت شده باشد، ۷۰٪ بودجه مصرف شده و ۳۰ درخواست تا سقف مجاز باقی است. این یک SLO مبتنی بر درخواست است، نه لزوماً ۴۳٫۲ دقیقه قطعی. برای SLO زمان‌محور ۹۹٫۹٪ با پنجره دقیق ۳۰ روز، ۰٫۱٪ زمان تقریباً ۴۳٫۲ دقیقه است. مخرج، پنجره و تعریف شکست باید روشن باشند.

**Burn rate** سرعت مصرف بودجه خطاست. اگر نسبت خطا چند برابر نسبت مجاز باشد، بودجه سریع‌تر مصرف می‌شود. در محیط تولید هشدارهای چندپنجره‌ای بر اساس اثر واقعی بر SLO معمولاً از آستانه‌های خام تنها مفیدترند.

---

## ۴. معماری از منبع داده تا اقدام

```text
Host / App / DB / Network / Container
        ↓ Instrumentation (SDK / Agent / Exporter / Probe)
        ↓ Collection (scrape یا receive)
        ↓ Processing (filter / redact / enrich / batch / sample)
        ↓ Transport & Buffer (retry / queue / backpressure)
        ↓ Storage (Time-series / Log index / Trace store)
        ↓ Query → Dashboard / Alert
        ↓ On-call → Triage → Mitigation → Recover → Postmortem
```

| جزء | کار دقیق |
|---|---|
| Agent | روی میزبان یا نزدیک سرویس اجرا می‌شود و داده سیستم را می‌گیرد. |
| SDK | داخل برنامه داده تولید می‌کند؛ با Instrumentation دستی یا خودکار. |
| Exporter | داده هدف را به فرمت قابل جمع‌آوری تبدیل یا به مقصد صادر می‌کند. مثال Prometheus Exporter با OTel Exporter یکی نیست: اولی معمولاً endpoint متریک ارائه می‌دهد، دومی داده را به مقصد می‌فرستد. |
| Probe | آزمون خارجی؛ پاسخ، زمان و نتیجه را ثبت می‌کند. |
| Scraper | endpoint را دوره‌ای می‌خواند. |
| Collector | داده را دریافت، پردازش و به Backendهای مشخص ارسال می‌کند. |
| Storage | داده را با مدل و retention متناسب نگه می‌دارد. |
| Query | انتخاب، فیلتر، تجمیع و تحلیل داده. |
| Visualization | نمایش قابل تصمیم‌گیری به تیم. |
| Alerting | تشخیص شرط، مدیریت و ارسال اعلان. |

**مفاهیم ظرفیت و تاب‌آوری:** Batch تعداد ارسال‌ها را کم می‌کند. Retry خطای موقت را جبران می‌کند. Buffer صف موقت است و ظرفیت محدود دارد. Backpressure هنگامی رخ می‌دهد که سرعت دریافت از توان پردازش بیشتر است؛ بدون کنترل ممکن است داده از دست برود. Sampling حجم Trace را کنترل می‌کند: Head sampling ابتدای تصمیم، Tail sampling بعد از دیدن داده کافی برای انتخاب traceهای مهم‌تر؛ هر دو هزینه و ریسک حذف شاهد دارند. Retention مدت حفظ داده است، نه Backup. باید خود Collector، نرخ drop، صف، زمان پردازش، دسترسی Backend و خطاهای ingest را نیز پایش کنیم.

---

## ۵. پروژه عملی من: MOLAB

### هدف و مرز آزمایشگاه

پروژه یک مخزن آموزشی مستقل است تا ابزارهای Monitoring/Observability روی یک بستر مشترک نصب، اجرا، بررسی و مقایسه شوند. هدف این نیست که همه ابزارها هم‌زمان یک زنجیره تولید واحد بسازند؛ برخی رقیب، برخی مکمل، و برخی زیرساخت یا UI هستند.

- ۲۴ عنوان پوشه/سناریو در راهنمای نصب: ۲۳ مورد قابل اجرا با Docker شامل Demo، یعنی ۲۲ عنوان ابزار/پشته مانیتورینگ + Demo و ۱ عنوان PRTG تحت Windows.
- گزارش نهایی عبارت «بیش از ۲۵ استک» را دارد؛ واحد شمارش با تعداد پوشه یا کانتینر یکسان نیست. در ارائه از عدد دقیق پوشه‌ها استفاده کن.
- مستندات، ابزارها را Complete معرفی کرده‌اند (Compose + اسکریپت + Smoke مستند و قابل اجرا)؛ این عبارت به معنی benchmark، اجرای مستقل مجدد یا کامل بودن همه قابلیت‌های Production نیست.
- PRTG Limited و فقط مسیر Windows/VM؛ GlitchTip به جای Sentry رسمی؛ Thanos بدون Object Storage LTS؛ گزینه‌های SaaS، profiling و AIOps جدا از پیاده‌سازی فعلی هستند.

### معماری Demo مشترک

```text
Load Generator → Nginx (Reverse Proxy) → FastAPI
                                         ├─ PostgreSQL (داده پایدار)
                                         ├─ Redis (کش)
                                         └─ RabbitMQ (صف) → Worker
```

- FastAPI هدف API، Nginx واسطه ورودی، PostgreSQL دیتابیس، Redis کش، RabbitMQ صف پیام، Worker پردازش پس‌زمینه، Loadgen تولید درخواست.
- Docker Compose سرویس‌ها، پورت‌ها، شبکه و Volumeها را تعریف می‌کند. Image قالب اجراست، Container نمونه در حال اجرا، Volume مکان پایدار داده است.
- `molab_demo_net` شبکه مشترک Demo و ابزارهای منتخب است. `molab_prometheus_net` و `molab_jaeger_net` شبکه‌های مورد نیاز برخی وابستگی‌ها هستند.
- آدرس‌های Host روی `127.0.0.1` برای نمایش محلی؛ از داخل کانتینر، localhost خود کانتینر است؛ برای اتصال به کانتینر دیگر از نام سرویس در شبکه مشترک و پورت داخلی استفاده کن.
- `docker-compose.yml` تعریف استک، `.env.example` نمونه متغیرها، `configs/` تنظیمات، `scripts/` عملیات تکرارپذیر و `docs/` راهنمای نصب است. `reports/` و فایل‌های مادر برای وضعیت و مستندات هستند.

### محیط تاریخی (اسلاید ۲۹)

گزارش فاز صفر مورخ ۹ آوریل ۲۰۲۶: Intel i7-13650HX با ۱۴ هسته و ۲۰ پردازنده منطقی، ۶۳٫۶۲GB حافظه کل و حدود ۱۸٫۸GB آزاد در زمان گزارش؛ فضای آزاد C حدود ۱۸٫۶GB، D حدود ۴۱GB و E حدود ۷۵GB. Docker Desktop، context `desktop-linux`، Docker 29.10.1 و Compose 5.8.1 به‌عنوان snapshot گزارش شده‌اند. ۲۳۰ Image با حدود ۶۸٫۵GB و ۲۸۲ Volume با حدود ۷۷GB ثبت شده‌اند. این‌ها وضعیت فعلی قطعات یا Docker نیستند. حداقل پیشنهادی در راهنما: ۸GB RAM آزاد برای Demo و چند استک متوسط، ۱۵GB فضای دیسک؛ برای همه ابزارها به‌ویژه سنگین‌ها کافی تضمین‌شده نیست.

### استارت مرحله‌ای، نه یک‌جا

| موج | استک‌ها و دلیل |
|---|---|
| ۰ | Shared Demo، ایجاد شبکه مشترک |
| ۱ | Prometheus، شبکه مرتبط |
| ۲ | Blackbox، Exporters، Zabbix، Jaeger، Zipkin، Uptime Kuma، InfluxDB، Nagios |
| ۳ | Grafana، Loki، VictoriaMetrics، Thanos |
| ۴ | OTel Collector، بعد از Jaeger |
| ۵ | Elastic Stack، SigNoz، Uptrace؛ ابزارهای جدید در موج‌های ۲ و ۵ مطرح شده‌اند، تخصیص دقیقشان را از اسکریپت واقعی ببین. |

---

## ۶. تک‌تک ابزارهای پروژه؛ دانشی که باید برای دفاع داشته باشی

این بخش نقش اصلی، معماری، دلیل استفاده و راه تشخیص سلامت هر ابزار را توضیح می‌دهد. نقش‌های فرعی محصول ممکن است بیشتر باشند؛ اینجا سناریوی Lab مهم است.

### الف) زیرساخت و شبکه

#### ۶.۱ Zabbix — زَبیکس

- **مسئله:** پایش سرور، دیتابیس، شبکه، دستگاه‌ها و هشدارهای زیرساختی در مقیاس سازمانی.
- **اجزا:** Zabbix Server داده‌ها را جمع و Triggerها را ارزیابی می‌کند؛ Agent2 داده هدف را می‌گیرد؛ PostgreSQL تاریخچه و پیکربندی را نگه می‌دارد؛ Web UI برای مشاهده و تنظیم.
- **اصطلاحات:** Host (هدف)، Item (اندازه‌گیری)، Template (مجموعه تنظیمات قابل استفاده مجدد)، Trigger (شرط هشدار)، Action (عمل اعلان). SNMP polling/trap برای تجهیزات شبکه؛ Proxy در معماری چندسایتی به جمع‌آوری محلی کمک می‌کند.
- **Lab:** نسخه 7.0.9، دو Agent2، UI روی 28080 و Server trap روی 28051. Smoke: باز شدن UI و `agent.ping` برابر ۱.
- **جایگاه:** وقتی مدیریت یکپارچه زیرساخت و تجهیزات اهمیت دارد. ابزار Trace توزیع‌شده نیست.

#### ۶.۲ Nagios Core — ناگیوس

- **مسئله:** آیا Host یا Service در وضعیت OK/WARNING/CRITICAL/UNKNOWN است؟
- **معماری:** Core زمان‌بندی checkها را انجام می‌دهد؛ plugin آزمون را اجرا می‌کند، نتیجه و وضعیت را می‌دهد و سیستم اعلان می‌کند.
- **Lab:** Core 4.4.14، UI مسیر `/nagios/` روی 28087، مشاهده Host و Service.
- **تفاوت با Zabbix:** Nagios رویکرد check/plugin کلاسیک دارد؛ Zabbix معمولاً مجموعه غنی‌تری از Template، history و داشبورد یکپارچه زیرساخت ارائه می‌دهد. انتخاب تابع هدف و تیم است.

#### ۶.۳ Netdata

- **مسئله:** عیب‌یابی سریع و دید بلادرنگ منابع میزبان و کانتینر؛ مثلاً افزایش iowait یا memory pressure.
- **معماری:** Agent و collectorهای داخلی داده منابع را جمع و در UI نشان می‌دهند.
- **Lab:** UI روی 28199؛ ابزار Complete طبق گزارش پروژه.
- **تفاوت:** برای بررسی سریع وضعیت منابع و نمودارهای لحظه‌ای مناسب است؛ به جای trace درخواست استفاده نمی‌شود. دامنه دید Host در Docker Desktop به mount و دسترسی Agent وابسته است.

#### ۶.۴ PRTG Network Monitor

- **مسئله:** پایش شبکه و زیرساخت بر اساس Sensor؛ مانند latency، ping، bandwidth و سرویس.
- **مفهوم:** Device می‌تواند چند Sensor داشته باشد؛ Sensor شاخص/آزمون مشخص را اندازه می‌گیرد.
- **Lab:** فقط مستندات مسیر Windows یا VM و محدودیت لایسنس/پلتفرم. نصب Docker رسمی در این پروژه ادعا نشده؛ آن را «پیاده‌سازی کامل» معرفی نکن.

### ب) دسترس‌پذیری از بیرون

#### ۶.۵ Blackbox Exporter

- **مسئله:** سنجش ارتباط HTTP/HTTPS، TCP یا ICMP از بیرون؛ مثلاً پاسخ معتبر API و زمان آن.
- **معماری:** Prometheus درخواست probe با target/module می‌فرستد یا scrape را تنظیم می‌کند؛ Blackbox خودش هدف را آزمایش و نتیجه را در متریک‌هایی نظیر `probe_success`، `probe_duration_seconds` و در سناریوی TLS شاخص‌های گواهی برمی‌گرداند.
- **Lab:** 0.25.0، پورت 29115، smoke `/metrics` یا `/probe` مطابق module.
- **تفاوت:** `up=1` برای Blackbox یعنی scrape موفق بوده؛ می‌تواند همزمان `probe_success=0` باشد یعنی سرویس هدف از دید probe خراب است. این تفاوت را در دفاع بگو.

#### ۶.۶ Uptime Kuma

- **مسئله:** پایش ساده uptime و status page بدون ساخت کامل Prometheus pipeline.
- **معماری:** monitor هدف را در بازه مشخص تست می‌کند، وضعیت را ثبت و اعلان تنظیم‌شده ارسال می‌کند.
- **Lab:** 1.23.16، پورت 23001؛ ساخت HTTP monitor برای Demo API/Nginx و مشاهده وضعیت.
- **تفاوت با Blackbox:** Kuma دارای UI و اعلان مستقل است؛ Blackbox در اکوسیستم Prometheus مناسب تحلیل متریک پروب و ترکیب با alert rule است.

### ج) Metrics و TSDB

#### ۶.۷ Prometheus — ستون فقرات متریک

- **مسئله:** جمع‌آوری دوره‌ای متریک‌های سرویس‌ها و منابع، Query و ارزیابی قوانین.
- **معماری:** تنظیمات target → scrape endpoint `/metrics` → TSDB محلی → PromQL → Dashboard یا alert rule. Alertmanager برای مدیریت هشدارها، نه ذخیره اصلی متریک.
- **Lab:** Prometheus 2.55.1، Alertmanager 0.27.0، Node Exporter 1.8.2 و cAdvisor 0.49.1؛ نگهداری ۱۵ روز؛ پورت 29090 و Alertmanager 29093، cAdvisor 28082. `/-/healthy` و `/targets` را بررسی کن.
- **نکته:** `UP` یعنی scrape آخر موفق؛ کیفیت/درستی محتوای داده و موفقیت مسیر کاربر جداست.

**PromQL تمرینی** — نام متریک‌های HTTP در مثال‌ها مفهومی هستند؛ نام واقعی را از `/metrics` و UI تأیید کن:

```promql
# آیا target در scrape آخر در دسترس است؟
up

# نرخ کل درخواست (به تفکیک instance یا سرویس به تناسب labelها)
sum(rate(http_requests_total[5m]))

# نسبت خطای سرور؛ برای alert حجم نمونه کافی و مخرج غیرصفر لحاظ شود
sum(rate(http_requests_total{status=~"5.."}[5m]))
/
sum(rate(http_requests_total[5m]))

# تخمین p95 از classic histogram
histogram_quantile(0.95,
  sum by (le) (rate(http_request_duration_seconds_bucket[5m]))
)
```

در PromQL، `rate` نرخ افزایش Counter را در پنجره (مثلاً ۵ دقیقه) تقریب می‌زند و reset را لحاظ می‌کند. برای هشدارها، بازه پایدار، تعداد نمونه و هدف سرویس را در نظر بگیر. نام label/metric در پیاده‌سازی واقعی ممکن است متفاوت باشد.

#### ۶.۸ Exporters: Node، cAdvisor، PostgreSQL و Redis

- **Node Exporter:** متریک‌های سیستم عامل، CPU، RAM، filesystem؛ در Docker دسترسی و namespace تعیین می‌کند چه چیز واقعاً دیده می‌شود.
- **cAdvisor:** متریک مصرف و وضعیت container؛ CPU، حافظه، شبکه، I/O.
- **Postgres Exporter:** آمار دیتابیس از دید PostgreSQL، اتصال، activity و سایر شاخص‌های مجاز؛ نسخه v0.17.1، پورت 29187.
- **Redis Exporter:** اتصال، حافظه، hits/misses و شاخص‌های Redis؛ نسخه v1.74.0-alpine، پورت 29121.
- **تمایز مهم:** Exporter معمولاً داده را ذخیره نمی‌کند یا داشبورد نمی‌سازد؛ Prometheus می‌خواند و Grafana نمایش می‌دهد. Smoke: پاسخ متریک در `/metrics` و scrape موفق در Targets؛ برای exporterهای DB صحت اتصال/متریک‌های خود DB را هم کنترل کن.

#### ۶.۹ VictoriaMetrics

TSDB سازگار با بسیاری از پرس‌وجوها و مسیرهای متریک Prometheus، با MetricsQL و رابط vmui. vmagent داده را scrape یا دریافت می‌کند و با remote write به VictoriaMetrics می‌فرستد. در Lab نسخه 1.108.1، پورت 8428 و retention ۱۵ روز؛ Smoke با `/health` و مشاهده داده واقعی در vmui. در طراحی معماری بزرگ‌تر گزینه جایگزین/مکمل Prometheus برای ذخیره متریک است، نه Log Store یا Trace Store.

#### ۶.۱۰ InfluxDB 2.x

TSDB برای داده timestampدار، تله‌متری، IoT و اندازه‌گیری‌های زمانی. در این پیاده‌سازی Telegraf جمع‌آوری می‌کند و در bucket metrics می‌نویسد؛ مفاهیم سازمان، bucket و token در InfluxDB 2 اهمیت دارند. نسخه 2.7.11 و Telegraf 1.32.3، پورت 8086؛ `/health` و `influx ping`. برخلاف هسته Prometheus، مدل ورودی و داده آن می‌تواند برای سناریوهای Time Series دیگر متفاوت باشد. Setup اولیه روی volume خالی انجام می‌شود؛ حذف Volume می‌تواند داده را نابود کند.

#### ۶.۱۱ Thanos

- **مسئله:** گسترش معماری Prometheus، نمای Query روی چند منبع و در معماری کامل نگهداری بلندمدت.
- **Sidecar:** دسترسی به Prometheus و API سری زمانی؛ در طراحی کامل امکان انتقال blockها به Object Storage.
- **Query:** یک نقطه پرس‌وجوی تجمیعی؛ در طراحی مناسب dedup داده replicaها.
- **Lab:** Thanos 0.36.1، تنها Sidecar + Query؛ پورت Query 29091 و Sidecar 29094–29095. `/-/healthy`، `/-/ready` و `/api/v1/stores`.
- **مرز مهم:** Store Gateway، Compactor و Object Storage برای LTS کامل مستند Lab فعلی نیستند. نمی‌گویم «ذخیره بلندمدت کامل Thanos را نصب کردم».

### د) رابط نمایش و تحلیل

#### ۶.۱۲ Grafana

Grafana UI و لایه تجسم چندمنبعی است؛ به Data Source متصل می‌شود، Query ارسال می‌کند و نمودار، جدول، داشبورد و در صورت تنظیم Alert نمایش/ارزیابی می‌کند. Grafana محل ذخیره اصلی Metrics/Logs/Traces نیست؛ Backendها داده را نگه می‌دارند. در Lab نسخه 11.4.0، پورت 23000، provisioning منبع داده Prometheus و اتصال Loki/Trace مشروط به استک‌های مربوطه و کانفیگ. Smoke: `/api/health`، ورود، تست datasource و نمایش داده. Explore برای بررسی ad hoc و drill-down است. برای ارائه طرح داشبورد شامل Service Overview، Infra، DB/Queue و لاگ/Trace را توضیح بده؛ وجود همه پنل‌ها به‌طور واقعی تأیید نشده است.

### هـ) Logs

#### ۶.۱۳ Grafana Loki + Promtail

Loki مخزن و Query Engine لاگ است؛ معمولاً metadata/label را index می‌کند و متن لاگ را در chunkها نگه می‌دارد. Promtail عامل جمع‌آوری لاگ در نسخه Lab است. LogQL ترکیبی از فیلتر stream و پردازش خط/متریک مشتق‌شده از لاگ کاربرد دارد. Grafana Explore برای جست‌وجو.

- **Lab:** Loki 3.3.2 و Promtail 3.3.2، پورت 23100 و `/ready`. Promtail نسخه مستند پروژه است؛ برای استقرار جدید چرخه عمر عامل و انتخاب collector مناسب را جداگانه بررسی کن.
- **مثال LogQL مفهومی:** `{service="demo-api"} |= "ERROR"` (label واقعی را تأیید کن).
- **تفاوت ELK:** Loki برای برچسب‌های کنترل‌شده و اکوسیستم Grafana مناسب است؛ Elasticsearch جست‌وجوی فیلدمحور و متن کامل غنی ارائه می‌کند. انتخاب به حجم، جست‌وجو، هزینه و نیاز تیم بستگی دارد.

#### ۶.۱۴ Elastic Stack (ELK)

- Elasticsearch موتور ذخیره، index و جست‌وجو؛ Logstash دریافت و پردازش؛ Kibana رابط جست‌وجو و داشبورد؛ Filebeat عامل جمع‌آوری اختیاری در Lab.
- جریان نمونه: Filebeat/Agent → Logstash یا مستقیم طبق config → Elasticsearch → Kibana.
- Lab نسخه 8.15.3 تک‌گره، Elasticsearch روی 29200 و Kibana 25601، smoke `/_cluster/health` و UI. امنیت xpack در Lab غیر فعال است: نصب Production محسوب نمی‌شود. مصرف RAM از ابزارهای سبک‌تر بیشتر است.
- کاربرد: جست‌وجوی تاریخی، فیلتر تخصصی Log، JSON و فیلدها و تحلیل رخدادهای متنوع. Elasticsearch صرفاً «داشبورد» نیست و Kibana storage نیست.

#### ۶.۱۵ Dozzle

رابط سبک مشاهده زنده stdout/stderr لاگ کانتینرهای Docker؛ در Lab پورت 28089، مناسب نگاه سریع به کانتینرهای `molab-*`. برخلاف Loki یا Elastic، جایگزین طراحی مخزن مرکزی تاریخی و retention بلندمدت نیست. دسترسی Docker حساس است؛ در تولید UI و دسترسی به Docker را محدود کن.

### و) Tracing و انتقال استاندارد Telemetry

#### ۶.۱۶ Jaeger

Backend تخصصی Distributed Tracing با رابط جست‌وجوی service/operation/duration و مشاهده Trace و Span. Lab نسخه 1.62.0 all-in-one، storage حافظه‌ای، UI 16686 و OTLP روی Host 14317/14318؛ tracegen و نمونه ارسال span برای تست. هدف smoke فقط سبز بودن container نیست؛ Trace نمونه باید در UI قابل مشاهده باشد. بعد از restart داده حافظه‌ای ممکن است از بین برود.

#### ۶.۱۷ Zipkin

Backend و UI سبک برای ثبت و جست‌وجوی Span و Trace. Lab 3.4.3 با storage حافظه‌ای روی پورت 9411، `/health` و `send-demo-trace` نمونه. تفاوت اصلی نسبت به Jaeger تجربه و نحوه API/پیاده‌سازی اکوسیستم و امکانات backend است، نه اینکه یکی «متریک» و دیگری «لاگ» باشد؛ هر دو tracing هستند.

#### ۶.۱۸ Grafana Tempo

Backend تخصصی Trace در اکوسیستم Grafana؛ پذیرش داده با پروتکل‌هایی مانند OTLP طبق config و نمایش از Grafana؛ UI مستقل Grafana جای استفاده از Tempo به‌عنوان storage را نمی‌گیرد. Lab پورت HTTP مربوطه 23200 و OTLP Host 24347/24348. برای production طراحی storage، retention و دسترسی لازم است. Tempo با عبور از metric یا Log به Trace در معماری LGTM مکمل Loki/Grafana است.

#### ۶.۱۹ OpenTelemetry (OTel)

استاندارد باز تولید، جمع‌آوری و انتقال telemetry است و وابستگی instrumentation به یک فروشنده/Backend را کاهش می‌دهد؛ خودش TSDB یا داشبورد نیست.

- SDK/Agent/Auto-instrumentation در برنامه، context و data تولید می‌کند.
- OTLP پروتکل انتقال است؛ معمولاً gRPC روی 4317 و HTTP روی 4318، در Lab نگاشت Host متفاوت.
- Collector: Receiver دریافت، Processor (Batch/Filter/Enrich/Sample) پردازش، Exporter ارسال به مقصد. Pipeline هر سیگنال جداگانه تنظیم می‌شود.
- Lab: Collector Contrib 0.114.0، پورت‌های 24417/24418 و Metrics endpoint 28889، شبکه Demo و Jaeger. پذیرش Trace تست در Jaeger، نه ادعای اتصال همه backendها.
- **فرق instrumentation با exporter:** SDK از داخل رفتار درخواست را می‌بیند؛ exporter متریک بیرونی به‌تنهایی spanهای داخلی برنامه را تولید نمی‌کند.

### ز) APM و Error Tracking

**APM (Application Performance Monitoring/Management)** دید عملکرد در سطح کل برنامه و تراکنش‌هاست: latency endpoint، error، service map، dependency و مسیر درخواست. Tracing جزئی از این تجربه است؛ APM معمولاً دید تجمیعی و عملیاتی گسترده‌تری ارائه می‌دهد.

#### ۶.۲۰ SigNoz

Unified observability مبتنی بر OTel؛ Metrics، Logs، Traces، dashboard و alert در یک محیط. Lab نسخه 0.55.0، ClickHouse 24.8 + ZooKeeper، UI 23301 و OTLP Host 24317/24318. ClickHouse ذخیره تحلیلی ستونی مناسب حجم داده تسلسلی/تحلیلی است؛ ZooKeeper در معماری مستند نقش هماهنگی دارد. Cold start ممکن است ۵ تا ۱۰ دقیقه طول بکشد. Smoke با `/api/v1/health` و نمایش telemetry پس از ingest. جایگزین سناریویی برای چند backend مجزا، نه ضرورت استفاده همزمان با همه.

#### ۶.۲۱ Uptrace

APM و Observability سازگار با OTel برای تحلیل Trace و Performance. Lab نسخه 2.0.1، ClickHouse 25.3 + PostgreSQL 17 + Redis؛ UI 23431 و OTLP 24331؛ `/uptrace/health`، هم‌خوانی `.env` و `uptrace.yml`، ارسال داده تست. معماری مطبوع تیمی که ترجیح می‌دهد تجربه APM را در یک محیط متمرکز ببیند؛ قابلیت‌ها طبق تنظیمات نسخه.

#### ۶.۲۲ Apache SkyWalking

APM و تحلیل وابستگی سرویس‌ها، مخصوصاً برای سیستم‌های توزیع‌شده. Agent داده عملکرد را تولید می‌کند؛ OAP (Observability Analysis Platform) گردآوری/تحلیل backend و UI نمایش را بر عهده دارد. Lab UI 28091، OAP HTTP 28090 و gRPC 28180. Service Map ارتباط سرویس‌ها را براساس داده دریافت‌شده نشان می‌دهد؛ برای نتیجه واقعی باید Agent یا ورودی سازگار داده تولید کند.

#### ۶.۲۳ GlitchTip (پوشه Sentry)

Error Tracking برای Exception، stack trace، issue grouping و وضعیت خطا، با DSN (Data Source Name) و SDK سازگار Sentry. پروژه `sentry/` در عمل GlitchTip را نصب کرده، نه Sentry رسمی self-hosted. دلیل: معماری رسمی self-hosted Sentry چندین جزء مثل Kafka، ClickHouse، Snuba، Relay و Worker دارد؛ راهنمای پروژه GlitchTip را استک سبک‌تر سازگار برای نقش Error Tracking انتخاب کرده است. Lab پورت 28088؛ ایجاد Project/DSN و مشاهده exception نمونه. DSN و سایر تنظیمات را مطابق مستند و امنیت اداره کن.

---

## ۷. مقایسه و انتخاب معماری به جای حفظ ابزارها

| نیاز اصلی | انتخاب از MOLAB | منطق و محدودیت |
|---|---|---|
| مدیریت سرور و شبکه سازمانی | Zabbix، Nagios و Netdata؛ PRTG در Windows | منابع و Host/Service، نه جایگزین distributed tracing |
| تست بیرونی | Blackbox و Uptime Kuma | مکمل شاخص‌های داخلی، نه تضمین کل فرایند کسب‌وکار |
| Metrics استاندارد و Dashboard | Prometheus + Exporters + Grafana | معماری ماژولار؛ مدیریت داده، retention و تنظیم alert لازم |
| ذخیره متریک یا Time Series | VictoriaMetrics، InfluxDB یا توسعه Thanos | انتخاب بر اساس ورودی، مقیاس، مدل داده، retention و query |
| جست‌وجوی لاگ | Loki یا Elastic Stack | Loki برچسب‌محور؛ Elastic ایندکس و جست‌وجوی غنی‌تر؛ Dozzle برای دید زنده Docker |
| Distributed tracing | Jaeger، Zipkin یا Tempo | برای یافتن مسیر و Span؛ نیاز به instrumentation و retention |
| APM یکپارچه | SigNoz، Uptrace یا SkyWalking | سطح تراکنش و dependency؛ ClickHouse و اجزای دیگر هزینه عملیاتی دارند |
| Exception Tracking | GlitchTip | مدیریت issue و exception؛ Sentry SDK-compatible |
| Vendor-neutral telemetry | OpenTelemetry | لایه استاندارد pipeline، نه storage/UI |

### منابع و پیچیدگی تقریبی

طبق COMPARISON.md، مصرف تخمینی Lab (GB RAM) برای Blackbox حدود ۰٫۱، Exporters حدود ۰٫۲، Kuma حدود ۰٫۲۵، Zipkin حدود ۰٫۴، Grafana و Jaeger هر کدام ۰٫۵، Nagios حدود ۰٫۷۵، Thanos حدود ۰٫۹، Prometheus/Loki/VictoriaMetrics/InfluxDB هر کدام حدود ۱، Demo حدود ۱٫۵، Zabbix حدود ۲، Uptrace حدود ۳، و Elastic و SigNoz هر کدام تقریباً ۴ تا ۶ است. بعضی limitها و برآوردهای راهنمای نصب متفاوت‌اند. این اعداد تقریبی و تاریخی‌اند، نه benchmark رسمی یا تضمین عملکرد. مصرف واقعی تابع cardinality، ingest، query، retention، تنظیمات و منابع میزبان است. برای ابزارهای جدید بدون داده کافی برآورد دلخواه نساز.

### معماری پیشنهادی برای شرایط مختلف (نه ادعای اجرای موجود)

- **چند سرور و شعبه:** Zabbix Server + Agent/Proxy، با پوشش SNMP و آزمون بیرونی؛ Proxy محلی برای کاهش وابستگی به لینک مرکز.
- **Microservice روی Docker:** Prometheus + Grafana + Loki + یک Trace Backend مثل Tempo/Jaeger، instrumentation با OTel، Uptime Kuma/Blackbox و Alertmanager. یا پلتفرم یکپارچه SigNoz در صورت تناسب منابع.
- **Kubernetes:** پایش Control Plane، Node، Pod/Container، Workload (Deployment/ReplicaSet/StatefulSet)، Service، Ingress، storage، DNS و خود برنامه. kube-state-metrics وضعیت objectهای Kubernetes را گزارش می‌کند؛ kubelet/cAdvisor داده runtime و منابع را فراهم می‌کند. هر دو مکمل‌اند. Liveness برای تصمیم restart و Readiness برای آماده بودن سرویس جهت دریافت ترافیک استفاده می‌شوند. Startup probe برای شروع طولانی برنامه مفید است. در Swarm مفاهیم مشابه Node/Service/Task مطرح‌اند.
- **Cloud و سازمان بزرگ:** collector/proxy محلی، backend مرکزی یا چند منطقه‌ای، دسترس‌پذیری بالا (HA)، Object Storage، retention جدا، IAM، quota، load balancer، هزینه ingest و egress، data residency و replication. در انتخاب معماری بلندمدت متریک، Mimir یا Thanos کامل از گزینه‌های بررسی هستند.

**قاعده تصمیم‌گیری:** یک backend برای هر نقش اصلی، مگر دلیل فنی روشنی برای همزیستی وجود داشته باشد. ارسال همان داده به همه backendها هزینه و پیچیدگی را بیشتر می‌کند. Self-host آزادی و کنترل داده می‌دهد اما نصب، امنیت، HA، ارتقا و نگهداری با تیم خودت است؛ SaaS عملیات را آسان‌تر می‌کند اما هزینه ingest، محدودیت دسترسی، data residency و vendor lock-in دارد.

---

## ۸. Alerting، SRE و عملیات حرفه‌ای

داشبورد برای بررسی است، هشدار برای جلب توجه در زمان لازم. هشدار خوب باید قابل اقدام باشد و یک مسئول مشخص داشته باشد. برای هر Alert عنوان روشن، شدت، سرویس تحت تأثیر، دلیل، لینک Dashboard، بازه زمانی و Runbook در نظر بگیر.

- **Rule:** شرط و زمان پایداری؛ مثلاً افزایش نرخ خطای 5xx بیش از ۵٪ برای پنج دقیقه با حداقل حجم درخواست کافی.
- **Severity:** سطح اهمیت طبق اثر کاربر/سرویس؛ Critical و Warning برای تصمیم متناسب.
- **Grouping:** اعلان رخدادهای مرتبط در یک پیام.
- **Deduplication:** کاهش اعلان تکراری.
- **Inhibition:** جلوگیری از هشدارهای وابسته در حضور هشدار اصلی (مثلاً قطع میزبان و ده‌ها سرویس روی آن).
- **Silence:** توقف اعلان مشخص در بازه محدود، مثلاً maintenance؛ داده همچنان باید جمع‌آوری شود.
- **Routing:** ارسال به مالک/کانال مناسب؛ Alertmanager معمولاً مسئول این بخش‌هاست، Prometheus rule را ارزیابی می‌کند.

### چرخه Incident Response

۱. **Detect:** نقض SLO یا اثر قابل مشاهده کشف می‌شود. ۲. **Triage:** دامنه اثر، شدت و مالک مشخص می‌شود. ۳. **Investigate:** Metric → Trace → Log و بررسی منابع/تغییرات. ۴. **Mitigate:** کم کردن اثر، مثلاً rollback یا تغییر مسیر طبق مجوز و Runbook؛ لزوماً هنوز علت نهایی حل نشده است. ۵. **Recover:** شاخص‌های اثر کاربر، health و error budget را دوباره بررسی می‌کنیم. ۶. **Postmortem:** بدون سرزنش، timeline، عوامل مؤثر، شواهد، اقدام اصلاحی و مالک آن ثبت می‌شود.

SRE (Site Reliability Engineering) شیوه مهندسی قابلیت اطمینان است که با SLI/SLO، automation، error budget و incident response تصمیم عملیاتی می‌گیرد. Observability داده فراهم می‌کند؛ SRE به تصمیم و یادگیری ساختار می‌دهد.

---

## ۹. دمو و عیب‌یابی عملی (برای روز ارائه)

### آماده‌سازی قبل از جلسه

از ریشه مخزن، در PowerShell و فقط محیط آزمایشگاه:

```powershell
docker version
docker compose version
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
docker network ls
# فقط اگر RAM و فضای کافی داری و می‌خواهی همه موج‌ها را اجرا کنی:
# .\scripts\start-all.ps1
```

برای راه‌اندازی یک استک نمونه، ابتدا Demo را اجرا و health آن را ببین. فایل env موجود را بی‌دلیل overwrite نکن:

```powershell
cd shared-demo-app
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
.\scripts\start.ps1
.\scripts\health-check.ps1
Invoke-RestMethod http://127.0.0.1:28000/health
Invoke-RestMethod http://127.0.0.1:28081/health
cd ..
```

برای سایر پوشه‌ها طبق راهنمای نصب همان روند را طی کن (شبکه و وابستگی قبل از استارت). برای دمو کوتاه، Demo + Prometheus + Grafana + Blackbox یا Kuma و یک Log/Trace Backend کافی است. سنگین‌ها را فقط اگر لازم است و ظرفیت داری اجرا کن. پیش از جلسه UIها را باز کن؛ برای داده Trace از اسکریپت نمونه مستند استفاده کن. هرگز `docker compose down -v` یا prune عمومی را برای رفع مشکل یا آماده‌سازی دمو بی‌هدف اجرا نکن؛ داده‌ها یا پروژه‌های دیگر ممکن است از بین بروند.

### سناریوی پیشنهادی: API کند یا در دسترس نیست

| مرحله | کار عملی | تفسیر |
|---|---|---|
| ۱. بیرونی | Health روی API و Nginx، monitor در Kuma یا Blackbox | آیا کاربر از مسیر واقعی سرویس پاسخ معتبر می‌گیرد؟ |
| ۲. متریک | Prometheus Targets و Grafana، RED، `up` و probe result | اختلال scrape یا اختلال خود سرویس؟ زمان شروع، نرخ خطا و latency. |
| ۳. منابع | Netdata یا Zabbix، cAdvisor و DB Exporters | آیا CPU، حافظه، I/O، DB connection یا Queue محدود شده؟ |
| ۴. Trace | Jaeger یا Tempo، Trace نمونه/کند، Span و dependency | محل طولانی یا خطادار عملیات کجاست؟ |
| ۵. Log | Loki Explore، Kibana یا Dozzle | شاهد Exception و context هم‌زمان چیست؟ |
| ۶. Recovery | دوباره health، error rate و latency | آیا اثر کاربر واقعاً کاهش یافته است؟ |

این سناریو برای توضیح روش است؛ داده نتیجه واقعی ضبط‌شده در فایل‌های ارسالی نیست. اگر Demo زنده نداری، نمودار شماتیک و روند تشخیص را توضیح بده. اگر خواستی اختلال ایجاد کنی، فقط در Lab و با برنامه بازیابی و اجرای از قبل تمرین‌شده. توقف ابزار مانیتورینگ با توقف هدف فرق دارد؛ قطع Collector ممکن است فقط روی دید ما اثر بگذارد.

### چک‌لیست عیب‌یابی ابزار در Lab

- اول `docker compose ps` و `docker compose logs --tail 100` در همان پوشه؛ سپس health UI، endpoint یا ingest.
- اگر `connection refused`: container/port و readiness را بررسی کن؛ boot و migration ابزار سنگین زمان می‌برد.
- اگر سرویس از داخل کانتینر قابل دسترسی نیست: شبکه مشترک، نام سرویس و port داخلی را بررسی کن؛ Host port با Container port تفاوت دارد.
- اگر UI باز ولی داده صفر است: datasource، target، instrumentation، receiver/exporter config، فیلتر زمان و sample را بررسی کن.
- اگر RAM/Disk بالا رفت: اجرای هم‌زمان استک‌ها، retention و log volume را کنترل کن؛ بدون بررسی Volume پاک نکن.
- برای هر ابزار قبل از جلسه حداقل سه شاهد داشته باش: وضعیت running، health معتبر، داده واقعی یا sample مستند.

### مرجع سریع دسترسی (همه پورت‌ها Host و در Lab محلی؛ اطلاعات ورود را از فایل Access و .env بردار)

| ابزار | Host | نشانه سلامت / مشاهده |
|---|---|---|
| Demo API / Nginx | 28000 / 28081 | /health |
| PostgreSQL / Redis / RabbitMQ | 25433 / 26379 / 25672 (Management)، 25671 (AMQP) | سلامت اتصال |
| Zabbix | 28080 / 28051 | UI و agent.ping=1 |
| Nagios | 28087 | /nagios/ |
| Netdata | 28199 | نمودار زنده |
| PRTG | Windows/VM | UI و Sensor در مسیر مستند |
| Prometheus / Alertmanager | 29090 / 29093 | /-/healthy و /targets |
| Blackbox | 29115 | /metrics یا /probe |
| cAdvisor | 28082 | UI و متریک کانتینر |
| PostgreSQL / Redis Exporter | 29187 / 29121 | /metrics |
| Grafana / Kuma | 23000 / 23001 | /api/health در Grafana و HTTP monitor در Kuma |
| VictoriaMetrics / InfluxDB | 8428 / 8086 | /health و داده زمانی |
| Thanos | 29091 / 29094–29095 | /-/ready، /api/v1/stores |
| Loki | 23100 | /ready و Explore |
| Elasticsearch / Kibana | 29200 / 25601 | /_cluster/health و UI |
| Dozzle | 28089 | لیست و لاگ Docker |
| Jaeger | 16686؛ 14317/14318 OTLP | Trace نمونه |
| Zipkin | 9411 | /health و نمونه Trace |
| Tempo | 23200؛ 24347/24348 OTLP | دریافت Trace طبق کانفیگ |
| OTel Collector | 24417/24418؛ 28889 metrics | Trace تست در Jaeger |
| SigNoz | 23301؛ 24317/24318 OTLP | /api/v1/health |
| Uptrace | 23431؛ 24331 OTLP | /uptrace/health |
| SkyWalking | 28091؛ 28090 و 28180 OAP | UI و دریافت داده |
| GlitchTip | 28088 | Project / Issue نمونه |

### معیار پذیرش و Backup/Restore

Definition of Done یا DoD در برنامه اجرا شامل compose تکرارپذیر، start/stop، smoke، مشاهده داده، سناریوی alert مرتبط در صورت کاربرد، مستند، screenshot واقعی، محدودیت‌ها و Backup/Restore متناسب است. گزارش مادر Complete را محدودتر به Compose + اسکریپت + Smoke مستند تعریف می‌کند؛ بدون گزارش آزمون تک‌به‌تک، ادعای گذراندن تمام DoD نکن. Demo دارای backup با pg_dump است؛ برای ابزارهای دیگر اسکریپت خاص، export تنظیمات یا snapshot طبق فصل نصب. Jaeger/Zipkin حافظه‌ای بعد از restart داده را حفظ نمی‌کنند. پشتیبان‌گیری فقط وقتی معتبر است که بازیابی امتحان شده باشد.

---

## ۱۰. از Lab به Production؛ امنیت، ابعاد پوشش و AI

### سخت‌سازی لازم

- محدودسازی شبکه و دسترسی، TLS برای انتقال، احراز هویت، RBAC (دسترسی بر اساس نقش)، Least Privilege، secret management و چرخش Credential. bind محلی Lab و امنیت غیرفعال ELK کافی نیستند.
- داده حساس را در منبع یا Collector حذف/ماسک کن؛ audit دسترسی، retention مستقل برای هر سیگنال و سیاست حذف داده داشته باش.
- HA Collector/Backend، storage پایدار، health مستقل pipeline، alert برای dropped data، ظرفیت و خرابی storage، backup/restore تست‌شده.
- کنترل cardinality، sampling و ingest تکراری، تفکیک tenant و محیط، هزینه و quota. Dashboard را بر اساس مخاطب (تیم عملیات، SRE، صاحب کسب‌وکار) بساز.

### پوشش‌های بیشتر برای معماری واقعی

- **Security Monitoring:** ورود ناموفق، تغییر نقش، تغییر تنظیمات، دسترسی مشکوک و Audit. صرف داشتن ELK به معنی SIEM کامل نیست.
- **RUM:** LCP زمان رندر عنصر محتوایی اصلی، INP پاسخ‌گویی به تعامل و CLS جابه‌جایی ناخواسته چیدمان. Synthetic مسیر طراحی‌شده را می‌سنجد؛ RUM کاربران واقعی را.
- **Business Monitoring:** نرخ پرداخت موفق و تکمیل سفارش، callback و صف عملیات؛ وضعیت HTTP 200 به‌تنهایی کافی نیست.
- **AI/ML Monitoring:** drift داده، تغییر کیفیت پیش‌بینی، latency، نرخ خطا و هزینه؛ مدل به داده مرجع و feedback معتبر برای ارزیابی نیاز دارد.
- **Cloud/Container:** Readiness/Liveness، restart و OOM، سهمیه، IAM، هزینه، load balancer، شبکه و storage.

### AIOps، LLM و RAG

AIOps از داده عملیاتی برای تشخیص ناهنجاری، گروه‌بندی رویدادهای مرتبط، پیش‌بینی ظرفیت و کمک به Root Cause Analysis استفاده می‌کند. Baseline مناسب باید فصل، الگوی ترافیک، تغییر نسخه و نویز را لحاظ کند؛ anomaly به معنی قطع قطعی سرویس نیست.

LLM/RAG می‌تواند داده رخداد، Runbook و مستندات را بازیابی و خلاصه کند، فرضیه بدهد و مسیر بررسی پیشنهاد کند. خروجی LLM شاهد قطعی نیست و ممکن است اشتباه کند. طراحی امن: ابزارهای پیش‌فرض فقط‌خواندنی، منابع معتبر و دسترسی محدود، حذف secret/PII، تأیید انسان برای restart/scale، audit و rollback. پروژه فعلی بخش AIOps مستقل پیاده نکرده است؛ آن را چشم‌انداز آینده معرفی کن.

### سایر ابزارهای کاتالوگ (خارج از نصب فعلی)

| خانواده | نمونه‌ها |
|---|---|
| SaaS / APM | Datadog، New Relic، Dynatrace، AppDynamics، Sentry Cloud |
| Log/Search | Splunk، Elastic Cloud، Graylog، OpenSearch |
| Trace/Metrics Cloud | Honeycomb، Lightstep، Chronosphere، Grafana Cloud |
| Incident / Classic | PagerDuty، Opsgenie، Checkmk، Icinga، Sensu |
| APM تخصصی | Pinpoint، Scouter |
| eBPF / Profiling | Pixie، Parca، Beyla؛ Pyroscope در معماری پیشنهادی |
| مقیاس متریک | Mimir و Thanos کامل با Object Storage در سناریوی پیشنهادی |

این‌ها گزینه‌های مطالعه و مقایسه‌اند، نه دستاورد نصب فعلی. eBPF ابزار مشاهده رفتار kernel با وابستگی به قابلیت‌های محیط لینوکس است؛ برای کار Docker Desktop و host باید محدودیت محیط را ارزیابی کرد.

---

## ۱۱. پرسش‌های احتمالی استاد/مخاطب — پاسخ کاربردی برای دفاع

**۱. مانیتورینگ با Observability چه فرقی دارد؟** مانیتورینگ پرسش‌های از پیش تعریف‌شده و آستانه‌ها را دنبال می‌کند؛ Observability امکان تحلیل وضعیت داخلی و پرسش اکتشافی با ترکیب سیگنال‌ها را فراهم می‌کند. مکمل‌اند.

**۲. چرا وقتی CPU کم است ممکن است سرویس کند باشد؟** انتظار I/O، DB lock، connection pool، cache، صف، DNS/TLS یا وابستگی دیگر. ابتدا Latency/RED، سپس Trace، Log و metریک وابستگی.

**۳. آیا داشتن Grafana یعنی مانیتورینگ داریم؟** نه. برای Dashboard باید منبع داده، جمع‌آوری قابل اعتماد و Query درست وجود داشته باشد؛ Grafana لایه UI و در صورت تنظیم Alert است.

**۴. Prometheus چه فرقی با Alertmanager دارد؟** Prometheus داده جمع می‌کند، نگه می‌دارد، query و rule را ارزیابی می‌کند. Alertmanager اعلان را گروه‌بندی، route، deduplicate، inhibit و silence می‌کند.

**۵. چرا Ping موفق ولی سایت خراب است؟** Ping فقط سطح ICMP را می‌سنجد. DNS، TLS، HTTP، status/content، API، DB و مسیر کسب‌وکار می‌توانند جداگانه خراب باشند.

**۶. چرا p95 از Average بهتر است؟** میانگین توزیع و کاربران کند را پنهان می‌کند. p95 نمایی از tail latency است؛ p99 برای tail شدیدتر. هر سه را با حجم ترافیک ببین.

**۷. آیا `up=1` یعنی سرویس سالم؟** فقط scrape موفق است. سلامت کسب‌وکار باید با probe، SLI و سناریو مستقل سنجیده شود.

**۸. تفاوت Zabbix با Prometheus؟** Zabbix مدیریت host، تجهیزات، template، trigger و هشدار زیرساختی یکپارچه‌تری دارد؛ Prometheus بر metrics زمان‌مند، pull، label، PromQL و اکوسیستم cloud-native تمرکز دارد. هیچ‌کدام مطلقاً برنده نیستند.

**۹. چرا هم Loki و هم Elasticsearch را نصب کردی؟** برای مقایسه رویکرد labelمحور و جست‌وجوی indexمحور روی سناریوی مشترک. در Production بر اساس نیاز یکی یا ترکیب قابل توجیه انتخاب می‌شود.

**۱۰. تفاوت Trace و Log؟** Trace ساختار مسیر و مدت عملیات را بیان می‌کند؛ Log جزئیات رخداد را. Trace ID پلی برای هم‌بستگی است.

**۱۱. اگر Jaeger داریم چرا OTel؟** Jaeger Backend trace است؛ OpenTelemetry استاندارد instrumentation/collection/transport است و وابستگی به Jaeger یا backend دیگری را کم می‌کند.

**۱۲. تفاوت APM و Infra؟** APM رفتار تراکنش و dependency برنامه را بررسی می‌کند؛ Infra منابع و وضعیت میزبان را. برای RCA هر دو مفیدند.

**۱۳. چرا از همه TSDBها هم‌زمان استفاده نکردی؟** Lab هدف مقایسه دارد. Prometheus ساده و بومی metric pull؛ VM مسیر سازگار با این اکوسیستم؛ InfluxDB سناریوهای سری زمانی؛ Thanos توسعه معماری Prometheus. ذخیره تکراری همه داده‌ها هزینه دارد.

**۱۴. آیا Thanos نگهداری چندساله فراهم کرده؟** Lab فقط Sidecar + Query دارد. LTS کامل به Object Storage، Store Gateway، Compactor و طراحی مناسب نیاز دارد.

**۱۵. آیا Sentry رسمی بالا آمده؟** خیر، پوشه sentry در عمل GlitchTip سازگار با Sentry SDK است. نقش Error Tracking را با استک سبک‌تر پوشش می‌دهد.

**۱۶. PRTG چرا در Docker نیست؟** مسیر مستند Windows/VM و محدودیت پلتفرم/لایسنس دارد. در گزارش Limited است، نه Complete.

**۱۷. چرا ۲۴ پوشه ولی ۲۵+ استک در گزارش؟** واحد شمارش فرق دارد؛ ۲۴ عنوان نصب شامل Demo و PRTG، ۲۳ مورد Docker و ۲۲ عنوان ابزار/پشته Docker به‌علاوه Demo. تعداد کانتینر یا اجزای داخلی معنای دیگری دارد.

**۱۸. آیا همه ابزارها همزمان اجرا شدند؟** معماری و اسکریپت اجرای موج‌دار وجود دارد؛ گزارش Complete را بر اساس مستندات توضیح می‌دهم، نه ادعای benchmark همزمان. استک‌های سنگین را به ظرفیت محیط وابسته می‌دانم.

**۱۹. Sampling چه خطر دارد؟** حجم و هزینه را کم می‌کند، ولی ممکن است Trace مهم حذف شود. راهبرد مبتنی بر خطا/latency و کنترل نرخ drop لازم است.

**۲۰. Cardinality چیست؟** تعداد سری‌های یکتا از ترکیب نام متریک و Label. شناسه یکتای درخواست یا کاربر در label باعث انفجار هزینه می‌شود.

**۲۱. MTTR و RCA چه هستند؟** MTTR متوسط زمان بازیابی طبق تعریف تیم؛ RCA تحلیل علت ریشه‌ای و عوامل مؤثر. Mitigation اثر را کم می‌کند و الزاماً RCA نهایی نیست.

**۲۲. آیا با قطع Collector برنامه حتماً قطع می‌شود؟** معمولاً نه، اما visibility و شواهد کم می‌شوند؛ بسته به رفتار buffering/backpressure حتی می‌تواند اثر جانبی داشته باشد. خود Collector باید پایش شود.

**۲۳. چرا shared-demo-app ساختی؟** هدف مشترک، وابستگی واقعی، بار و محیط قابل تکرار امکان مقایسه رویکردها را فراهم می‌کند؛ نه مقایسه عملکرد عددی بدون benchmark کنترل‌شده.

**۲۴. تفاوت SLO و SLA؟** SLO هدف داخلی قابل اندازه‌گیری؛ SLA توافق و تعهد بیرونی. Error budget سهم شکست مجاز نسبت به SLO است.

**۲۵. اگر بخواهی یک استک پیشنهاد بدهی؟** برای microservice کوچک، Prometheus/Grafana + یک log backend + یک trace backend + OTel و alert عملی. برای شبکه سازمانی Zabbix و probe بیرونی. انتخاب نهایی تابع workload، SLO، هزینه، تیم و امنیت است.

**۲۶. آیا این Lab Production-ready است؟** خیر؛ محلی و آموزشی است. برای Production باید TLS/RBAC، مدیریت secret، Storage/HA، داده حساس، ظرفیت، retention و تست recovery مستقل طراحی شود.

**۲۷. آیا AI علت خرابی را خودش پیدا می‌کند؟** AI می‌تواند فرضیه و خلاصه بسازد، نه تضمین علت. داده و کنترل انسانی برای تصمیم و عمل لازم‌اند.

**۲۸. Readiness و Liveness چه فرقی دارند؟** readiness آماده بودن برای دریافت ترافیک، liveness نشانه ادامه حیات/نیاز به restart؛ تنظیم نامناسب probe خودش به اختلال می‌انجامد.

**۲۹. اگر بعد از Deploy خطا بالا رفت، آیا Deploy مقصر است؟** هم‌زمانی شروع خوبی برای فرضیه است، نه اثبات. Trace، Log، dependency، نسخه و آزمایش rollback کنترل‌شده را بررسی می‌کنم.

**۳۰. چگونه ثابت می‌کنی یک استک کار می‌کند؟** اجرای container کافی نیست. Health معتبر، اتصال target/datasource، داده واقعی یا نمونه مستند و برای هر نقش نتیجه قابل مشاهده؛ در صورت کاربرد سناریوی هشدار و بازیابی، همراه گزارش آزمون.

### تمرین شخصی قبل از جلسه

بدون نگاه به جزوه در ۹۰ ثانیه توضیح بده: «درخواست کند → RED → Trace → Log → DB/Queue Metrics → Recovery». سپس تفاوت این زوج‌ها را شفاهی بیان کن: Zabbix/Prometheus، Blackbox/Kuma، Grafana/Prometheus، Loki/Elastic، Jaeger/OTel، SLI/SLO/SLA، GlitchTip/Sentry. اگر توانستی با مثال و بدون ادعای اجرا فراتر از مستندات جواب بدهی، آماده ارائه هستی.

---

# بخش دوم — متن دقیق و حرفه‌ای برای ارائه اسلایدبه‌اسلاید

## برنامه ۲۰ دقیقه‌ای

متن داخل نقل‌قول را بلند بگو؛ عبارت «نکته اجرا» راهنمای خودت است و نباید خوانده شود. زمان‌ها تقریبی‌اند و برای سرعت طبیعی و مکث کوتاه تنظیم شده‌اند. برای جا دادن جمله تشکر در ۲۰ دقیقه، ۸ ثانیه پایانی اسلاید ۲۶ را به اسلاید ۲۷ اختصاص داده‌ام. اگر استاد سؤال بین ارائه پرسید، جزئیات فنی را به ضمیمه ارجاع بده تا ریتم بخش اصلی حفظ شود.

| زمان | اسلایدها | هدف |
|---|---|---|
| ۰۰:۰۰–۰۴:۳۵ | ۱–۷ | مسئله، مبانی و معماری داده |
| ۰۴:۳۵–۰۶:۵۰ | ۸–۱۰ | پروژه عملی، Demo و نقشه ابزارها |
| ۰۶:۵۰–۱۰:۱۰ | ۱۱–۱۴ | Infrastructure، Synthetic و Metrics |
| ۱۰:۱۰–۱۴:۱۰ | ۱۵–۱۹ | Logs، Traces، OTel و APM |
| ۱۴:۱۰–۱۷:۳۵ | ۲۰–۲۳ | داشبورد، Alert، اجرا و سناریوی اختلال |
| ۱۷:۳۵–۲۰:۰۰ | ۲۴–۲۷ | Production، آینده، جمع‌بندی و تشکر |
| پس از ارائه | ۲۸–۴۳ | دفاع فنی در صورت پرسش |

---

## متن اصلی ارائه (اسلاید ۱ تا ۲۷)

### اسلاید ۱ — سامانه‌های مانیتورینگ و مشاهده‌پذیری
**زمان: ۰۰:۰۰ تا ۰۰:۲۵ | ۲۵ ثانیه**

> سلام و عرض ادب. من امین اتفاق هستم و موضوع ارائه من مانیتورینگ و مشاهده‌پذیری است. سؤال اصلی این است: وقتی سیستمی دچار اختلال می‌شود، چطور از کشف مشکل به شناخت علت و بازیابی سرویس برسیم؟ در کنار مبانی نظری، آزمایشگاه عملی MOLAB را معرفی می‌کنم.

**نکته اجرا:** مستقیم به مخاطب نگاه کن؛ عنوان را کلمه‌به‌کلمه تکرار نکن.

### اسلاید ۲ — فهرست ارائه
**زمان: ۰۰:۲۵ تا ۰۰:۳۵ | ۱۰ ثانیه**

> ابتدا مفاهیم و معماری داده، سپس آزمایشگاه و خانواده ابزارها را معرفی می‌کنم و با سناریوی اختلال جمع‌بندی می‌کنم.

**نکته اجرا:** این اسلاید فقط نقشه مسیر است؛ روی آن توقف نکن.

### اسلاید ۳ — وقتی سرویس کند می‌شود، چه می‌دانیم؟
**زمان: ۰۰:۳۵ تا ۰۱:۲۵ | ۵۰ ثانیه**

> فرض کنید کاربران از کندی یک API شکایت دارند، اما CPU سرور تنها بیست درصد است. آیا سیستم سالم است؟ لزوماً خیر؛ شاید دیتابیس به دلیل قفل یا کمبود اتصال کند شده باشد. اینجا تفاوت دو مفهوم روشن می‌شود. در مانیتورینگ از طریق شاخص‌های از پیش تعریف‌شده متوجه می‌شویم زمان پاسخ یا نرخ خطا افزایش یافته است. در مشاهده‌پذیری، با بررسی Trace، Log و سایر داده‌ها درباره علت این رفتار فرضیه می‌سازیم. این دو مکمل یکدیگرند. هدف نهایی کشف سریع‌تر اختلال، کاهش اثر آن و بازیابی قابل‌اطمینان سرویس است.

**نکته اجرا:** هنگام سؤال اول کمی مکث کن. واژه «فرضیه» مهم است؛ ابزار همیشه علت قطعی نمی‌دهد.

### اسلاید ۴ — تکامل مانیتورینگ تا AIOps
**زمان: ۰۱:۲۵ تا ۰۲:۱۰ | ۴۵ ثانیه**

> مانیتورینگ ابتدا بر شبکه و تجهیزات با Ping و SNMP متمرکز بود، بعد به CPU، حافظه و دیسک گسترش یافت. با پیچیده شدن برنامه‌ها، APM مطرح شد تا تراکنش، خطا و وابستگی‌ها دیده شوند. در معماری توزیع‌شده باید رفتار درخواست را در تمام مسیر دنبال کنیم؛ این نیاز زمینه Observability و سپس AIOps را ایجاد کرد. Black-box سلامت سرویس را از دید بیرونی و White-box وضعیت داخلی را نشان می‌دهد. همچنین داده می‌تواند به روش Pull خوانده شود یا به شکل Push به مقصد ارسال شود.

**نکته اجرا:** مسیر مراحل نمودار را از شبکه تا AIOps دنبال کن.

### اسلاید ۵ — چهار سیگنال اصلی مشاهده‌پذیری
**زمان: ۰۲:۱۰ تا ۰۳:۰۰ | ۵۰ ثانیه**

> Metrics مقادیر عددی زمان‌مند هستند؛ مانند نرخ خطا و زمان پاسخ. Logs توضیح می‌دهند چه رخدادی و با چه جزئیاتی اتفاق افتاده است. Traces مسیر درخواست را در سرویس‌های مختلف نشان می‌دهند؛ مثلاً مشخص می‌کنند فراخوانی دیتابیس چه مدت طول کشیده است. Profiling بررسی می‌کند کدام بخش کد بیشتر CPU یا حافظه مصرف کرده است. ارزش اصلی زمانی ایجاد می‌شود که سیگنال‌ها با هم مرتبط شوند: متریک افزایش خطا را نشان می‌دهد، Trace محل مشکل را مشخص می‌کند و Log شاهد خطا را ارائه می‌دهد. Profiling در این ارائه بخشی از مبانی نظری است.

**نکته اجرا:** چهار سؤال را به‌ترتیب برجسته کن: چقدر؟ چه اتفاقی؟ کجا؟ کدام کد؟

### اسلاید ۶ — شاخص‌هایی که سلامت سرویس را توضیح می‌دهند
**زمان: ۰۳:۰۰ تا ۰۳:۵۰ | ۵۰ ثانیه**

> چهار Golden Signal داریم: Latency برای زمان پاسخ، Traffic برای حجم تقاضا، Errors برای نرخ درخواست ناموفق و Saturation برای نزدیک شدن به محدودیت ظرفیت. برای API از RED، یعنی نرخ درخواست، خطا و مدت پاسخ، و برای منابع زیرساختی از USE، یعنی بهره‌برداری، اشباع و خطا استفاده می‌کنیم. میانگین زمان پاسخ به‌تنهایی کافی نیست. p95 نشان می‌دهد تقریباً ۹۵ درصد پاسخ‌ها در چه آستانه‌ای یا کمتر قرار می‌گیرند. Counter برای تعداد تجمعی، Gauge برای مقدار لحظه‌ای و Histogram برای توزیع زمان پاسخ مناسب است.

**نکته اجرا:** p95 را با «میانگین ۹۵ درصد درخواست‌ها» اشتباه نگیر.

### اسلاید ۷ — مسیر کامل داده از سرویس تا عملیات
**زمان: ۰۳:۵۰ تا ۰۴:۳۵ | ۴۵ ثانیه**

> ابتدا داده از سرور، برنامه، دیتابیس یا شبکه تولید می‌شود. Agent، Exporter، SDK یا Probe آن را جمع‌آوری می‌کند. در مرحله پردازش، مثلاً فیلدهای حساس حذف و Traceها نمونه‌برداری می‌شوند. داده متناسب با نوعش به مخزن متریک، لاگ یا Trace می‌رود. در نهایت Query، داشبورد و Alert روی آن قرار می‌گیرند و تیم عملیات تصمیم می‌گیرد. بنابراین Grafana، Prometheus و OpenTelemetry سه محصول با مسئولیت متفاوت‌اند. صف، Retry، کنترل حجم و Retention هم برای پایداری مسیر داده مهم هستند.

**نکته اجرا:** در این اسلاید معماری را مرحله به مرحله و با اشاره به فلش‌ها بگو.

### اسلاید ۸ — آزمایشگاه را روی Docker Desktop ساختم
**زمان: ۰۴:۳۵ تا ۰۵:۲۰ | ۴۵ ثانیه**

> بخش عملی پروژه من MOLAB است؛ آزمایشگاهی روی Windows و Docker Desktop برای نصب، اجرا و مقایسه ابزارها. در راهنمای نصب ۲۴ عنوان پوشه و سناریو داریم؛ ۲۳ مورد قابل اجرا با Docker، شامل Demo، و یک مورد PRTG با مسیر Windows یا ماشین مجازی. هر ابزار در پوشه مستقل، با Compose، تنظیمات، اسکریپت و راهنمای نصب مستند شده است. این ساختار امکان تکرار آزمایش را می‌دهد. Complete در گزارش یعنی Compose، اسکریپت و Smoke مستند؛ نه آماده بودن کامل برای Production.

**نکته اجرا:** تعداد پوشه‌ها را بگو، نه اینکه «۲۴ محصول مستقل کاملاً نصب شد».

### اسلاید ۹ — یک برنامه مشترک برای آزمون همه ابزارها
**زمان: ۰۵:۲۰ تا ۰۶:۱۰ | ۵۰ ثانیه**

> برای اینکه ابزارها را روی یک مسئله مشترک بررسی کنم، یک Demo App طراحی شده است. در این معماری، FastAPI برنامه اصلی، Nginx درگاه ورودی، PostgreSQL دیتابیس، Redis کش، RabbitMQ صف پیام و Worker پردازش‌کننده پس‌زمینه است. Load Generator هم بار آزمایشی ایجاد می‌کند. به این ترتیب، من یک محیط چندجزئی دارم که می‌توانم رفتار API، زیرساخت، کش، دیتابیس و صف را روی آن بررسی کنم. سرویس‌ها در شبکه مشترک molab_demo_net به ابزارهای منتخب دسترسی می‌دهند. این Demo مزیت مهمی دارد: به جای نصب ابزارها به‌صورت جدا از یک سناریو، می‌توانم کاربرد هر کدام را روی یک سیستم مشترک توضیح دهم.

**نکته اجرا:** از ورودی به وابستگی‌ها اشاره کن؛ لازم نیست همه پورت‌ها را بخوانی.

### اسلاید ۱۰ — نقشه ابزارها بر اساس مسئولیت
**زمان: ۰۶:۱۰ تا ۰۶:۵۰ | ۴۰ ثانیه**

> ابزارها را بر اساس نقش تقسیم کرده‌ام: Zabbix، Nagios و Netdata در لایه زیرساخت؛ Kuma و Blackbox برای دسترس‌پذیری؛ Prometheus، VictoriaMetrics، InfluxDB و Thanos در خانواده متریک؛ Loki، Elastic و Dozzle برای لاگ؛ Jaeger، Zipkin و Tempo برای Trace؛ SigNoz، Uptrace، SkyWalking و GlitchTip برای APM و خطا. Grafana لایه نمایش و OpenTelemetry لایه استاندارد انتقال داده است. برخی ابزارها رقیب، برخی مکمل و برخی زیرساخت لازم برای ابزار دیگر هستند.

**نکته اجرا:** سرعت بیان نام‌ها را طبیعی نگه دار؛ اسلایدهای بعدی کاربردشان را باز می‌کنند.

### اسلاید ۱۱ — پایش زیرساخت به چهار رویکرد
**زمان: ۰۶:۵۰ تا ۰۷:۴۰ | ۵۰ ثانیه**

> Zabbix سامانه متمرکز پایش سرورها و شبکه است که از مفاهیم Host، Item، Template و Trigger استفاده می‌کند. Nagios رویکرد کلاسیک Host و Service Check دارد و وضعیت را با Pluginهای مختلف ارزیابی می‌کند. Netdata برای مشاهده لحظه‌ای منابع و عیب‌یابی سریع مناسب است. PRTG ابزار سنسورمحور شبکه و زیرساخت است، اما در این پروژه فقط مسیر Windows آن مستند شده و نصب Docker کامل ندارد. نکته این است که CPU تنها شاخص سلامت نیست؛ زمان I/O، حافظه قابل استفاده، وضعیت شبکه و محدودیت دیتابیس هم می‌توانند نشانه مشکل باشند.

**نکته اجرا:** PRTG را واضح Limited معرفی کن.

### اسلاید ۱۲ — Synthetic Monitoring از نگاه کاربر
**زمان: ۰۷:۴۰ تا ۰۸:۲۵ | ۴۵ ثانیه**

> ممکن است برنامه داخل سرور زنده باشد، اما کاربر نتواند به آن دسترسی پیدا کند. برای همین Synthetic Monitoring اهمیت دارد. Blackbox Exporter یک Probe مانند HTTP، TCP یا ICMP اجرا می‌کند و نتیجه را به شکل متریک در اختیار Prometheus می‌گذارد؛ مثلاً موفقیت آزمون و مدت آن. Uptime Kuma محیط ساده‌تری برای ساخت Monitor، ثبت وضعیت، اعلان و Status Page دارد. این دو دید بیرونی می‌دهند، اما پاسخ موفق Health Endpoint تضمین نمی‌کند فرایند کامل کاربر، مثلاً پرداخت، بدون مشکل باشد.

**نکته اجرا:** تفاوت بین سلامت process و سلامت مسیر کاربر را برجسته کن.

### اسلاید ۱۳ — Prometheus و Exporterها
**زمان: ۰۸:۲۵ تا ۰۹:۲۰ | ۵۵ ثانیه**

> Prometheus یکی از اجزای اصلی معماری متریک است. در مدل Pull، دوره‌ای Endpointهای متریک را می‌خواند، داده را در TSDB ذخیره می‌کند و با PromQL آن را تحلیل می‌کنیم. Exporter داده هدف را در قالب مناسب فراهم می‌کند: Node Exporter منابع سیستم، cAdvisor داده کانتینرها، و Exporterهای PostgreSQL و Redis شاخص‌های دیتابیس و کش را ارائه می‌کنند. Grafana داده‌ها را نمایش می‌دهد. Prometheus شرط Alert را ارزیابی و Alertmanager اعلان را مدیریت و مسیریابی می‌کند. Retention تعریف‌شده در این آزمایشگاه برای Prometheus پانزده روز است. این چرخه از جمع‌آوری تا اقدام را کامل‌تر می‌کند.

**نکته اجرا:** اگر پرسش شد، `up` نتیجه scrape است و `probe_success` موفقیت هدف پروب.

### اسلاید ۱۴ — مقایسه چهار گزینه ذخیره و پرس‌وجوی متریک
**زمان: ۰۹:۲۰ تا ۱۰:۱۰ | ۵۰ ثانیه**

> چهار رویکرد داده زمانی بررسی شده‌اند. Prometheus ذخیره محلی، PromQL و ارزیابی Rule را کنار هم دارد. VictoriaMetrics با مسیر سازگار با اکوسیستم Prometheus و vmagent، گزینه ذخیره و جمع‌آوری متریک است. InfluxDB همراه Telegraf برای داده‌های سری زمانی مانند IoT نیز کاربرد دارد. Thanos معماری Prometheus را با Sidecar و Query توسعه می‌دهد و نمای پرس‌وجوی تجمیعی می‌سازد. در آزمایشگاه Thanos فقط Sidecar و Query دارد؛ اجزای نگهداری بلندمدت کامل و Object Storage پیاده نشده‌اند. انتخاب به مقیاس، مدل داده، retention و هزینه عملیات وابسته است.

**نکته اجرا:** مقایسه ویژگی‌هاست؛ برتری عملکردی عددی ادعا نکن.

### اسلاید ۱۵ — سه مسیر برای تحلیل Log
**زمان: ۱۰:۱۰ تا ۱۱:۰۰ | ۵۰ ثانیه**

> برای تحلیل لاگ سه رویکرد داریم. در Loki، Promtail لاگ‌ها را جمع می‌کند و از Grafana Explore و LogQL برای بررسی استفاده می‌کنیم. در Elastic Stack، Elasticsearch موتور ذخیره و جست‌وجو، Logstash پردازشگر و Kibana رابط تحلیل است. Dozzle سبک‌تر و برای مشاهده سریع لاگ زنده کانتینرهای Docker است، نه جایگزین نگهداری تاریخی. در طراحی حرفه‌ای، Log ساختاریافته حاوی زمان، سرویس، سطح خطا و Trace ID است. به این شکل وقتی درخواست کند را در Trace پیدا کنیم، می‌توانیم رخداد مرتبط را در Log جست‌وجو کنیم.

**نکته اجرا:** سه ابزار را بر اساس نقش توضیح بده؛ Dozzle را مخزن Log معرفی نکن.

### اسلاید ۱۶ — یک درخواست چگونه از چند سرویس عبور می‌کند؟
**زمان: ۱۱:۰۰ تا ۱۱:۴۵ | ۴۵ ثانیه**

> این نمودار شماتیک مسیر یک درخواست است. Trace شامل چند Span است و هر Span عملیات، مدت، والد و وضعیت را ثبت می‌کند. فرض کنید درخواست از API عبور کرده، به Redis مراجعه کرده و سپس Query دیتابیس انجام داده است. اگر بخش دیتابیس طولانی‌تر باشد، آن وابستگی را دقیق‌تر بررسی می‌کنیم. Trace ID شناسه مشترک مسیر است؛ با انتقال Context بین سرویس‌ها، درخواست قابل دنبال کردن می‌شود. برای Queue و Worker نیز Context Propagation ضروری است. این نمودار نمونه آموزشی است، نه اندازه‌گیری واقعی.

**نکته اجرا:** روی طول Spanها اشاره کن، اما عدد واقعی نسبت نده.

### اسلاید ۱۷ — سه مخزن تخصصی Trace در Lab
**زمان: ۱۱:۴۵ تا ۱۲:۳۰ | ۴۵ ثانیه**

> برای ذخیره و نمایش Trace سه Backend داریم. Jaeger مسیر درخواست و عملیات را در UI نشان می‌دهد. Zipkin نیز برای ثبت و جست‌وجوی Trace و Span کاربرد دارد. Tempo Backend تخصصی Trace در اکوسیستم Grafana است. در آزمایشگاه، Jaeger و Zipkin با داده نمونه بررسی می‌شوند و حافظه‌ای هستند؛ پس حفظ داده پس از Restart تضمین نمی‌شود. پورت‌های دریافت و UI برای جلوگیری از تداخل جدا شده‌اند. در محیط واقعی متناسب با نیاز معمولاً یک Backend Trace انتخاب می‌کنیم.

**نکته اجرا:** اگر پرسش شد، Jaeger و Zipkin حافظه‌ای و Tempo در طراحی production نیازمند storage پایدار است.

### اسلاید ۱۸ — OpenTelemetry برنامه را از backend مستقل می‌کند
**زمان: ۱۲:۳۰ تا ۱۳:۲۰ | ۵۰ ثانیه**

> OpenTelemetry استاندارد باز تولید، جمع‌آوری و ارسال Telemetry است، نه داشبورد یا پایگاه داده. برنامه با SDK یا Instrumentation خودکار داده تولید و با پروتکل OTLP ارسال می‌کند. Collector سه مسئولیت دارد: Receiver داده را دریافت می‌کند، Processor آن را مثلاً فیلتر، غنی یا Batch می‌کند و Exporter به Backend مقصد می‌فرستد. این جداسازی وابستگی برنامه به مخزن مشخص را کاهش می‌دهد. در MOLAB مسیر مستند ارسال Span تست از Collector به Jaeger وجود دارد. امکان ارسال به مقصدهای دیگر وابسته به کانفیگ است؛ اتصال همه Backendها را فرض نمی‌کنیم.

**نکته اجرا:** روی سه جزء Receiver، Processor و Exporter دست بگذار؛ این اسلاید کلید دفاع فنی است.

### اسلاید ۱۹ — چهار راه تحلیل رفتار برنامه و خطا
**زمان: ۱۳:۲۰ تا ۱۴:۱۰ | ۵۰ ثانیه**

> در سطح برنامه، APM عملکرد تراکنش‌ها، Latency، خطا و وابستگی سرویس‌ها را بررسی می‌کند. SigNoz با OpenTelemetry و ClickHouse رویکرد یکپارچه Metrics، Logs و Traces را ارائه می‌دهد. Uptrace بر تحلیل عملکرد و Traceهای سازگار با OpenTelemetry متمرکز است. Apache SkyWalking برای APM و Service Map کاربرد دارد. در پوشه Sentry، ابزار GlitchTip با SDKهای Sentry سازگار است. دلیل انتخاب آن سبک‌تر بودن استک نسبت به Sentry رسمی self-hosted بوده است. بنابراین نصب Sentry رسمی را ادعا نمی‌کنم؛ نقش مدیریت و بررسی خطا را با جایگزین سازگار پوشش داده‌ام.

**نکته اجرا:** این تفاوت دقیقاً مطابق گزارش پروژه است و اعتبار توضیحت را بالا می‌برد.

### اسلاید ۲۰ — Grafana نقطه ورود به بررسی داده‌هاست
**زمان: ۱۴:۱۰ تا ۱۴:۵۵ | ۴۵ ثانیه**

> Grafana امکان اتصال به Data Sourceهای مختلف و ساخت داشبورد را فراهم می‌کند. طراحی پیشنهادی من از وضعیت سرویس و Golden Signals شروع می‌شود، بعد به CPU، حافظه و کانتینر و سپس دیتابیس و صف می‌رسد. در Explore، متناسب با منابع متصل می‌توانیم به Log و Trace مرتبط برویم. در Lab منبع داده Prometheus تنظیم شده و منابع Log و Trace به استک‌های مربوطه وابسته‌اند. داشبورد خوب باید به یک سؤال عملیاتی جواب بدهد، نه اینکه صرفاً تعداد زیادی نمودار نمایش دهد.

**نکته اجرا:** پنل‌های اسلاید طرح پیشنهادی هستند؛ آن‌ها را اسکرین‌شات اجرای واقعی معرفی نکن.

### اسلاید ۲۱ — هشدار باید به اقدام مشخص منتهی شود
**زمان: ۱۴:۵۵ تا ۱۵:۴۵ | ۵۰ ثانیه**

> هشدار باید به اقدام منتهی شود. مثلاً شرط می‌گذاریم نرخ خطای پنج‌صد برای مدت مشخص از آستانه عبور کند و حجم نمونه کافی باشد. Prometheus شرط را ارزیابی و Alertmanager اعلان‌های مرتبط را گروه‌بندی و به مسئول مناسب می‌فرستد. در SRE، SLI شاخص اندازه‌گیری، SLO هدف داخلی و SLA تعهد قراردادی است. اگر SLO موفقیت ۹۹٫۹ درصد باشد، سهم مجاز خطا ۰٫۱ درصد درخواست‌های معتبر در آن پنجره است. پس از هشدار، اثر رخداد را کاهش می‌دهیم، بازیابی را اعتبارسنجی می‌کنیم و در Postmortem یاد می‌گیریم.

**نکته اجرا:** عدد ۹۹٫۹٪ مثال آموزشی است، نه SLO تأییدشده MOLAB.

### اسلاید ۲۲ — راه‌اندازی مرحله‌ای با Docker Compose
**زمان: ۱۵:۴۵ تا ۱۶:۳۵ | ۵۰ ثانیه**

> برای مدیریت وابستگی‌ها، Lab را مرحله‌ای اجرا می‌کنم. ابتدا Shared Demo بالا می‌آید تا شبکه مشترک ساخته شود. سپس Prometheus اجرا می‌شود و ابزارهای سبک‌تر مانند Exporterها، Zabbix، Blackbox، Jaeger و Kuma در موج‌های بعدی می‌آیند. Grafana، Loki، VictoriaMetrics و Thanos وابستگی‌های متناسب خود را دارند؛ OpenTelemetry بعد از Jaeger اجرا می‌شود و استک‌های سنگین مثل Elastic Stack، SigNoz و Uptrace در مراحل انتهایی قرار می‌گیرند. اسکریپت start-all اجرای موج‌دار را مستند می‌کند و هر پوشه هم امکان اجرای مستقل و Health Check دارد. این روش برای مدیریت RAM، پورت‌ها و قابلیت تکرار آزمایش اهمیت دارد.

**نکته اجرا:** اگر وقت کم است، فقط منطق Demo → Prometheus → Backendها → سنگین‌ها را بگو.

### اسلاید ۲۳ — سناریوی تشخیص کندی یا قطعی API
**زمان: ۱۶:۳۵ تا ۱۷:۳۵ | ۶۰ ثانیه**

> فرض کنیم API در Demo کند شده یا پاسخ نمی‌دهد. ابتدا مانند کاربر Kuma یا Blackbox را بررسی می‌کنم. سپس در Prometheus و Grafana، نرخ درخواست، خطا و Latency را می‌بینم. اگر کندی دیده شد، وضعیت منابع، دیتابیس و کش را در Zabbix، Netdata یا Exporterها بررسی می‌کنم. بعد یک Trace کند در Jaeger یا Tempo باز می‌کنم. اگر Span دیتابیس طولانی باشد، با شناسه Trace یا بازه زمانی به Loki، Kibana یا لاگ زنده Dozzle مراجعه می‌کنم و دنبال Timeout یا شاهد مرتبط می‌گردم. بعد از اقدام اصلاحی، دوباره همان Health Check و شاخص‌های اثر کاربر را می‌سنجم. این سناریو نشان می‌دهد چرا یک ابزار واحد برای همه مراحل کافی نیست و چرا ترکیب داده‌ها اهمیت دارد.

**نکته اجرا:** این سناریو آموزشی است؛ فقط اگر پیش از جلسه تمرین و شاهد آماده کرده‌ای دمو زنده انجام بده.

### اسلاید ۲۴ — از Lab تا Production چه تغییری لازم است؟
**زمان: ۱۷:۳۵ تا ۱۸:۲۰ | ۴۵ ثانیه**

> محیط فعلی آزمایشگاهی است. برای Production سه موضوع اساسی داریم: امنیت شامل TLS، کنترل دسترسی و حذف اطلاعات حساس؛ قابلیت اطمینان شامل دسترس‌پذیری بالای Collector و Backend، Storage پایدار و تست بازیابی؛ و هزینه شامل Cardinality، Sampling و مدت نگهداری. در Kubernetes و Cloud علاوه بر برنامه باید Node، Pod، Workload، Network، Storage و کنترل‌پلین را پایش کنیم. خود سیستم مانیتورینگ نیز باید تحت مانیتورینگ باشد، زیرا خرابی Collector می‌تواند بدون قطع سرویس، دید عملیاتی ما را از بین ببرد.

**نکته اجرا:** صریح بگو Lab برابر Production-ready نیست.

### اسلاید ۲۵ — AIOps بر پایه داده باکیفیت شکل می‌گیرد
**زمان: ۱۸:۲۰ تا ۱۹:۱۰ | ۵۰ ثانیه**

> مسیر توسعه آینده AIOps است. با داده تاریخی می‌توان رفتار غیرعادی را نسبت به Baseline پیدا کرد، هشدارهای مرتبط را در یک Incident گروه‌بندی کرد و نیاز ظرفیت آینده را تخمین زد. مدل‌های زبانی همراه RAG می‌توانند مستندات و Runbookها را بازیابی، Incident را خلاصه و فرضیه RCA پیشنهاد کنند. اما هوش مصنوعی جای شواهد و تصمیم مهندسی را نمی‌گیرد و به داده باکیفیت نیاز دارد. برای اقدام‌هایی مثل Restart و Scale باید دسترسی محدود، تأیید انسانی و Audit در نظر گرفته شود. این‌ها پیشنهاد توسعه آینده‌اند، نه استک اجراشده.

**نکته اجرا:** از ارائه به‌عنوان قابلیت پیاده‌شده خودداری کن؛ روی چشم‌انداز تأکید کن.

### اسلاید ۲۶ — جمع‌بندی و انتخاب ابزار
**زمان: ۱۹:۱۰ تا ۱۹:۵۲ | ۴۲ ثانیه**

> هیچ ابزار واحدی برای همه نیازهای مانیتورینگ بهترین نیست. برای زیرساخت Zabbix و Netdata، برای Metrics و داشبورد Prometheus و Grafana، برای Log و Trace Backendهای متناسب و برای عملکرد برنامه APM را داریم. هدف MOLAB بررسی این رویکردها در محیطی مشترک، مستند و قابل تکرار بود. مانیتورینگ مشکل را آشکار می‌کند، مشاهده‌پذیری به تحلیل علت با شواهد کمک می‌کند و عملیات قابلیت اطمینان مسیر بازیابی و یادگیری را مدیریت می‌کند. این ترکیب ارزش اصلی مانیتورینگ مدرن است.

**نکته اجرا:** جمله پایانی را با مکث و اطمینان بگو.

### اسلاید ۲۷ — سپاس از توجه شما
**زمان: ۱۹:۵۲ تا ۲۰:۰۰ | ۸ ثانیه**

> از توجه شما سپاسگزارم. خوشحال می‌شوم به پرسش‌های فنی درباره معماری، ابزارها و پیاده‌سازی پروژه پاسخ دهم.

**نکته اجرا:** اینجا ارائه اصلی تمام شده است. تنها در صورت درخواست، ضمیمه را باز کن.

---

## متن آماده برای اسلایدهای ضمیمه (۲۸ تا ۴۳)

این اسلایدها زمان ارائه اصلی را افزایش نمی‌دهند. در پرسش و پاسخ، حسب نوع سؤال مستقیماً به اسلاید مرتبط برو. متن هر اسلاید حدود ۲۰ تا ۴۰ ثانیه است و می‌توان آن را مستقل توضیح داد.

### اسلاید ۲۸ — ساختار واقعی مخزن Monitoring

> این تصویر، ساختار واقعی پوشه‌های پروژه من را نشان می‌دهد. ابزارها جداگانه سازمان‌دهی شده‌اند تا Compose، تنظیمات و دستورهای اجرایی هر ابزار مستقل و قابل نگهداری باشد. پوشه Shared Demo بستر آزمون مشترک، scripts مسیر خودکارسازی و docs و reports بخش مستندات هستند. این تصویر شاهد ساختار مخزن است؛ وضعیت اجرای هر ابزار را باید از Health Check و گزارش همان ابزار بررسی کنیم.

**مناسب برای سؤال:** پروژه دقیقاً چه ساختاری دارد و چطور قابل تکرار شده است؟

### اسلاید ۲۹ — محیط اجرایی و ظرفیت فاز صفر

> قبل از اجرا، ظرفیت CPU، RAM، فضای دیسک و وضعیت Docker بررسی شد. این اعداد مربوط به گزارش تاریخی فاز صفر هستند. همان‌طور که می‌بینید، میزبان ۱۴ هسته و ۲۰ پردازنده منطقی و حدود ۶۴ گیگابایت حافظه کل داشته است؛ البته حافظه آزاد در زمان گزارش کمتر از ظرفیت کل بوده. حجم Image و Volume نیز قابل توجه بوده است. به همین دلیل اجرای موج‌دار و شبکه‌های ایزوله اهمیت پیدا می‌کنند.

**مناسب برای سؤال:** آیا همه استک‌ها را می‌توان هم‌زمان روی یک لپ‌تاپ اجرا کرد؟

### اسلاید ۳۰ — مرجع دسترسی: Demo و زیرساخت

> در این اسلاید پورت‌های Host برای دسترسی محلی قرار گرفته‌اند. Demo روی API و Nginx Health Endpoint دارد و PostgreSQL، Redis و RabbitMQ وابستگی‌های مشترک هستند. Zabbix با Web UI و Agent، Nagios با رابط کلاسیک و Netdata با نمودار لحظه‌ای بررسی می‌شوند. PRTG از این نقشه Docker خارج است. اطلاعات ورود عمداً در ارائه قرار نگرفته‌اند و در فایل تنظیمات Lab مدیریت می‌شوند.

**مناسب برای سؤال:** چطور به محیط‌ها وارد می‌شوی یا سلامت Demo را بررسی می‌کنی؟

### اسلاید ۳۱ — مرجع دسترسی: Metrics و Uptime

> پورت ۲۹۰۹۰ مربوط به Prometheus است و Targets در آن وضعیت scrape را نشان می‌دهد. Alertmanager روی پورت جداست. Blackbox نتیجه آزمون بیرونی، Exporterهای دیتابیس متریک PostgreSQL و Redis و cAdvisor داده کانتینر را فراهم می‌کنند. Grafana با Datasource به داده دسترسی پیدا می‌کند و Kuma دارای مانیتور مستقل است. برای اثبات عملکرد، علاوه بر بازشدن UI باید متریک معتبر و Target قابل دسترس دیده شود.

**مناسب برای سؤال:** چگونه ثابت می‌کنی Prometheus داده جمع می‌کند؟

### اسلاید ۳۲ — مرجع دسترسی: ذخیره‌سازی و Log

> این جدول تفاوت مسیرهای داده را مشخص می‌کند. VictoriaMetrics، InfluxDB و Thanos در خانواده داده زمانی و پرس‌وجوی متریک قرار می‌گیرند. Loki و Elastic برای تحلیل لاگ و Dozzle برای نمایش زنده هستند. در هر کدام Health Check و مشاهده داده اهمیت دارد. در Thanos نگهداری بلندمدت کامل وجود ندارد؛ Elastic نیز در Lab تک‌گره و با تنظیمات امنیتی آزمایشگاهی است.

**مناسب برای سؤال:** نقش هر Backend چیست و محدودیت اجرا کجاست؟

### اسلاید ۳۳ — مرجع دسترسی: Tracing و Pipeline

> OTLP می‌تواند از gRPC یا HTTP استفاده کند؛ چون چند Backend در Lab وجود دارد، پورت‌های Host آن‌ها برای جلوگیری از تداخل متفاوت است. Jaeger و Zipkin با storage حافظه‌ای و داده نمونه بررسی می‌شوند و Tempo از Grafana قابل تحلیل است. OpenTelemetry Collector داده تست را به Jaeger می‌فرستد. این تفاوت مهم است: Collector مسیر انتقال را می‌سازد و Backend داده Trace را نگه می‌دارد.

**مناسب برای سؤال:** چرا پورت OTLP هر ابزار متفاوت است یا OTel کجا قرار می‌گیرد؟

### اسلاید ۳۴ — مرجع دسترسی: APM و Error Tracking

> SigNoz بر مبنای OpenTelemetry و ClickHouse است و Uptrace در پیاده‌سازی مستند از ClickHouse، PostgreSQL و Redis استفاده می‌کند. SkyWalking بخش OAP و UI دارد. GlitchTip برای ثبت خطا با SDK سازگار Sentry طراحی شده است. استک‌های سنگین ممکن است زمان راه‌اندازی بیشتری نیاز داشته باشند؛ برای مثال SigNoz باید قبل از دمو کاملاً آماده شود. برای پنج ابزار اضافه‌شده، نسخه دقیق در راهنمای مادر ارائه نشده و نسخه حدس نمی‌زنم.

**مناسب برای سؤال:** معماری داخلی APMها چیست و چرا GlitchTip انتخاب شد؟

### اسلاید ۳۵ — مقایسه عملی منابع و پیچیدگی

> این اعداد تخمین مصرف RAM در مستندات Lab هستند، نه Benchmark رسمی. ابزارهایی مثل Kuma و Blackbox سبک‌ترند، درحالی‌که Elastic و SigNoz به دلیل اجزای بیشتر و موتورهای ذخیره‌سازی سنگین‌ترند. مصرف واقعی به حجم ingest، retention و query وابسته است. برای همین استک‌های سنگین را جداگانه اجرا می‌کنم و این اعداد را ظرفیت تضمین‌شده برای Production نمی‌دانم.

**مناسب برای سؤال:** کدام ابزار سبک‌تر یا سنگین‌تر است؟

### اسلاید ۳۶ — مقایسه قابلیت‌ها: Infra، Synthetic و Metrics

> در این دسته، ابزارها از نظر مسئولیت متفاوت‌اند. Zabbix، Nagios و Netdata منابع و وضعیت زیرساخت را می‌سنجند؛ Kuma و Blackbox از بیرون سرویس را آزمایش می‌کنند. Prometheus، VictoriaMetrics و InfluxDB داده زمانی را پردازش می‌کنند و Thanos معماری پرس‌وجوی Prometheus را گسترش می‌دهد. Grafana لایه نمایش و Exporter لایه آماده‌سازی داده است. بنابراین مقایسه باید میان ابزارهای هم‌نقش انجام شود.

**مناسب برای سؤال:** چرا هم Zabbix و هم Prometheus یا چند TSDB داری؟

### اسلاید ۳۷ — مقایسه قابلیت‌ها: Logs، Traces و APM

> Loki و Elastic مخازن لاگ‌اند، اما Dozzle رابط مشاهده زنده است. Jaeger، Zipkin و Tempo Trace Backend هستند؛ OpenTelemetry Backend نیست و دریافت و انتقال استاندارد را انجام می‌دهد. SigNoz و Uptrace و SkyWalking رفتار برنامه را در سطح APM بررسی می‌کنند. GlitchTip نیز Error Tracking را پوشش می‌دهد. استفاده هم‌زمان از همه در Production می‌تواند هزینه داده تکراری و نگهداری را افزایش دهد.

**مناسب برای سؤال:** تفاوت OTel، Jaeger و APM چیست؟

### اسلاید ۳۸ — نقشه معماری پیشنهادی برای محیط واقعی

> اگر پروژه فقط سرور و شعبه داشته باشد، Zabbix با Agent و Proxy رویکرد مناسبی است. در Microservice و Docker، ترکیب متریک، لاگ، Trace و Collector استاندارد کاربرد بیشتری پیدا می‌کند. در Kubernetes باید وضعیت Node، Pod، Workload و کنترل‌پلین نیز پوشش داده شود. در مقیاس سازمانی، HA، storage بلندمدت، collector محلی و محدودیت شبکه مهم هستند. این‌ها پیشنهاد معماری بر اساس نیازند، نه ادعای اجرای همه این محیط‌ها در MOLAB.

**مناسب برای سؤال:** در یک پروژه واقعی چه استکی پیشنهاد می‌دهی؟

### اسلاید ۳۹ — معیار پذیرش، پشتیبان‌گیری و بازیابی

> نصب موفق صرفاً به معنی Running بودن کانتینر نیست. ابتدا محیط و وابستگی‌ها بررسی، بعد Compose و اسکریپت اجرا می‌شوند. سپس Health Check، مشاهده داده و در صورت کاربرد سناریوی Alert بررسی می‌شود. Backup باید متناسب با نوع ذخیره‌سازی باشد؛ برای نمونه Demo از pg_dump استفاده می‌کند. معیارهای کامل DoD در برنامه اجرا آمده‌اند، اما گزارش Complete لزوماً به معنی تأیید مستقل تمام آزمون‌ها نیست.

**مناسب برای سؤال:** معیار کامل بودن پروژه چیست و اگر داده از بین برود چه می‌کنی؟

### اسلاید ۴۰ — گزینه‌های خارج از Lab فعلی

> ابزارهایی مانند Datadog، Dynatrace، New Relic، Splunk و برخی سرویس‌های Cloud در کاتالوگ بازار بررسی شده‌اند. دلیل جداسازی آن‌ها نیاز به حساب ابری، مدل تجاری، هزینه و یا استک سنگین‌تر است. ابزارهای eBPF و Profiling هم نیازمندی محیطی خود را دارند. هیچ‌کدام از این گروه به عنوان نصب کامل در Lab شمرده نشده‌اند. برای انتخاب باید هزینه، کنترل داده، وابستگی به فروشنده و توان تیم را مقایسه کرد.

**مناسب برای سؤال:** چرا ابزارهای معروف بازار را نصب نکردی؟

### اسلاید ۴۱ — دامنه‌های مانیتورینگ فراتر از سرور

> مانیتورینگ فقط CPU و RAM نیست. برای امنیت باید رخدادهای دسترسی و Audit، برای تجربه کاربر RUM و Synthetic، و برای کسب‌وکار شاخص‌هایی مانند موفقیت پرداخت را بررسی کنیم. در هوش مصنوعی کیفیت داده، Drift و Latency اهمیت دارند. در Cloud و Container هم سلامت Workload، شبکه و Storage مطرح است. این اسلاید نقشه دامنه‌های طراحی است و پیاده‌سازی تمام موارد را در Lab ادعا نمی‌کند.

**مناسب برای سؤال:** آیا با این ابزارها تمام حوزه‌های مانیتورینگ را پوشش داده‌ای؟

### اسلاید ۴۲ — پرسش‌های رایج در جلسه

> سه خطای رایج این است که Ping را معادل سلامت کامل بدانیم، فقط Average را برای Latency بررسی کنیم و Collector را خارج از پایش بگذاریم. Ping فقط یک لایه اتصال را می‌سنجد؛ p95 وضعیت انتهای توزیع را بهتر نشان می‌دهد و خرابی Collector ممکن است دید ما را قطع کند. Sampling و Cardinality را نیز باید برای کنترل حجم داده طراحی کرد، بدون اینکه شواهد ضروری از دست بروند.

**مناسب برای سؤال:** مفاهیم کلیدی Operational Monitoring چیست؟

### اسلاید ۴۳ — مراجع پروژه و مطالعات تکمیلی

> برای مستندات اجرا، راهنمای نصب مادر و فایل‌های هر پوشه مرجع هستند. گزارش نهایی، فایل Access و کاتالوگ وضعیت ابزارها و محدودیت‌ها را مشخص می‌کنند. جدول مقایسه نیز مبنای توضیح تقریبی منابع است. در بخش نظری، مستندات Google SRE، OpenTelemetry، Prometheus، Grafana، Elastic و Kubernetes از مراجع مطالعاتی راهنمای جامع هستند. تفکیک منابع نظری از گزارش اجرا باعث می‌شود ادعاهای فنی دقیق و قابل دفاع باقی بمانند.

**مناسب برای سؤال:** منابع، مدارک و مستندات اجرای پروژه چه هستند؟

---

## قبل از ارائه — چک نهایی ۵ دقیقه‌ای

- پاورپوینت را از ابتدا تا اسلاید ۲۷ مرور کن و زمان بگیر. اسلایدهای ۲۸ تا ۴۳ فقط برای پرسش و پاسخ هستند.
- سه تفاوت مهم را بدون نگاه توضیح بده: Monitoring/Observability، Prometheus/Grafana، OTel/Jaeger.
- سه محدودیت مستند پروژه را به یاد داشته باش: PRTG محدود، GlitchTip جایگزین Sentry رسمی و Thanos بدون Object Storage LTS.
- قبل از نمایش زنده UI، Health Check و داده نمونه را از پیش بررسی کن. اگر آماده نیست، به جای باز کردن صفحات خراب، سناریوی شماتیک اسلاید ۲۳ را بیان کن.
- عبارت‌های دقیق و حرفه‌ای استفاده کن: «طبق گزارش مستند»، «در این سناریوی آزمایشگاهی»، «معماری پیشنهادی»، «هم‌بستگی یک فرضیه است نه اثبات».
- ارائه را با اثر بر کاربر، رفتار سیستم و تصمیم عملیاتی شروع و تمام کن؛ نام ابزارها هدف نهایی نیستند.

## مراجع این جزوه

- پاورپوینت نهایی ۴۳ اسلایدی MOLAB (مبنای ترتیب و متن گفتاری)
- `monitoring_observability_presentation_fa.pptx` و `rahnamaye_jame_monitoring_fa.docx` (مبانی نظری و دامنه موضوع)
- `INSTALLATION-MASTER-GUIDE.md`، `ACCESS.md` (نسخه، پورت، Smoke و محدودیت‌های عملی)
- `FINAL-REPORT.md`، `MONITORING-CATALOG.md` و `MASTER-MONITORING-GUIDE.md` (وضعیت و نقش ابزارها)
- `README.md`، `PHASE0-ENVIRONMENT-REPORT.md` و `EXECUTION-PLAN.md` (فرایند اجرا و محیط)
- `COMPARISON.md` (برآورد منابع و مقایسه؛ نه benchmark)
- تصویر درخت پوشه‌های پروژه (ساختار مخزن، نه شاهد وضعیت زنده)

**برای مطالعه بیشتر، مراجع معرفی‌شده در سند نظری:** [Google SRE — Monitoring Distributed Systems](https://sre.google/sre-book/monitoring-distributed-systems/)، [OpenTelemetry Documentation](https://opentelemetry.io/docs/)، [Prometheus Documentation](https://prometheus.io/docs/)، [Grafana Documentation](https://grafana.com/docs/)، [Elastic Documentation](https://www.elastic.co/docs)، [Kubernetes Documentation](https://kubernetes.io/docs/). این لینک‌ها مراجع پیشنهادی‌اند؛ وضعیت پروژه از اسناد ارسالی استخراج شده است.
