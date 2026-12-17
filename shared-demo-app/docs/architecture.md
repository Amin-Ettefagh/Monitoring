# معماری Shared Demo App

سرویس‌های واقعی برای تولید ترافیک، متریک و رویداد جهت تست ابزارهای Monitoring.

```text
loadgen → nginx:80 → api:8000 → postgres / redis / rabbitmq
                              → worker (consumes demo.jobs)
```

آدرس Host: API `28000`، Nginx `28081`، RabbitMQ UI `25672`، Postgres `25433`، Redis `26379`.
