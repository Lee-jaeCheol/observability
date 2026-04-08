# Dashboard Catalog — v0.1

> 목적: 기본 대시보드 목록과 데이터 소스/전제 조건을 정리한다.
> Single source of truth: docs/observability-standard.md
> 최종 수정: 2026-02-20

---

## 1. Base
- Infra Overview
  - 데이터 소스: Prometheus (node-exporter)
  - 전제: node-exporter 타깃 `UP`
- Containers Overview
  - 데이터 소스: Prometheus (cAdvisor)
  - 전제: cAdvisor 타깃 `UP`
- MySQL Overview
  - 데이터 소스: Prometheus (mysqld-exporter)
  - 전제: MySQL 실행 + `mysql_up == 1`
- OTel Collector Overview
  - 데이터 소스: Prometheus (otel-collector)
  - 전제: OTLP 트래픽 유입 시 주요 메트릭 표시

---

## 2. 위치
- JSON: `grafana/dashboards/*.json`
- 프로비저닝: `grafana/provisioning/dashboards/dashboards.yml`

## 3. Optional UI Integration
- A custom operator UI can summarize SLI cards, active alerts, and drilldown links.
- Recommended drilldown chain:
  - Metrics -> Logs -> Traces
- Keep UI field names consistent with `docs/dashboards/ui-data-contract.md` if you build an accompanying app.

## 4. Evidence
- Teams can optionally add screenshots or exported panels for onboarding material.
- This public template intentionally does not include environment-specific screenshots.
