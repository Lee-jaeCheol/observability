# Observability Setup — Public Template

> Purpose: run a local LGTM-style observability stack quickly and adapt it to your own service.
> Single source of truth: `docs/observability-standard.md`

## 1. Components

- Grafana
- Prometheus
- Loki
- Tempo
- OpenTelemetry Collector
- Node Exporter
- cAdvisor
- Optional MySQL Exporter

## 2. Start and Stop

Start:

```bash
docker compose --env-file .env -f docker-compose.yml up -d
```

Stop:

```bash
docker compose --env-file .env -f docker-compose.yml down
```

Validate the rendered configuration:

```bash
docker compose --env-file .env -f docker-compose.yml config
```

## 3. Access

- Grafana: `http://localhost:3000`
- Prometheus: `http://localhost:9090`
- Loki: `http://localhost:3100`
- Tempo: `http://localhost:3200`
- OTel Collector OTLP HTTP: `http://localhost:4318`
- OTel Collector OTLP gRPC: `localhost:4317`
- OTel Collector metrics exporter: `http://localhost:8889/metrics`

Grafana credentials come from `.env`:

- user: `admin` by default
- password: `YOUR_GRAFANA_ADMIN_PASSWORD`

## 4. Included Provisioning

Grafana is provisioned with:

- Prometheus datasource
- Loki datasource
- Tempo datasource
- example dashboards from `grafana/dashboards/`

## 5. Service Integration

Update `docker/observability/prometheus.yml` for your environment.

- `sample-service` scrapes `host.docker.internal:9464` by default.
- Replace that target with your actual metrics endpoint.
- Replace `CHANGE_ME:9104` with your MySQL exporter host if you use MySQL metrics.

Typical service metrics path:

- `/actuator/prometheus` for Spring Boot
- `/metrics` for many other runtimes

Typical OTLP environment variables:

```bash
OTEL_SERVICE_NAME=YOUR_SERVICE_NAME
OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4318
OTEL_EXPORTER_OTLP_PROTOCOL=http/protobuf
```

## 6. Verification Checklist

- `docker compose --env-file .env -f docker-compose.yml config`
- `docker compose --env-file .env -f docker-compose.yml up -d`
- `docker compose -f docker-compose.yml ps`
- open `http://localhost:9090/targets` and confirm targets are `UP`
- open Grafana and confirm Prometheus, Loki, and Tempo datasources are healthy

## 7. Public-Safe Defaults

- no real credentials are stored in this repo
- no shared local/prod account wording is used
- no internal hostnames, SSH paths, or deployment paths are included
- all environment-specific values are placeholders or example localhost targets
