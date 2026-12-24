#!/usr/bin/env python3
"""Bootstrap Uptime Kuma via internal Socket.IO API (setup + monitors)."""
from __future__ import annotations

import os
import sys
import time

try:
    from uptime_kuma_api import UptimeKumaApi, MonitorType
except ImportError:
    print("Installing uptime-kuma-api...", file=sys.stderr)
    import subprocess

    subprocess.check_call([sys.executable, "-m", "pip", "install", "-q", "uptime-kuma-api==1.2.1"])
    from uptime_kuma_api import UptimeKumaApi, MonitorType


def env(name: str, default: str = "") -> str:
    return os.environ.get(name, default).strip()


def main() -> int:
    base = env("KUMA_URL", "http://127.0.0.1:23001")
    user = env("UPTIME_KUMA_ADMIN_USER") or env("KUMA_ADMIN_USER", "amin")
    password = env("UPTIME_KUMA_ADMIN_PASSWORD") or env("KUMA_ADMIN_PASSWORD")
    if not password:
        print("KUMA_ADMIN_PASSWORD required", file=sys.stderr)
        return 1

    nginx_url = env("KUMA_MONITOR_NGINX_URL", "http://molab-demo-nginx/health")
    rabbit_host = env("KUMA_MONITOR_RABBITMQ_HOST", "molab-demo-rabbitmq")
    rabbit_port = int(env("KUMA_MONITOR_RABBITMQ_PORT", "5672"))
    ping_host = env("KUMA_MONITOR_PING_HOST", "molab-demo-nginx")
    add_ping = env("KUMA_MONITOR_ENABLE_PING", "1") not in ("0", "false", "False")

    api = UptimeKumaApi(base, timeout=60)
    for attempt in range(30):
        try:
            api.setup(username=user, password=password)
            print("Initial setup completed")
            break
        except Exception as exc:  # noqa: BLE001
            msg = str(exc).lower()
            if "already" in msg or "setup" in msg and "done" in msg:
                break
            try:
                api.login(user, password)
                print("Login OK (already configured)")
                break
            except Exception:
                if attempt == 29:
                    raise
                time.sleep(2)
    else:
        api.login(user, password)

    existing = {m.get("name") for m in api.get_monitors()}
    specs = [
        {
            "type": MonitorType.HTTP,
            "name": "MOLAB Demo Nginx /health",
            "url": nginx_url,
            "interval": 60,
            "maxretries": 2,
        },
        {
            "type": MonitorType.PORT,
            "name": "MOLAB RabbitMQ AMQP",
            "hostname": rabbit_host,
            "port": rabbit_port,
            "interval": 60,
        },
    ]
    if add_ping:
        specs.append(
            {
                "type": MonitorType.PING,
                "name": "MOLAB Demo Nginx ICMP",
                "hostname": ping_host,
                "interval": 120,
            }
        )

    for spec in specs:
        if spec["name"] in existing:
            print(f"Skip existing monitor: {spec['name']}")
            continue
        api.add_monitor(**spec)
        print(f"Added monitor: {spec['name']}")

    api.disconnect()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())