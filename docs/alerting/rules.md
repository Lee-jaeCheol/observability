# Alert Rules (Step 9 MVP)

> Scope: MVP rules for `YOUR_SERVICE_NAME`
> Standard: `docs/observability-standard.md` 12.3 체크리스트(에러율/지연/배치/DB/디스크)
> Last validated: `2026-03-02`
> Plan step: `Step 9 — Alerts + Runbooks`

## 1. Rules List

### Rule 1. API Error Rate Critical
- Alert name: `YOUR_SERVICE_NAME.api.error-rate.p0`
- Severity: P0
- Signal/Metric: `http_server_requests_total{status=~"5.."} / http_server_requests_total`
- Condition: 5xx 비율 `> 10%` for `5m`
- Possible causes:
  - 최근 배포 결함
  - DB/외부 연동 장애로 인한 연쇄 실패
  - 트래픽 급증으로 인한 보호 장치 미동작
- Immediate checks (5 minutes):
  - 최근 배포/설정 변경 확인
  - `/actuator/health` 및 주요 API 5xx 비율 확인
  - 로그에서 공통 에러 시그니처 확인
- Runbook link: `docs/runbooks/p0-service-down.md`

### Rule 2. API Latency Spike
- Alert name: `YOUR_SERVICE_NAME.api.latency.p1`
- Severity: P1
- Signal/Metric: `http_server_requests_seconds_bucket` (p95)
- Condition: p95 latency `> 1.5s` for `10m`
- Possible causes:
  - 느린 쿼리/락 대기
  - 외부 API 응답 지연
  - 애플리케이션 스레드/리소스 포화
- Immediate checks (5 minutes):
  - 대시보드에서 p95/p99 및 상위 지연 endpoint 확인
  - DB slow query/lock 지표 확인
  - 트레이스에서 병목 span 확인
- Runbook link: `docs/runbooks/p1-latency-spike.md`

### Rule 3. Batch Job Failure
- Alert name: `YOUR_SERVICE_NAME.batch.failure.p1`
- Severity: P1
- Signal/Metric: `batch_job_failure_total` (placeholder)
- Condition: 최근 15분 내 실패 건수 `>= 1` for `15m`
- Possible causes:
  - 입력 데이터 정합성 오류
  - DB 연결 실패/타임아웃
  - 배치 실행 환경 설정 오류
- Immediate checks (5 minutes):
  - 최근 배치 실행 로그에서 실패 job/step 확인
  - 동일 시각 DB 에러 여부 확인
  - 최근 배포/스케줄 변경 확인
- Runbook link: `docs/runbooks/p1-batch-failure.md`

### Rule 4. DB Connection Pool Exhaustion
- Alert name: `YOUR_SERVICE_NAME.db.connection.p1`
- Severity: P1
- Signal/Metric: `hikaricp_connections_active / hikaricp_connections_max`
- Condition: 사용률 `> 90%` for `10m`
- Possible causes:
  - DB 응답 지연으로 커넥션 반환 지연
  - 커넥션 누수
  - 트래픽 급증 대비 풀 크기 부족
- Immediate checks (5 minutes):
  - Hikari active/pending/timeout 지표 확인
  - DB CPU/IO/lock 대기 확인
  - 에러 로그(SQLTimeout/connection refused) 확인
- Runbook link: `docs/runbooks/p1-db-connection-issue.md`

### Rule 5. Disk Usage Pressure
- Alert name: `YOUR_SERVICE_NAME.infra.disk-usage.p2`
- Severity: P2
- Signal/Metric: `node_filesystem_usage_ratio` (or equivalent placeholder)
- Condition: 디스크 사용률 `> 80%` for `30m`
- Possible causes:
  - 로그/임시 파일 누적
  - 리텐션 정책 미적용
  - 비정상 파일 증가
- Immediate checks (5 minutes):
  - 상위 사용 디렉토리 확인
  - 로그/트레이스 보관 정책 적용 상태 확인
  - 최근 급증 파일 유형 확인
- Runbook link: `docs/runbooks/p2-disk-pressure.md`

## 2. Runbook Coverage Check
- P0 rules
  - `YOUR_SERVICE_NAME.api.error-rate.p0` -> `docs/runbooks/p0-service-down.md`
- P1 rules
  - `YOUR_SERVICE_NAME.api.latency.p1` -> `docs/runbooks/p1-latency-spike.md`
  - `YOUR_SERVICE_NAME.batch.failure.p1` -> `docs/runbooks/p1-batch-failure.md`
  - `YOUR_SERVICE_NAME.db.connection.p1` -> `docs/runbooks/p1-db-connection-issue.md`

모든 P0/P1 룰은 runbook 링크를 포함한다.

## 3. Label/PII/Retention Compliance Notes
- Required labels(적용 기준): `service.name`, `deployment.environment`, `severity`, `team`
- 금지 라벨(PII/고카디널리티): `userId`, `email`, `phone`, `ip`, `sessionId`, `token`, 원문 URL/query
- 보존기간 기준: Logs 30d / Metrics 90d / Traces 3d (`docs/observability-standard.md` 준수)

## 4. UI 매핑 (`dashboard UI`, `stats UI`)
- `YOUR_SERVICE_NAME.api.error-rate.p0`
  - Dashboard: Active critical alerts, Error Rate card
  - Stats: P0 incidents trend
- `YOUR_SERVICE_NAME.api.latency.p1`
  - Dashboard: Latency card, impacted endpoints
  - Stats: P1 latency incidents trend
- `YOUR_SERVICE_NAME.batch.failure.p1`
  - Dashboard: Batch incident card
  - Stats: Batch failure count (weekly/monthly)
- `YOUR_SERVICE_NAME.db.connection.p1`
  - Dashboard: DB health/connection alert card
  - Stats: DB-related incidents trend
- `YOUR_SERVICE_NAME.infra.disk-usage.p2`
  - Dashboard: Infra warning card
  - Stats: Resource warning trend

## 5. 실행/검증 명령 (문서/운영 정합성)
```bash
# 규칙 문서 내 P0/P1/P2 및 runbook 링크 확인
rg "Severity: P[0-2]" docs/alerting/rules.md
rg "Runbook link: `docs/runbooks/" docs/alerting/rules.md

# runbook 파일 존재 확인
rg "p0-service-down|p1-latency-spike|p1-batch-failure|p1-db-connection-issue|p2-disk-pressure" docs/runbooks

# 관측성 스택 렌더링 확인(필요 시)
docker compose --env-file .env -f docker-compose.yml config
```
