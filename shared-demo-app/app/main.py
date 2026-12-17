"""Demo API for Monitoring/Observability lab — produces real traffic & metrics."""

from __future__ import annotations

import os
import random
import time
from datetime import datetime, timezone
from typing import Any

import pika
import psycopg2
import redis
from fastapi import FastAPI, HTTPException, Response
from fastapi.responses import JSONResponse
from prometheus_client import CONTENT_TYPE_LATEST, Counter, Gauge, Histogram, generate_latest

APP_NAME = "molab-demo-api"
API_SECRET = os.getenv("API_SECRET", "dev")
POSTGRES_DSN = (
    f"dbname={os.getenv('POSTGRES_DB', 'demo')} "
    f"user={os.getenv('POSTGRES_USER', 'demo_user')} "
    f"password={os.getenv('POSTGRES_PASSWORD', 'demo')} "
    f"host={os.getenv('POSTGRES_HOST', 'postgres')} "
    f"port={os.getenv('POSTGRES_PORT', '5432')}"
)
REDIS_URL = (
    f"redis://:{os.getenv('REDIS_PASSWORD', 'demo')}"
    f"@{os.getenv('REDIS_HOST', 'redis')}:6379/0"
)
RABBIT_URL = (
    f"amqp://{os.getenv('RABBITMQ_USER', 'demo_mq')}:"
    f"{os.getenv('RABBITMQ_PASSWORD', 'demo')}@"
    f"{os.getenv('RABBITMQ_HOST', 'rabbitmq')}:5672/"
)

REQUESTS = Counter("demo_http_requests_total", "Total HTTP requests", ["endpoint", "status"])
LATENCY = Histogram("demo_http_request_duration_seconds", "Request latency", ["endpoint"])
DB_UP = Gauge("demo_postgres_up", "PostgreSQL connectivity (1=up)")
REDIS_UP = Gauge("demo_redis_up", "Redis connectivity (1=up)")
MQ_UP = Gauge("demo_rabbitmq_up", "RabbitMQ connectivity (1=up)")
QUEUE_LEN = Gauge("demo_jobs_queue_length", "Pending jobs in Redis list")

app = FastAPI(title=APP_NAME, version="1.0.0")


def _now() -> str:
    return datetime.now(timezone.utc).isoformat()


def pg_conn():
    return psycopg2.connect(POSTGRES_DSN)


def redis_client() -> redis.Redis:
    return redis.Redis.from_url(REDIS_URL, decode_responses=True)


def publish_job(payload: str) -> None:
    params = pika.URLParameters(RABBIT_URL)
    connection = pika.BlockingConnection(params)
    channel = connection.channel()
    channel.queue_declare(queue="demo.jobs", durable=True)
    channel.basic_publish(
        exchange="",
        routing_key="demo.jobs",
        body=payload.encode("utf-8"),
        properties=pika.BasicProperties(delivery_mode=2),
    )
    connection.close()


@app.on_event("startup")
def startup() -> None:
    for attempt in range(30):
        try:
            with pg_conn() as conn:
                with conn.cursor() as cur:
                    cur.execute(
                        """
                        CREATE TABLE IF NOT EXISTS demo_events (
                            id SERIAL PRIMARY KEY,
                            kind TEXT NOT NULL,
                            payload TEXT,
                            created_at TIMESTAMPTZ DEFAULT NOW()
                        )
                        """
                    )
                conn.commit()
            break
        except Exception:
            time.sleep(2)
    r = redis_client()
    r.set("demo:boot", _now())


