"""Background worker — consumes RabbitMQ jobs and updates Redis/Postgres."""

from __future__ import annotations

import os
import time

import pika
import psycopg2
import redis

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


def process(body: bytes) -> None:
    text = body.decode("utf-8", errors="replace")
    r = redis.Redis.from_url(REDIS_URL, decode_responses=True)
    r.incr("demo:worker:processed")
    r.lrem("demo:jobs", 1, text.split(":", 2)[0] + ":" + text.split(":", 2)[1] if ":" in text else text)
    try:
        with psycopg2.connect(POSTGRES_DSN) as conn:
            with conn.cursor() as cur:
                cur.execute(
                    "INSERT INTO demo_events (kind, payload) VALUES (%s, %s)",
                    ("worker", text[:500]),
                )
            conn.commit()
    except Exception as exc:
        r.incr("demo:worker:errors")
        print(f"worker db error: {exc}", flush=True)
    print(f"processed: {text}", flush=True)


def main() -> None:
    while True:
        try:
            params = pika.URLParameters(RABBIT_URL)
            connection = pika.BlockingConnection(params)
            channel = connection.channel()
            channel.queue_declare(queue="demo.jobs", durable=True)
            channel.basic_qos(prefetch_count=1)

            def on_message(ch, method, _properties, body):
                process(body)
                ch.basic_ack(delivery_tag=method.delivery_tag)

            channel.basic_consume(queue="demo.jobs", on_message_callback=on_message)
            print("worker listening on demo.jobs", flush=True)
            channel.start_consuming()
        except Exception as exc:
            print(f"worker reconnecting after error: {exc}", flush=True)
            time.sleep(3)


if __name__ == "__main__":
    main()
