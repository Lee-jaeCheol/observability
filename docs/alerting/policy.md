# Alerting Policy (Step 9 MVP)

> Single source of truth: `docs/observability-standard.md`
> KPI reference: `docs/operability-kpi.md`
> Last validated: `2026-03-02`
> Plan step: `Step 9 — Alerts + Runbooks`

## 1. 목적과 원칙
- 사용자 영향(증상) 중심으로 알림을 설계한다.
- P0/P1 알림을 우선 관리하고, P2는 경향성/사전 예방 성격으로 제한한다.
- 모든 알림은 `임계치 + 지속시간`을 함께 정의해 오탐을 줄인다.
- 동일 원인의 다발성 알림은 grouping으로 합치고, 배포/점검 시간에는 silence를 사용한다.

## 2. 심각도 정의
- P0
  - 서비스 다운 또는 대규모 사용자 영향(예: 5xx 급증, 핵심 기능 전면 실패)
  - 즉시 대응(온콜 호출)
- P1
  - 부분 장애 또는 성능 급락(예: 지연 급증, 핵심 배치 실패, DB 연결 불안정)
  - 빠른 대응(운영 시간 외 포함)
- P2
  - 경고성 신호/리소스 추세 악화(예: 디스크 사용률 증가)
  - 업무 시간 내 점검 및 조치

## 3. 라우팅/억제 정책
- Routing
  - P0: 온콜 채널 + 즉시 에스컬레이션
  - P1: 운영 채널 + 담당자 직접 멘션
  - P2: 운영 채널 집계 알림(주기적 확인)
- Silence
  - 정기 배포/점검 시간에는 사전 등록된 silence 적용
  - silence에는 시작/종료 시간, 사유, 등록자 기록 필수
- Grouping
  - 동일 `alertname`, `service.name`, `deployment.environment` 기준으로 그룹핑
  - 동일 증상의 중복 발화는 하나의 incident로 관리

## 4. Noise Budget 기준
`docs/operability-kpi.md` 기준을 그대로 적용한다.
- 주간 알림 총량: 20건 이하
- P0/P1 알림 비율: 80% 이상
- 오탐률(False Positive): 월간 10% 이하

운영 규칙:
- 주간 총량이 20건을 초과하면 다음 주 내 룰 튜닝(임계치/지속시간/grouping) 액션을 등록한다.
- P0/P1 비율이 80% 미만이면 P2 룰을 통합/완화한다.

## 5. 알림 네이밍/메타데이터 규칙
- Naming convention
  - 형식: `<service>.<domain>.<symptom>.<severity>`
  - 예시: `YOUR_SERVICE_NAME.api.error-rate.p0`
- Required labels
  - `service.name`
  - `deployment.environment`
  - `severity` (`P0|P1|P2`)
  - `team` (개인 프로젝트는 `personal`)
  - 금지 라벨: `userId`, `email`, `phone`, `ip`, `sessionId`, `token`, 원문 `request.url`, 원문 `queryString`
- Required annotations
  - `summary` (한 줄 증상)
  - `description` (영향 + 조건)
  - `runbook_url` (`docs/runbooks/...`)
  - `dashboard_url` (관련 대시보드/패널)
  - `logs_url` (Loki Explore 링크)
  - `traces_url` (Tempo trace/검색 링크)
  - `fired_at` (ISO-8601)
  - `status` (`firing|resolved`)
  - `owner` (담당자/담당팀)

## 6. 리텐션/보존 정책 연결
- 알림 운영 시 로그/메트릭/트레이스 보존기간은 `docs/observability-standard.md`를 따른다.
  - Logs: 30d
  - Metrics: 90d
  - Traces: 3d

## 7. Runbook 연결 필수 규칙
- 모든 P0/P1 알림은 `runbook_url`이 반드시 있어야 한다.
- Runbook에는 최소한 아래 항목이 있어야 한다.
  - 즉시 확인 체크(5분)
  - 복구/완화 절차
  - 복구 확인 기준
  - 사후 작업 항목
- Runbook이 없는 P0/P1 알림은 운영 적용 전 차단한다.

## 8. 화면 연계 원칙 (optional dashboard/stats UI)
- 모든 P0/P1 알림은 화면에서 다음 액션으로 즉시 이동 가능해야 한다.
  - alert -> runbook
  - alert -> logs
  - alert -> traces
- 화면 우선순위 정렬
  - 1순위: P0 firing
  - 2순위: P1 firing
  - 3순위: P2 및 resolved

## 9. 실행/검증 명령 (문서 기준)
```bash
# docker compose 렌더링 확인
docker compose --env-file .env -f docker-compose.yml config

# alert rule 명명 규칙과 심각도 키워드 확인
rg "YOUR_SERVICE_NAME\\..*\\.p[0-2]" docs/alerting/rules.md
rg "Severity: P[0-2]" docs/alerting/rules.md

# runbook 연결 및 표준 문서 참조 확인
rg "docs/runbooks/" docs/alerting/rules.md docs/alerting/policy.md
rg "observability-standard|retention|금지 라벨|Required labels" docs/alerting/policy.md
```
