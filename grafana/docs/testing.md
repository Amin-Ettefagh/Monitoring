# تست Grafana

## چک‌لیست سریع
```powershell
.\scripts\health-check.ps1
.\scripts\verify-login.ps1
```

## معیارهای موفقیت
- [ ] `docker compose ps` — `molab-grafana` healthy
- [ ] `GET /api/health` — `database: ok`
- [ ] login با رمز `.env`
- [ ] داشبوردها در پوشه **MOLAB** دیده می‌شوند
- [ ] Datasource Prometheus در UI وجود دارد (Test ممکن است تا بالا آمدن Prometheus fail شود)

## تست دستی UI
1. باز کردن http://127.0.0.1:23000
2. ورود با admin
3. **Dashboards → MOLAB** — چهار داشبورد
4. **Alerting → Alert rules** — قانون `MOLAB Prometheus target down`

## پس از راه‌اندازی Prometheus
- Explore → Prometheus → `up`
- داشبورد Infrastructure باید داده نشان دهد