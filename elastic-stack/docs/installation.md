# نصب و اجرای Elastic Stack (ELK)

## معرفی

Elasticsearch 8.x تک‌گره، Kibana، Logstash؛ Filebeat اختیاری با profile `shipper`.

## پیش‌نیاز

- Docker Compose v2+
- RAM **2.5–4 GB** برای ES+Kibana+Logstash
- Disk **5+ GB** (Image و data)
- اختیاری: `molab_demo_net` برای ingest از Demo

## Imageها (8.15.3)

| سرویس | Image |
|---|---|
| elasticsearch | `docker.elastic.co/elasticsearch/elasticsearch:8.15.3` |
| kibana | `docker.elastic.co/kibana/kibana:8.15.3` |
| logstash | `docker.elastic.co/logstash/logstash:8.15.3` |
| filebeat | `docker.elastic.co/beats/filebeat:8.15.3` (profile shipper) |

## پورت‌ها

| Host | سرویس |
|---|---|
| 29200 | Elasticsearch HTTP |
| 25601 | Kibana |
| 25044 | Logstash Beats |
| 25000 | Logstash TCP JSON |

## `.env`

`ES_JAVA_OPTS`, `LS_JAVA_OPTS`, پورت‌ها، `DEMO_NETWORK`

امنیت Lab: `xpack.security.enabled=false` در compose.

## نصب

```powershell
cd elastic-stack
Copy-Item .env.example .env
.\scripts\start.ps1
```

با جمع‌آور لاگ container:

```powershell
.\scripts\start.ps1 -WithShipper
.\scripts\health-check.ps1
```

## UI

http://127.0.0.1:25601 — بدون login امنیتی در Lab

## Smoke

```powershell
Invoke-RestMethod "http://127.0.0.1:29200/_cluster/health?pretty"
```

تست ingest JSON (در صورت نصب `nc`):

```powershell
'{"message":"molab test","level":"info"}' | nc -w1 127.0.0.1 25000
```

Data View در Kibana: `molab-logs-*`

## توقف

```powershell
.\scripts\stop.ps1
```

## مشکلات

- Pull بزرگ Image — صبر یا retry
- ES yellow/red: heap یا disk watermark

## وضعیت Lab

**Limited** — pull/health — [`ACCESS.md`](../../ACCESS.md)

## DoD

- [ ] cluster yellow یا green
- [ ] Kibana status available
- [ ] حداقل یک رویداد در index

[`INSTALLATION-MASTER-GUIDE.md`](../../INSTALLATION-MASTER-GUIDE.md)