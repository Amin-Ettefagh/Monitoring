# پیکربندی — Jaeger

## متغیرها

| متغیر | پیش‌فرض |
|---|---|
| `JAEGER_UI_PORT` | `16686` |
| `JAEGER_OTLP_GRPC_PORT` | `14317` |
| `JAEGER_OTLP_HTTP_PORT` | `14318` |
| `TRACEGEN_OTLP_ENDPOINT` | `http://molab-jaeger:4317` |
| `TRACEGEN_INTERVAL_SEC` | `8` |

## سرویس trace-generator

فایل `trace-generator/tracegen.py` spanهای `lab-checkout-flow` با child spanها ایجاد می‌کند.

## ارسال از Demo / اپ دیگر

OTLP gRPC به `127.0.0.1:14317` یا از داخل شبکه Docker به `molab-jaeger:4317`.