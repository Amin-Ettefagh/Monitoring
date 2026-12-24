# MOLAB — آدرس‌ها و Credentialها (Lab)

> **Lab only.** این‌ها پیش‌فرض محلی هستند؛ قبل از هر استفاده غیرآزمایشگاهی عوض کنید.  
> نسخهٔ نمونه برای Git: [`ACCESS.example.md`](./ACCESS.example.md)  
> همه UIها روی `127.0.0.1` bind شده‌اند.  
> راهنمای نصب: [`docs/fa/INSTALLATION-MASTER-GUIDE.md`](./docs/fa/INSTALLATION-MASTER-GUIDE.md) · [`docs/en/INSTALLATION-MASTER-GUIDE.md`](./docs/en/INSTALLATION-MASTER-GUIDE.md)  
> کاتالوگ: [`docs/fa/MONITORING-CATALOG.md`](./docs/fa/MONITORING-CATALOG.md)  
> استارت موج‌دار: `.\scripts\start-all.ps1`  
> اعمال لاگین و داشبورد نمونه: `.\scripts\setup-demo.ps1`

## لاگین نمایش

| فیلد | مقدار |
|---|---|
| کاربر | `amin` |
| رمز | `154@Amin` |
| داشبورد نمونه | http://127.0.0.1:23000/d/molab-demo-showcase |
| برنامه دمو | http://127.0.0.1:28081 |

ابزارهایی که ورود ایمیلی دارند (SigNoz، Uptrace، GlitchTip) با `amin@molab.local` و همان رمز وارد می‌شوند. Prometheus، Jaeger، Zipkin، Kibana و SkyWalking ورود داخلی ندارند.

## Demo و زیرساخت

| ابزار | آدرس | کاربر | رمز / توکن |
|---|---|---|---|
| Demo API | http://127.0.0.1:28000 | — | — |
| Demo Nginx | http://127.0.0.1:28081 | — | — |
| Demo RabbitMQ | http://127.0.0.1:25672 | `amin` | `154@Amin` |
| Demo Postgres | `127.0.0.1:25433` | `demo_user` | `ChangeMe_Demo_Pg_2026!` |
| Demo Redis | `127.0.0.1:26379` | — | `ChangeMe_Demo_Redis_2026!` |

## مانیتورینگ کلاسیک / Metrics / Infra

| ابزار | آدرس | کاربر | رمز / توکن |
|---|---|---|---|
| **Zabbix** | http://127.0.0.1:28080 | `amin` | `154@Amin` |
| Zabbix Server | `127.0.0.1:28051` | — | — |
| **Prometheus** | http://127.0.0.1:29090 | — | بدون auth |
| Alertmanager | http://127.0.0.1:29093 | — | بدون auth |
| cAdvisor | http://127.0.0.1:28082 | — | بدون auth |
| **Blackbox** | http://127.0.0.1:29115 | — | بدون auth |
| **Grafana** | http://127.0.0.1:23000 | `amin` | `154@Amin` |
| **Uptime Kuma** | http://127.0.0.1:23001 | `amin` | `154@Amin` |
| **VictoriaMetrics** | http://127.0.0.1:8428 | — | بدون auth |
| **InfluxDB** | http://127.0.0.1:8086 | `amin` | `154@Amin` |
| Influx Token | — | — | `molab-influx-lab-token-change-me-32chars` |
| **Nagios** | http://127.0.0.1:28087/nagios/ | `amin` | `154@Amin` |
| **Thanos Query** | http://127.0.0.1:29091 | — | بدون auth |
| Thanos Sidecar | HTTP `:29095` · gRPC `:29094` | — | — |
| **Netdata** | http://127.0.0.1:28199 | `amin` | `154@Amin` |
| Postgres Exporter | http://127.0.0.1:29187/metrics | — | — |
| Redis Exporter | http://127.0.0.1:29121/metrics | — | — |

## Logs / Tracing / APM / Errors

| ابزار | آدرس | کاربر | رمز / توکن |
|---|---|---|---|
| **Loki** | http://127.0.0.1:23100 | — | از Grafana |
| **Jaeger** | http://127.0.0.1:16686 | — | بدون auth |
| **Zipkin** | http://127.0.0.1:9411 | — | بدون auth |
| **Grafana Tempo** | http://127.0.0.1:23200 | — | OTLP `:24347`/`:24348` |
| **OTel Collector** | OTLP `:24417` / `:24418` | — | — |
| **Elasticsearch** | http://127.0.0.1:29200 | — | security خاموش |
| **Kibana** | http://127.0.0.1:25601 | — | بدون auth |
| **SigNoz** | http://127.0.0.1:23301 | `amin@molab.local` | `154@Amin` |
| **Uptrace** | http://127.0.0.1:23431 | `amin@molab.local` | `154@Amin` |
| **Sentry (GlitchTip)** | http://127.0.0.1:28088 | `amin@molab.local` | `154@Amin` |
| **SkyWalking UI** | http://127.0.0.1:28091 | — | بدون auth |
| SkyWalking OAP | HTTP `:28090` · gRPC `:28180` | — | — |
| **Dozzle** | http://127.0.0.1:28089 | `amin` | `154@Amin` |

## بدون Docker رسمی

| ابزار | وضعیت |
|---|---|
| **PRTG** | فقط Windows/VM — `prtg/docs/installation.md` |
| Datadog / New Relic / Dynatrace / Splunk Cloud | SaaS — ببینید `MONITORING-CATALOG.md` |

## استارت همه

```powershell
.\scripts\start-all.ps1
.\scripts\setup-demo.ps1
```
