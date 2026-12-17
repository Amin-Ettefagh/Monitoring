# تست — Loki

| سناریو | روش | معیار موفقیت |
|---|---|---|
| Ready | `GET /ready` | پاسخ شامل `ready` |
| Labels | `GET /loki/api/v1/labels` | برچسب `container` دیده شود |
| Demo logs | `send-query.ps1` با فیلتر `molab-demo` | حداقل یک stream در یک ساعت اخیر |
| Promtail | `docker logs molab-loki-promtail` | بدون خطای اتصال به Loki |

## دستورات

```powershell
.\scripts\health-check.ps1
curl http://127.0.0.1:23100/ready
```