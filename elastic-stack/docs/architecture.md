# معماری Elastic Stack در Lab

## نقش هر سرویس

| سرویس | نقش | پورت Host |
|---|---|---|
| Elasticsearch 8.15.3 | ذخیره و جستجوی لاگ/رویداد | `127.0.0.1:29200` |
| Kibana 8.15.3 | UI، Discover، Dashboard | `127.0.0.1:25601` |
| Logstash 8.15.3 | Ingest (Beats + TCP/JSON) | `25044` / `25000` |
| Filebeat (اختیاری) | جمع‌آوری لاگ کانتینرهای Demo | — |

## شبکه

- `molab_elastic_net` — ارتباط داخلی ELK
- `molab_demo_net` (external) — دسترسی Logstash/Filebeat به نام سرویس‌های Demo

## محدودیت منابع (سخت)

- ES: heap `512m`، `mem_limit` حدود `1g`
- Logstash: heap `256m`
- Kibana: حداکثر `768M`

## جریان داده

```text
molab-demo-api/nginx (stdout)
        │  Docker logs
        ▼
   [Filebeat shipper] ──beats──► Logstash ──► Elasticsearch ◄── Kibana
        │
   اپلیکیشن دیگر ──TCP JSON :25000──► Logstash
```

## امنیت Lab

`xpack.security.enabled=false` — فقط برای آزمایشگاه. در Production TLS + نقش کاربری فعال شود.