# Install elastic-stack — MOLAB Lab (English)

> Persian twin: [`installation.md`](./installation.md) · Master guide: [`docs/en/INSTALLATION-MASTER-GUIDE.md`](../../docs/en/INSTALLATION-MASTER-GUIDE.md) · Credentials: [`ACCESS.example.md`](../../ACCESS.example.md)

## 1) Intro

Single-node Elasticsearch + Kibana + Logstash; optional Filebeat via profile `shipper`. xpack security is **disabled** for lab.



## 2) Prerequisites

| Resource | Lab value |
| --- | --- |
| RAM | **2.5–4 GB** |
| Disk | **5+ GB** images and data |
| Ports | `29200`, `25601`, `25044`, `25000` |
| Network | `molab_demo_net` (optional for ingest) |

## 3) Pinned images

| Service | Image |
| --- | --- |
| elasticsearch | docker.elastic.co/elasticsearch/elasticsearch:8.15.3 |
| kibana | docker.elastic.co/kibana/kibana:8.15.3 |
| logstash | docker.elastic.co/logstash/logstash:8.15.3 |
| filebeat | docker.elastic.co/beats/filebeat:8.15.3 |

## 4) `.env`

```powershell
cd elastic-stack
Copy-Item .env.example .env
```

| Variable | Default / role |
| --- | --- |
| ES_HTTP_PORT | 29200 |
| KIBANA_PORT | 25601 |
| LOGSTASH_BEATS_PORT | 25044 |
| LOGSTASH_TCP_JSON_PORT | 25000 |
| ES_JAVA_OPTS | -Xms512m -Xmx512m |
| LS_JAVA_OPTS | -Xms256m -Xmx256m |

## 5) Start / Stop / Health

```text
start.ps1 / start.ps1 -WithShipper / health-check.ps1 / stop.ps1
```

```powershell
cd ..\shared-demo-app
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 }

cd ..\elastic-stack
if (Test-Path .\scripts\start.ps1) { .\scripts\start.ps1 } else { docker compose up -d }
if (Test-Path .\scripts\health-check.ps1) { .\scripts\health-check.ps1 }
```

## 6) URLs and credentials

| Service | Address | User | Password / auth |
| --- | --- | --- | --- |
| Kibana | http://127.0.0.1:25601 | — | no auth (xpack security off) |
| Elasticsearch | http://127.0.0.1:29200 | — | no auth |

## 7) Smoke test

```powershell
Invoke-RestMethod "http://127.0.0.1:29200/_cluster/health?pretty"
Invoke-WebRequest http://127.0.0.1:25601 -UseBasicParsing
```

## 8) Troubleshooting

| Issue | Fix |
| --- | --- |
| Slow/failed pull | Retry; free disk |
| ES yellow/red | Heap, disk watermark, free RAM |

## 9) Backup

No dedicated script; ES snapshot or volume `molab_elastic_es`

## 10) Definition of Done

- [ ] Cluster yellow or green
- [ ] Kibana available
- [ ] At least one test document indexed

**Lab-only credentials** — change passwords before any non-lab use.
