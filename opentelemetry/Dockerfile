# Avoid broken/corrupt distroless pulls on Docker Desktop: Alpine + official binary
FROM alpine:3.20
ARG OTEL_VERSION=0.116.0
RUN apk add --no-cache ca-certificates curl \
  && curl -fsSL \
    "https://github.com/open-telemetry/opentelemetry-collector-releases/releases/download/v${OTEL_VERSION}/otelcol-contrib_${OTEL_VERSION}_linux_amd64.tar.gz" \
    | tar -xz -C /usr/local/bin otelcol-contrib \
  && chmod +x /usr/local/bin/otelcol-contrib
ENTRYPOINT ["/usr/local/bin/otelcol-contrib"]
CMD ["--config=/etc/otelcol/config.yaml"]
