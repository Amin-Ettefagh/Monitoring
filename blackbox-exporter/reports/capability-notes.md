# Capability Notes — Blackbox Exporter

| قابلیت | وضعیت | توضیح |
|---|---|---|
| HTTP(S) probe | ✅ | ماژول `http_2xx` |
| TCP / ICMP | ⚪ آماده | ماژول نمونه در config قابل افزودن |
| TLS certificate expiry | ✅ | متریک `probe_ssl_earliest_cert_expiry` در صورت HTTPS |
| DNS validation | Partial | وابسته به resolver داخل container |
| Multi-target dashboard | ❌ | نیاز Grafana + Prometheus |
| Authentication headers | Partial | قابل افزودن در `blackbox.yml` |

Blackbox **جایگزین** مانیتورینگ متریک داخلی اپ نیست؛ برای **دسترسی شبکه‌ای** و SLO uptime مناسب است.