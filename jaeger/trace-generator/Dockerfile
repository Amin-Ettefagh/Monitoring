FROM python:3.12-slim-bookworm
WORKDIR /app
RUN pip install --no-cache-dir \
    opentelemetry-api==1.28.2 \
    opentelemetry-sdk==1.28.2 \
    opentelemetry-exporter-otlp-proto-grpc==1.28.2 \
    opentelemetry-instrumentation-requests==0.49b2 \
    requests==2.32.3
COPY tracegen.py .
CMD ["python", "-u", "tracegen.py"]