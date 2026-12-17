"""Generate sample traces and occasional HTTP calls to molab-demo."""

from __future__ import annotations

import os
import random
import time

import requests
from opentelemetry import trace
from opentelemetry.exporter.otlp.proto.grpc.trace_exporter import OTLPSpanExporter
from opentelemetry.sdk.resources import Resource
from opentelemetry.sdk.trace import TracerProvider
from opentelemetry.sdk.trace.export import BatchSpanProcessor

INTERVAL = float(os.getenv("TRACEGEN_INTERVAL_SEC", "8"))
DEMO_BASE = os.getenv("DEMO_BASE_URL", "http://molab-demo-nginx").rstrip("/")
OTLP_ENDPOINT = os.getenv("OTEL_EXPORTER_OTLP_ENDPOINT", "http://molab-otel-collector:4317")

resource = Resource.create({"service.name": os.getenv("OTEL_SERVICE_NAME", "molab-trace-generator")})
provider = TracerProvider(resource=resource)
exporter = OTLPSpanExporter(endpoint=OTLP_ENDPOINT, insecure=True)
provider.add_span_processor(BatchSpanProcessor(exporter))
trace.set_tracer_provider(provider)
tracer = trace.get_tracer("molab.jaeger.tracegen")


def maybe_call_demo() -> None:
    try:
        requests.get(f"{DEMO_BASE}/health", timeout=3)
        requests.get(f"{DEMO_BASE}/api/items", timeout=3)
    except requests.RequestException:
        pass


def emit_trace() -> None:
    with tracer.start_as_current_span("lab-checkout-flow") as root:
        root.set_attribute("lab.environment", "molab")
        root.set_attribute("demo.random", random.randint(1, 1000))
        with tracer.start_as_current_span("validate-cart"):
            time.sleep(0.02)
        with tracer.start_as_current_span("charge-payment") as pay:
            pay.set_attribute("payment.provider", "demo")
            time.sleep(0.03)
            if random.random() < 0.1:
                pay.set_attribute("error", True)
        with tracer.start_as_current_span("notify-user"):
            time.sleep(0.01)
    maybe_call_demo()


def main() -> None:
    print(f"tracegen -> {OTLP_ENDPOINT} every {INTERVAL}s", flush=True)
    while True:
        emit_trace()
        time.sleep(INTERVAL)


if __name__ == "__main__":
    main()