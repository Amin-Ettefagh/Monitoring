# نصب Apache SkyWalking — Lab

> نسخه انگلیسی: [`installation.en.md`](./installation.en.md) · مرجع مادر: [`docs/fa/INSTALLATION-MASTER-GUIDE.md`](../../docs/fa/INSTALLATION-MASTER-GUIDE.md) · دسترسی: [`ACCESS.example.md`](../../ACCESS.example.md)

## ۱) معرفی

APM مبتنی بر Apache SkyWalking: سرور OAP + UI برای توپولوژی و Trace. ابزاردار کردن اپ با Agent جداگانه انجام می‌شود.

## ۲) پیش‌نیازها

| منبع | مقدار |
|---|---|
| RAM | حدود ۱–۱٫۵ GB |
| پورت‌ها | UI `28091`؛ OAP HTTP `28090`؛ OAP gRPC `28180` |
| شبکه | `molab_demo_net` |

## ۳) Imageهای پین‌شده

| سرویس | Image |
|---|---|
| oap | `apache/skywalking-oap-server:10.1.0` |
| ui | `apache/skywalking-ui:10.1.0` |

## ۴) `.env`

```powershell
cd skywalking
Copy-Item .env.example .env
```

| متغیر | پیش‌فرض |
|---|---|
| `SKYWALKING_UI_PORT` | `28091` |
| `SKYWALKING_OAP_HTTP_PORT` | `28090` |
| `SKYWALKING_OAP_GRPC_PORT` | `28180` |
| `DEMO_NETWORK` | `molab_demo_net` |

## ۵) Start / Stop

```powershell
docker compose up -d
docker compose down
```

## ۶) URL

| مسیر | مقدار |
|---|---|
| UI | http://127.0.0.1:28091 |
| OAP HTTP / gRPC | `127.0.0.1:28090` / `28180` |

## ۷) Smoke

```powershell
Invoke-WebRequest http://127.0.0.1:28091 -UseBasicParsing
```

## ۸) مشکلات رایج

| مشکل | رفع |
|---|---|
| توپولوژی خالی | Agent SkyWalking را به OAP gRPC روی 28180 وصل کنید |
| OAP unhealthy | لاگ OAP و RAM آزاد |

## ۹) Backup

Volume/config طبق Compose.

## ۱۰) DoD

- [ ] UI باز می‌شود
- [ ] healthcheck OAP پاس است
- [ ] پس از ترافیک Agent، سرویس در UI دیده می‌شود
