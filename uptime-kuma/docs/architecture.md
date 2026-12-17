# معماری Uptime Kuma

```
[مرورگر] → 127.0.0.1:23001 → molab-uptime-kuma
                                      │
                          ┌───────────┴───────────┐
                   molab_kuma_net          molab_demo_net
                   (داخلی)           (پروب HTTP/TCP به سرویس‌های دمو)
```

## مانیتورهای پیش‌فرض (bootstrap)
| نام | نوع | هدف |
|---|---|---|
| MOLAB Demo Nginx /health | HTTP | `http://molab-demo-nginx/health` |
| MOLAB RabbitMQ AMQP | TCP Port | `molab-demo-rabbitmq:5672` |
| MOLAB Demo Nginx ICMP | Ping | `molab-demo-nginx` (اختیاری؛ ICMP ممکن است در Docker محدود باشد) |

## API
Uptime Kuma 1.23 **REST عمومی برای CRUD مانیتور ندارد**؛ bootstrap از کتابخانه `uptime-kuma-api` (Socket.IO داخلی) استفاده می‌کند.