@app.get("/health")
def health() -> dict[str, Any]:
    status: dict[str, Any] = {"service": APP_NAME, "time": _now(), "checks": {}}
    ok = True
    try:
        with pg_conn() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT 1")
                cur.fetchone()
        status["checks"]["postgres"] = "ok"
        DB_UP.set(1)
    except Exception as exc:
        status["checks"]["postgres"] = f"fail: {exc}"
        DB_UP.set(0)
        ok = False
    try:
        redis_client().ping()
        status["checks"]["redis"] = "ok"
        REDIS_UP.set(1)
        QUEUE_LEN.set(redis_client().llen("demo:jobs"))
    except Exception as exc:
        status["checks"]["redis"] = f"fail: {exc}"
        REDIS_UP.set(0)
        ok = False
    try:
        params = pika.URLParameters(RABBIT_URL)
        conn = pika.BlockingConnection(params)
        conn.close()
        status["checks"]["rabbitmq"] = "ok"
        MQ_UP.set(1)
    except Exception as exc:
        status["checks"]["rabbitmq"] = f"fail: {exc}"
        MQ_UP.set(0)
        ok = False
    code = 200 if ok else 503
    REQUESTS.labels(endpoint="/health", status=str(code)).inc()
    return JSONResponse(status, status_code=code)


@app.get("/api/v1/ping")
def ping() -> dict[str, str]:
    with LATENCY.labels(endpoint="/api/v1/ping").time():
        REQUESTS.labels(endpoint="/api/v1/ping", status="200").inc()
        return {"message": "pong", "time": _now()}


@app.get("/api/v1/stats")
def stats() -> dict[str, Any]:
    with LATENCY.labels(endpoint="/api/v1/stats").time():
        with pg_conn() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT COUNT(*) FROM demo_events")
                events = cur.fetchone()[0]
        r = redis_client()
        hits = int(r.incr("demo:stats:hits"))
        queue_len = int(r.llen("demo:jobs"))
        REQUESTS.labels(endpoint="/api/v1/stats", status="200").inc()
        QUEUE_LEN.set(queue_len)
        return {
            "events": events,
            "stats_hits": hits,
            "queue_length": queue_len,
            "time": _now(),
        }


@app.post("/api/v1/events")
def create_event(kind: str = "info", payload: str = "hello") -> dict[str, Any]:
    with LATENCY.labels(endpoint="/api/v1/events").time():
        with pg_conn() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    "INSERT INTO demo_events (kind, payload) VALUES (%s, %s) RETURNING id",
                    (kind, payload),
                )
                event_id = cur.fetchone()[0]
            conn.commit()
        redis_client().lpush("demo:jobs", f"{event_id}:{kind}")
        try:
            publish_job(f"{event_id}:{kind}:{payload}")
        except Exception:
            pass
        REQUESTS.labels(endpoint="/api/v1/events", status="201").inc()
        return {"id": event_id, "kind": kind, "payload": payload, "time": _now()}


@app.get("/api/v1/slow")
def slow(delay_ms: int = 800) -> dict[str, Any]:
    delay_ms = max(0, min(delay_ms, 5000))
    with LATENCY.labels(endpoint="/api/v1/slow").time():
        time.sleep(delay_ms / 1000)
        REQUESTS.labels(endpoint="/api/v1/slow", status="200").inc()
        return {"delayed_ms": delay_ms, "time": _now()}


@app.get("/api/v1/error")
def error() -> None:
    REQUESTS.labels(endpoint="/api/v1/error", status="500").inc()
    raise HTTPException(status_code=500, detail="intentional demo error")


@app.get("/api/v1/cpu-burn")
def cpu_burn(seconds: float = 1.0) -> dict[str, Any]:
    seconds = max(0.1, min(seconds, 5.0))
    with LATENCY.labels(endpoint="/api/v1/cpu-burn").time():
        end = time.time() + seconds
        x = 0.0
        while time.time() < end:
            x += random.random() ** 0.5
        REQUESTS.labels(endpoint="/api/v1/cpu-burn", status="200").inc()
        return {"burned_seconds": seconds, "nonce": x, "time": _now()}


@app.get("/metrics")
def metrics() -> Response:
    return Response(generate_latest(), media_type=CONTENT_TYPE_LATEST)


@app.get("/")
def root() -> dict[str, Any]:
    return {
        "service": APP_NAME,
        "endpoints": [
            "/health",
            "/api/v1/ping",
            "/api/v1/stats",
            "/api/v1/events",
            "/api/v1/slow",
            "/api/v1/error",
            "/api/v1/cpu-burn",
            "/metrics",
        ],
    }
