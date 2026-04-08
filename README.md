# Observability Reference Template

Public-safe observability reference material for teams that want a standalone starting point for:

- observability standards and operating docs
- a sample Docker Compose observability stack
- Grafana provisioning and dashboard JSON
- example environment and exporter config templates
- runbooks, alerting examples, and reporting templates

This repository is not a business application repo. It does not contain an active backend or frontend product implementation. The root is intentionally limited to observability-focused content.

## What Is In Scope

- [`docs/`](/home/jclee/workspace/observability/docs) for standards, setup, alerting, dashboards, reporting, and runbooks
- [`docker/`](/home/jclee/workspace/observability/docker) for Prometheus, Loki, Tempo, Promtail, OTel Collector, and exporter examples
- [`grafana/`](/home/jclee/workspace/observability/grafana) for datasources, dashboard provisioning, and sample dashboards
- [`k8s/`](/home/jclee/workspace/observability/k8s) for placeholder Helm values
- [`docker-compose.yml`](/home/jclee/workspace/observability/docker-compose.yml) for a standalone sample observability stack
- [`.env.example`](/home/jclee/workspace/observability/.env.example) for public-safe environment defaults

## What Is Not In Scope

- business application code
- private deployment topology
- real credentials or environment-specific host data
- dependencies on sibling repositories

## Quick Start

1. Copy `.env.example` to `.env` and replace placeholder values.
2. Review `docker/observability/prometheus.yml` and update scrape targets for your environment.
3. Start the stack:

```bash
docker compose --env-file .env -f docker-compose.yml up -d
```

4. Open:

- Grafana: `http://localhost:3000`
- Prometheus: `http://localhost:9090`
- Loki: `http://localhost:3100`
- Tempo: `http://localhost:3200`

## Repo Layout

- `docs/`
- `docker/`
- `grafana/`
- `k8s/`
- `archive/legacy-scaffold/`
  - preserved non-core legacy application scaffold moved out of the root for clarity

## Notes

- This repo is standalone and has no runtime link to any sibling project.
- All service names, credentials, and environment-specific values are placeholders.
- See [`docs/source-audit.md`](/home/jclee/workspace/observability/docs/source-audit.md) for copy, sanitize, exclude, and cleanup decisions.
