# Dashboard Requirements — v0.1

> 목적: 운영자가 첫 화면에서 상태를 빠르게 판단할 수 있도록 최소 대시보드 요건을 정의한다.
> Single source of truth: docs/observability-standard.md
> 문서 상태: 확정
> 최종 수정: 2026-02-04

---

## 1. 적용 목적 (개발/운영)
- 개발 목적: 장애 재현/원인 파악 시 빠르게 핵심 신호를 모으는 기본 화면 제공
- 운영 목적: “첫 화면에서 상태 판단”이 가능하도록 핵심 지표를 표준화

---

## 2. 기본 요구사항
- 공통 라벨: `service.name`, `deployment.environment`, `service.version`
- 시간 범위 기본값: 운영 1시간 / 장애 분석 6시간
- 리프레시 간격: 30s ~ 1m
- 드릴다운 링크: 메트릭 → 로그 → 트레이스 (가능한 패널에 추가)
- 고카디널리티 라벨 금지 (observability-standard.md 준수)

---

## 3. 필수 대시보드/패널

### 3.1 서비스 개요 (필수)
- 대상: `YOUR_SERVICE_NAME`
- 패널
  - QPS (rate)
  - 5xx 비율
  - p95/p99 latency
  - 주요 엔드포인트 Top N (http.route 기준)

### 3.2 DB 상태 (필수)
- 대상: MySQL
- 패널
  - 커넥션 풀 사용률
  - Slow query count (가능 시)
  - DB 에러율
  - 주요 쿼리 지연(p95)

### 3.3 배치/스케줄 (조건부)
- 대상: Quartz/Batch (해당 기능이 없는 서비스는 제외)
- 패널
  - 배치 성공률
  - 배치 평균/최대 소요시간
  - 실패 건수 및 최근 실패 목록

### 3.4 인프라 (필수)
- 대상: 컨테이너/호스트
- 패널
  - CPU/Memory 사용률
  - 디스크 사용률
  - 네트워크 I/O

---

## 4. 패널 공통 규칙
- 모든 패널은 `service.name` 기준 필터 제공
- 에러 패널은 로그/트레이스 링크 제공
- 상태 패널에는 임계치 색상(경고/위험) 정의

---

## 5. 데이터 소스 요구사항
- Metrics: Prometheus
- Logs: Loki
- Traces: Tempo
- (선택) Alerting: Grafana/Alertmanager

---

## 6. 산출물
- 문서: `docs/dashboards/requirements.md`
- (향후) 대시보드 목록: `docs/dashboards/catalog.md`
- (향후) 내보내기 JSON: `grafana/dashboards/*.json`
- 쿼리 설명: `docs/dashboards/query-notes.md`
