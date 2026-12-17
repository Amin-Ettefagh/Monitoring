# Capability Matrix — Prometheus Stack (Lab)

| Capability | Support | Notes |
|---|---|---|
| App metrics (Prometheus format) | Yes | `molab-demo-api:8000/metrics` |
| Host CPU/RAM/Disk | Yes | Node Exporter (mount-dependent on Windows) |
| Container metrics | Yes | cAdvisor |
| HTTP synthetic checks | Yes | via Blackbox job `blackbox-http` |
| Alerting rules | Yes | PromQL in `molab.rules.yml` |
| Alert delivery | Partial | Alertmanager UI only in Lab |
| Logs | No | use Loki/ELK stacks |
| Tracing | No | use Jaeger/Zipkin |
| Long-term storage | No | local TSDB 15d; Thanos later |
| Dashboards | Partial | Prometheus UI graph; Grafana next phase |