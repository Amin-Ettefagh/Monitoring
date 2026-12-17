# Capability Matrix (native)

| Capability | Native support | Notes |
|---|---|---|
| CPU/RAM | Yes | via Agent template |
| Disk | Yes | vfs.fs.* |
| Containers | Partial | needs Docker plugin / sock |
| Network traffic | Yes | net.if.* |
| PostgreSQL | Partial | needs ODBC/template + userparams |
| Redis | Partial | needs template/userparams |
| RabbitMQ | Partial | HTTP agent / template |
| API latency | Yes | Web scenario / HTTP agent |
| Logs | Partial | log[] items, not full ELK |
| Alerts | Yes | Triggers + Actions |
| Custom dashboards | Yes | Dashboard widgets |
| Root cause | Good | Triggers/Problems/Maps |
