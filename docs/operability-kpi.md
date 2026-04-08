# Operability KPI — v0.1

> 목적: 운영 성숙도를 수치로 관리하고 개선 사이클을 돌리기 위한 기준을 정의한다.
> Single source of truth: docs/observability-standard.md
> 문서 상태: 확정
> 최종 수정: 2026-02-04

---

## 1. 범위
- 대상 서비스: YOUR_SERVICE_NAME (우선), YOUR_FRONTEND_SERVICE_NAME(추후)
- 대상 신호: Metrics/Logs/Traces/Alerts
- 적용 환경: local → staging → prod

---

## 2. 적용 목적 (개발/운영)
- 개발 목적: 장애 재현/원인 규명/회귀 방지에 필요한 최소 KPI를 정의하고 학습 비용을 줄인다.
- 운영 목적: 사용자 영향 기반의 감지/대응 품질을 수치화하여 MTTD/MTTR을 지속적으로 개선한다.

---

## 3. 핵심 KPI (운영 지표)

### 3.1 MTTD (Mean Time To Detect)
- 정의: 장애 발생 시점 ~ 최초 알림 발생까지의 평균 시간
- 목표 (v0.1)
  - P0: 5분 이내
  - P1: 15분 이내
- 측정 방식
  - 장애 발생 시점은 “사용자 영향 시작”으로 정의
  - 최초 알림은 Grafana/Alertmanager 발화 시점

### 3.2 MTTR (Mean Time To Recover)
- 정의: 장애 인지(알림 발생) ~ 정상 복구까지의 평균 시간
- 목표 (v0.1)
  - P0: 30분 이내
  - P1: 2시간 이내
- 측정 방식
  - 복구 시점은 핵심 SLI 정상화(5xx/latency) 기준

### 3.3 오탐률 (False Positive Rate)
- 정의: 알림 발생 중 실제 사용자 영향이 없었던 비율
- 목표 (v0.1)
  - 월간 오탐률 10% 이하
- 측정 방식
  - 기본 단위: 알림 단위(알림 1건 = 1표본)
  - 기준: “사용자 영향 없음 + 조치 불필요”로 판단된 알림
  - 게임데이/사후 리포트에서 오탐 여부 기록

### 3.4 알림 건수 상한 (Noise Budget)
- 정의: 운영자가 처리 가능한 알림 총량을 제한
- 목표 (v0.1)
  - 주간 알림 총량 20건 이하
  - P0/P1 알림 비율 80% 이상
  - P0/P1은 상한 예외(우선 대응)

---

## 4. 성공 기준 (운영 품질)
- MTTD/MTTR 목표치 달성률 80% 이상
- 오탐률 10% 이하 유지
- 주간 알림 상한 준수
- 드릴다운 체인 사용 가능률
  - 메트릭 → 로그 → 트레이스 연결 성공률 90% 이상

---

## 5. 측정/리포팅 방법
- 주간 리포트: 알림 건수, 오탐률, 주요 이슈 요약
- 월간 리포트: MTTD/MTTR 평균 및 개선 액션
- 데이터 소스
  - Alerts: Grafana/Alertmanager
  - Metrics: Prometheus
  - Logs: Loki
  - Traces: Tempo

---

## 6. UI 표시 규칙 (dashboard/stats 공통)
- 단위
  - MTTD/MTTR: 분(min) 기준
  - false positive rate: 퍼센트(%)
  - noise budget: `weekly_alert_count`(건), `p0p1_ratio`(%)
- 집계 윈도우
  - dashboard: 최근 5m/15m/1h
  - stats: 최근 7d/30d
- 계산식 표기
  - 화면의 KPI tooltip에 정의/계산식 표시
  - 계산식은 문서 정의(3장)와 동일 유지
- 결측 데이터 처리
  - 표본 부족 시 `n/a` 표기
  - 마지막 업데이트 시간 표시 필수

---

## 7. 리스크/가정
- 트래픽이 낮은 초기 구간에서는 표본 수가 적어 수치 변동 가능
- 목표치는 운영 경험에 따라 분기별 재조정
