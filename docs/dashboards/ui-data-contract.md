# UI Data Contract Template

> Reference: `docs/observability-standard.md`, `docs/operability-kpi.md`, `docs/alerting/policy.md`

## 1. Purpose

- define a minimal contract for a dashboard view and a stats view
- keep operator-facing field names stable across frontend and backend implementations

## 2. Dashboard View

- `window`: `5m|15m|1h`
- `updated_at`: ISO-8601
- `alerts`
  - `active_total`, `p0`, `p1`, `p2`
  - `items[]`
    - `alert_name`, `severity`, `status`, `summary`, `description`
    - `service_name`, `fired_at`, `owner`
    - `runbook_url`, `dashboard_url`, `logs_url`, `traces_url`
- `sli`
  - `error_rate`, `p95_latency_ms`, `availability_pct`
- `impact`
  - `top_endpoints[]`, `top_exceptions[]`
  - `top_latency_endpoints[]`, `error_rows[]`

## 3. Stats View

- `range`: `7d|30d`
- `updated_at`: ISO-8601
- `kpi`
  - `mttd_min`, `mttr_min`, `false_positive_rate_pct`
  - `weekly_alert_count`, `p0p1_ratio_pct`
- `trends`
  - `mttd_series[]`, `mttr_series[]`, `incident_count_series[]`
- `distribution`
  - `p0`, `p1`, `p2`
- `reports`
  - `latest_gameday_url`
  - `recent_incidents[]`

## 4. URL Rules

- `runbook_url`
  - format: `docs/runbooks/<runbook-file>.md`
- `dashboard_url`
  - format: Grafana dashboard URL with service and time-range params
  - example: `http://localhost:3000/d/<uid>/<slug>?var-service=YOUR_SERVICE_NAME&from=now-15m&to=now`
- `logs_url`
  - format: Grafana Explore URL for Loki
- `traces_url`
  - format: Grafana Explore URL for Tempo
- `report_url`
  - format: `docs/reporting/<file>.md`

## 5. Fallback Rules

- missing metric: return `null` and render `n/a`
- missing link: hide the action button or show `link_unavailable`
- stale data: if `updated_at` is older than the chosen threshold, show `stale_data`

## 6. Recommended Mapping Sources

- KPI definitions: `docs/operability-kpi.md`
- alert metadata: `docs/alerting/policy.md`
- alert examples: `docs/alerting/rules.md`
- reporting fields: `docs/reporting/incident-report-template.md`
