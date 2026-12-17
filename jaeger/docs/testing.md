# تست — Jaeger

1. `.\scripts\health-check.ps1` — لیست service در API
2. UI → Search → Service `molab-trace-generator`
3. پس از فعال‌سازی OTel Collector، service همچنان باید trace داشته باشد (از طریق collector)

| سناریو | انتظار |
|---|---|
| UI `/` | 200 |
| `/api/services` | شامل `molab-trace-generator` |
| Trace در UI | span `lab-checkout-flow` |