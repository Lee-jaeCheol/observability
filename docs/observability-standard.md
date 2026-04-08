# Observability Standard — v0.1

> 프로젝트: (예) YOUR_SERVICE_NAME / YOUR_FRONTEND_SERVICE_NAME  
> 적용 범위: web application + database + container or Kubernetes runtime  
> 기본 스택: Grafana + Prometheus(+Alertmanager) + Loki + Tempo + OpenTelemetry  
> 리텐션(확정): Logs 30d / Metrics 90d / Traces 3d  
> 문서 상태: 확정  
> 문서 소유자: CHANGE_ME  
> 최종 수정: 2026-02-04

---

## 1. 목적과 원칙

### 1.1 목적
- 장애를 **빠르게 감지(MTTD↓)** 하고, **원인을 빠르게 특정(MTTR↓)** 하며, **재발을 줄이는(재발률↓)** 운영 체계 구축
- “메트릭 → 로그 → 트레이스”로 **드릴다운**이 가능한 **일관된 표준** 제공

### 1.2 관측 신호 정의
- **Metrics**: 수치로 보는 상태 (QPS, 에러율, 지연, CPU 등)
- **Logs**: 이벤트/에러 기록 (검색/필터/상관관계)
- **Traces**: 요청 1건 단위의 흐름 추적 (병목/실패 지점)
- **Alerts**: 사용자 영향(증상) 기반 감지 및 에스컬레이션

### 1.3 설계 원칙
- **표준 먼저, 도구는 그 다음**: 필드/라벨/보안 규칙이 먼저 확정되어야 운영이 흔들리지 않음
- **낮은 카디널리티 우선**: 라벨은 적고 강하게(특히 Loki)
- **PII/Secret 기본 차단**: 원문 저장 금지, 필요 시 마스킹/가명처리
- **MVP → 반복 개선**: “완벽한 설계”보다 “측정 가능한 MVP”를 먼저 만든다

---

## 2. 범위 (Scope)

### 2.1 대상 컴포넌트
- **Backend**: 애플리케이션 서비스 (예: Spring Boot, Node.js, Go)
- **Frontend**: 선택적 웹 UI 또는 정적 프런트엔드
- **DB**: 선택적 관계형 데이터베이스 (예: MySQL 8)
- **Infra**: 현재 Docker 중심, 향후 Kubernetes 중심 확장

### 2.2 비범위(Out of Scope) — v0.1
- ELK(Elasticsearch/Kibana) 기반 전문 텍스트 감사/정교 검색
- 대규모 멀티리전/멀티클러스터 운영 정책

---

## 3. 공통 라벨/태그 표준 (모든 신호에 공통)

### 3.1 필수 라벨(공통)
- `service.name` : 예) `YOUR_SERVICE_NAME`
- `deployment.environment` : `local` / `staging` / `prod`
- `service.version` : git sha 또는 semver (예: `a1b2c3d` / `1.2.3`)
- (K8s 적용 시 자동 수집 권장)
  - `k8s.namespace.name`, `k8s.pod.name`, `k8s.node.name`

### 3.2 권장 라벨(선택)
- `team` : 개인이면 `personal` 고정 가능
- `region`, `zone` : 멀티AZ/리전 도입 시

### 3.3 **금지 라벨(고카디널리티 방지)**
아래 값은 라벨/태그로 절대 두지 않는다(로그/메트릭/트레이스 공통).
- `userId`, `email`, `phone`, `ip`(원문), `sessionId`, `token`
- `request.url`(전체 URL), `queryString`(전체)
- `exception.message`(가변 문자열), stacktrace 원문
- 동적으로 생성되는 식별자(주문번호/UUID 등)

> Loki는 라벨이 인덱스가 되므로, 라벨 남발은 곧 비용/성능 문제로 직결됨.

---

## 4. 로그 표준 (Logs)

### 4.1 로그 포맷/인코딩
- 포맷: **JSON 구조화 로그** (권장)
- 인코딩: UTF-8
- 타임스탬프: ISO-8601 (UTC 권장)

### 4.2 로그 레벨 정책
- `ERROR`: 사용자 영향 장애/요청 실패/데이터 손상 위험
- `WARN`: 외부연동 불안정/재시도/성능 경고/정합성 이슈 가능성
- `INFO`: 핵심 비즈니스 이벤트(과도 남발 금지)
- `DEBUG/TRACE`: local/staging에서만 기본, prod는 제한/샘플 권장

