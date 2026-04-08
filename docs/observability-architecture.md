# Observability Architecture — v0.1

> 목적: 로컬 기준 관측성 데이터 흐름을 간단히 정리한다.
> Single source of truth: docs/observability-standard.md
> 최종 수정: 2026-02-04

---

## 1. 데이터 흐름(로컬)

```
Spring Boot (예정)
  └─ OTLP ─────────────────────────┐
                                   ▼
                               OTel Collector
                                   ├─ metrics ─▶ Prometheus ─▶ Grafana
                                   └─ traces  ─▶ Tempo       ─▶ Grafana

Infra (현재)
  node-exporter ───────────────────▶ Prometheus ─▶ Grafana
  cAdvisor      ───────────────────▶ Prometheus ─▶ Grafana
  mysqld-exporter ─────────────────▶ Prometheus ─▶ Grafana

Logs (예정)
  App JSON logs ───────────────────▶ Loki ─▶ Grafana Explore
```
