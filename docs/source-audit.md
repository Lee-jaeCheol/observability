# Source Audit

This document records how observability-related assets were handled when building this standalone public-safe repository from a private source repo.

## 1. Classification

| Source candidate | Decision | Notes |
| --- | --- | --- |
| `docs/observability-standard.md` | copy after sanitizing | removed named owner and repo-specific implementation paths |
| `docs/observability-architecture.md` | copy after sanitizing | kept data-flow guidance, removed private framing where needed |
| `docs/observability-setup.md` | copy after sanitizing | replaced shared credentials, Makefile/script assumptions, and app-specific API references |
| `docs/logging-guideline.md` | copy as-is | already generic and public-safe |
| `docs/operability-kpi.md` | copy after sanitizing | replaced service names with placeholders |
| `docs/alerting/policy.md` | copy after sanitizing | removed repo-specific command assumptions and generalized UI wording |
| `docs/alerting/rules.md` | copy after sanitizing | replaced service names with `YOUR_SERVICE_NAME` |
| `docs/dashboards/catalog.md` | copy after sanitizing | removed missing screenshots and repo-specific frontend notes |
| `docs/dashboards/query-notes.md` | copy after sanitizing | removed implementation-specific frontend path references |
| `docs/dashboards/requirements.md` | copy after sanitizing | replaced service names and dashboard JSON path |
| `docs/dashboards/ui-data-contract.md` | copy after sanitizing | rewritten as a generic template instead of app-specific contract notes |
| `docs/reporting/incident-report-template.md` | copy after sanitizing | generalized UI references |
| `docs/reporting/gameday-20260226.md` | copy after sanitizing | kept as sample historical artifact with placeholder service names |
| `docs/runbooks/template.md` | copy after sanitizing | placeholder service naming only |
| `docs/runbooks/p0-service-down.md` | copy after sanitizing | placeholder service naming only |
| `docs/runbooks/p1-latency-spike.md` | copy after sanitizing | placeholder service naming only |
| `docs/runbooks/p1-batch-failure.md` | copy after sanitizing | placeholder service naming only |
| `docs/runbooks/p1-db-connection-issue.md` | copy after sanitizing | placeholder service naming and chat wording only |
| `docs/runbooks/p2-disk-pressure.md` | copy after sanitizing | placeholder service naming only |
| `tools/grafana/provisioning/datasources/datasources.yml` | copy as-is | safe internal service URLs within sample compose network |
| `tools/grafana/provisioning/dashboards/dashboards.yml` | copy as-is | safe provisioning metadata |
| `tools/grafana/dashboards/*.json` | copy as-is | generic dashboards without sensitive values |
| `docker/observability/prometheus.yml` | copy after sanitizing | replaced app scrape job and exporter host with placeholders/examples |
| `docker/observability/otel-collector.yaml` | copy as-is | safe sample collector config |
| `docker/observability/loki.yaml` | copy as-is | safe sample retention config |
| `docker/observability/tempo.yaml` | copy as-is | safe sample local storage config |
| `docker/observability/promtail.yaml` | copy as-is | safe sample Docker log scraping config |
| `docker/mysql/mysqld-exporter.cnf` | copy after sanitizing | renamed to `.example` and replaced credentials with placeholders |
| `docker/docker-compose.observability.yml` | copy after sanitizing | rewritten as standalone root `docker-compose.yml` with local repo mounts and `.env` placeholders |
| `k8s/observability/README.md` | copy after sanitizing | rewritten as standalone placeholders note |
| `k8s/observability/helm-values/*.yaml` | copy after sanitizing | converted placeholder comments into simple public-safe starter values |

## 2. Intentionally Not Copied

- `docs/codex.md`
  - private repo workflow instructions, not useful for a public template
- `docs/observability-ui-checklist.md`
  - tightly coupled to a specific product UI and internal step numbering
- `docs/incident-snapshots.md`
  - implementation-specific API, table, and retention details
- `docs/observability/alerts.md`
  - deprecated draft superseded by alerting policy and rules docs
- `docs/observability/architecture.md`
  - redundant draft; `docs/observability-architecture.md` is clearer
- `docs/observability/dashboards.md`
  - redundant draft superseded by catalog and requirements docs
- `docs/reporting/obs-presentation-script-20260305.md`
  - internal presentation material
- `docs/reporting/obs-qa-guide-20260326.md`
  - internal QA/process artifact
- `docs/reporting/obs-step-implementation-details-20260305.md`
  - implementation-history detail, not template material
- `docs/dashboards/screenshots/*`
  - environment-specific evidence images
- `scripts/run-with-otel.sh`, `scripts/verify-observability.sh`, `scripts/docker-stack.sh`
  - repo-coupled automation that would require broader refactoring to stand alone
- application source files and frontend implementation files
  - outside the scope of a public observability reference repo

## 3. Sanitization Rules Applied

- replaced service-specific names with placeholders such as `YOUR_SERVICE_NAME`
- replaced credentials with placeholders such as `YOUR_DB_USER`, `YOUR_DB_PASS`, and `YOUR_GRAFANA_ADMIN_PASSWORD`
- renamed sensitive config to examples, including `mysqld-exporter.cnf.example`
- removed wording implying shared local/prod credentials
- removed repo-specific paths, frontend implementation references, and private workflow notes
- kept only standalone paths that exist within this repository

## 4. Repository Cleanup

To make this repository clearly present as an observability-only public reference repo, the pre-existing application scaffold was removed from the root and isolated under `archive/legacy-scaffold/`.

Top-level cleanup decisions:

| Top-level item | Decision | Notes |
| --- | --- | --- |
| `README.md` | keep as observability repo content | rewritten so the repo purpose is obvious immediately |
| `.env.example` | keep as observability repo content | public-safe placeholders only |
| `docker-compose.yml` | keep as observability repo content | standalone sample stack |
| `docs/` | keep as observability repo content | core public documentation |
| `docker/` | keep as observability repo content | sample configs and templates |
| `grafana/` | keep as observability repo content | provisioning and dashboards |
| `k8s/` | keep as observability repo content | placeholder deployment values |
| `archive/legacy-scaffold/` | keep but isolate under archive | non-core historical scaffold preserved away from the root |
| `.gitignore` | keep as repo metadata | simplified for observability-template usage |
| `.gitattributes` | keep as repo metadata | generic text/binary normalization only |
| `build.gradle`, `settings.gradle`, `gradlew`, `gradlew.bat`, `gradle/` | move to `archive/legacy-scaffold/` | unrelated backend scaffold |
| `src/` | move to `archive/legacy-scaffold/` | unrelated application source and static app output |
| `hello-frontend/` | move to `archive/legacy-scaffold/` | unrelated frontend scaffold |
| `scripts/` | move to `archive/legacy-scaffold/` | legacy dev script tied to archived app scaffold |
| `bin/` | remove as unrelated generated output | build artifact, not useful template material |
| `media_11c3a299104e034f38331b2997142530269cd24bf.jpeg` | move to `archive/legacy-scaffold/` | unrelated media asset |
| `.gradle/` | remove as unrelated local build cache | generated local state, not template material |