### 4.3 로그 필수 필드(JSON)
- `timestamp`
- `level`
- `message`
- `service.name`
- `deployment.environment`
- `service.version`
- `traceId`, `spanId` (트레이싱 연동 시)
- `requestId` (서버/게이트웨이에서 생성)
- HTTP 요청 로그일 때:
  - `http.method`, `http.route`, `http.status_code`, `duration_ms`
- 에러 로그일 때:
  - `error.type`, `error.message`(마스킹), `exception.stacktrace`(길이 제한)

### 4.4 로그 메시지 작성 규칙
- 이벤트 중심: “무엇이”, “왜”, “영향이 무엇인지”가 남아야 함
- stacktrace 원문 남발 금지(길이 제한 + traceId로 추적)
- 민감정보/개인정보는 **원문 금지** (7장 PII 정책 참조)

### 4.5 구현 메모(예시 위치)
- (권장) 애플리케이션 로그 설정 파일에 JSON encoder 적용
- 요청 상관관계:
  - `traceId/spanId` 는 OTel 연동으로 자동 포함되도록 설정
  - `requestId` 는 필터/인터셉터로 생성하여 MDC에 저장

---

## 5. 메트릭 표준 (Metrics)

### 5.1 우선순위 메트릭(필수)
- **RED (서비스/API)**
  - Rate: 요청량(QPS)
  - Errors: 5xx 비율, 예외 발생률
  - Duration: p95/p99 latency
- **USE (자원/인프라)**
  - CPU, Memory, Disk, Network
  - DB connection pool 사용률, slow query count(가능하면)

### 5.2 라벨 규칙
- 공통 라벨(3장) 유지
- `http.route` 는 **템플릿 라우트**로 유지(`/users/{id}`), 실제 값 금지
- `status` 는 `2xx/4xx/5xx` 범주 또는 표준 코드만 사용

### 5.3 SLI/SLO 후보(초안)
- Availability: `5xx ratio < X%`
- Latency: `p95 < Y ms`
- Batch: `batch_success_rate > Z%`

> SLO는 “측정 가능한 값”부터 시작하고, 운영 경험이 쌓이면 조정한다.

### 5.4 구현 메모(예시)
- 애플리케이션 런타임에 Prometheus-compatible metrics endpoint 노출
- (보안) 운영 환경에서는 metrics endpoint 접근 제어(내부망/인증) 권장

---

## 6. 트레이스 표준 (Traces)

### 6.1 목적
- 요청 1건이 **어느 구간에서 느려졌는지/실패했는지**를 빠르게 추적
- “메트릭 이상 징후 → 해당 구간 로그 → 해당 트레이스”로 이동(드릴다운)

### 6.2 수집 방식(권장)
- v0.1: **OpenTelemetry Javaagent** 우선 적용(침투 비용↓)
- 필요 시 이후 OTel SDK로 커스텀 span 추가

### 6.3 샘플링 정책(권장)
- 기본: 1~5% (개인 학습/트래픽 낮으면 10%도 가능)
- 가능하면: **에러/고지연(span) 100%** 수집(지원 시)
- 특정 중요 엔드포인트(로그인/배치/결제 등)에 가중치 적용(선택)

### 6.4 Trace Attributes(필수)
- `http.method`, `http.route`, `http.status_code`
- DB 호출 시: `db.system`, `db.name` (쿼리 원문은 기본 비활성/마스킹)
- 외부 연동 시: `net.peer.name`, `server.address`(가능한 범위)

---

## 7. PII / Secret 보안 정책

### 7.1 민감정보 범주(예시)
- 인증/비밀: JWT, OAuth token, session id, API key, cookie, 비밀번호
- 개인정보: 이메일, 전화번호, 주소, 주민번호/식별번호, 사용자 계정 원문
- 결제정보: 카드번호/계좌번호 등

### 7.2 처리 원칙
- **원문 저장 금지**(로그/메트릭 라벨/트레이스 속성 전부)
- 불가피한 경우:
  - 마스킹: `user@email.com` → `u***@e***.com`
  - 토큰/키: 앞 4~6자리만 남기고 나머지 제거
  - 사용자 식별: 내부 surrogate key 또는 단방향 해시(솔트 포함) 권장

### 7.3 접근 통제
- Grafana/데이터 소스는 최소 권한(RBAC)
- 운영 환경에서 대시보드 공유 시, 민감 패널은 별도 폴더/권한 분리

---

## 8. 리텐션 / 저장 정책

### 8.1 기본 리텐션(확정)
- Logs: **30일**
- Metrics: **90일**
- Traces: **3일**

### 8.2 디스크 임계치(권장)
- 스토리지 80% 이상 시 경고(알림) → 리텐션/샘플링 조정

---

## 9. 알림(Alerts) 표준

### 9.1 알림 설계 원칙
- “CPU 높음”보다 “사용자 영향(증상)” 중심으로 시작
- 알림은 **적게, 강하게**: P0/P1 위주로 설계
- 최소 조건: (임계치 + 지속시간) 조합으로 오탐을 줄인다

### 9.2 심각도(Severity) 예시
- P0: 즉시 대응(서비스 다운/대규모 5xx)
- P1: 빠른 대응(지연 급증/부분 장애/배치 핵심 실패)
- P2: 업무 시간 내 처리(서서히 증가하는 리소스/경고성 지표)

### 9.3 억제/라우팅(초안)
- 배포/점검 시간에는 알림 억제(silence)
- 동일 증상 다발 시 그룹핑(grouping)으로 알림 폭주 방지

---

## 10. 드릴다운 운영 절차(표준 플로우)

1) 알림 발생(메트릭)  
2) 대시보드에서 영향 확인(에러율/지연/요청량)  
3) Grafana Explore로 관련 로그 필터링(traceId/requestId 기준)  
4) Tempo 트레이스로 점프해 병목/실패 지점 확인  
5) 런북 실행(즉시조치/롤백/확인)  
6) Postmortem으로 표준/알림/대시보드 개선

---

## 11. 런북(Runbook) 템플릿(초안)

- 제목:
- 심각도: P0/P1/P2
- 증상/탐지 신호(알림명):
- 영향 범위(사용자/기능):
- 즉시 확인 체크(5분):
  - (예) 최근 배포 여부, 5xx 급증 여부, DB 커넥션 풀, 외부 API 상태
- 즉시 조치:
  - (예) 롤백/스케일 아웃/서킷브레이커/재시작 등
- 원인 추적:
  - (대시보드/로그/트레이스 링크)
- 복구 확인:
  - (지표 정상화 기준)
- 사후 조치(Action Items):
  - (재발 방지/알림 개선/테스트 보강)
- 타임라인:
  - (탐지/조치/복구 시간 기록)

---

## 12. 구현 체크리스트 (MVP)

### 12.1 Spring Boot
- [ ] Actuator + Prometheus metrics endpoint 노출
- [ ] JSON 로그 + 공통 필드(MDC: traceId/spanId/requestId) 포함
- [ ] OTel Javaagent 적용(HTTP/DB span 확인)
- [ ] (선택) Quartz/Batch job 메트릭/로그 표준 적용

### 12.2 Observability Stack
- [ ] Prometheus(+Alertmanager)
- [ ] Loki(+Promtail/Alloy)
- [ ] Tempo
- [ ] Grafana data source 연결 + 드릴다운 연동
- [ ] Grafana 대시보드 프로비저닝(기본 3~5개)

### 12.3 정책
- [ ] 리텐션 적용(Logs 30d / Metrics 90d / Traces 3d)
- [ ] PII/Secret 마스킹/차단 규칙 적용
- [ ] 최소 알림 룰 5개 정의(에러율/지연/배치 실패/DB/디스크)

---

## 13. 관련 경로(Repo)
- 표준 문서: `docs/observability-standard.md`
- 대시보드 카탈로그: `docs/dashboards/catalog.md`
- 대시보드 UI 데이터 계약: `docs/dashboards/ui-data-contract.md`
- 대시보드 JSON: `grafana/dashboards/`
- Grafana 프로비저닝: `grafana/provisioning/`
- (예정) 아키텍처 구성도: `docs/observability-architecture.md` 또는 `docs/diagrams/`
- (예정) 런북: `docs/runbooks/`

---

## 14. UI 노출 최소 항목 (dashboard/stats)
### 14.1 `dashboard UI` (실시간 대응)
- 현재 상태: 활성 알림 수(P0/P1/P2), 최근 발화 시간, 영향 서비스
- 핵심 SLI: error rate, p95 latency, availability
- 즉시 조치: alert -> runbook 링크, logs/traces 드릴다운 링크
- 결측 처리: 데이터 미수신 시 `no_data` 상태와 마지막 정상 수집 시각 표시

### 14.2 `stats UI` (주간/월간 분석)
- KPI: MTTD, MTTR, false positive rate, noise budget(주간 알림량/P0P1 비율)
- 추세: 기간별(일/주/월) 지표 시계열
- 리포트: 최신 incident/gameday 문서 링크
- 기준 일치: 용어/계산식은 `docs/operability-kpi.md`와 동일해야 함

---

## 15. 변경 이력
- v0.1: 초안 작성
