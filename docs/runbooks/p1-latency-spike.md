# P1 Runbook — Latency Spike

> Single source of truth: docs/observability-standard.md

## 1. 개요
- 심각도: P1
- 대상 서비스: YOUR_SERVICE_NAME
- 증상: p95/p99 지연 급증

## 2. 즉시 대응
- 장애 범위 및 영향 확인
- 최근 배포/기능 변경 확인

## 3. 진단 절차
- 지연 구간(웹/DB/외부 연동) 확인
- 느린 쿼리/락 여부 확인
- 리소스(CPU/메모리) 확인

## 4. 복구/완화
- 스케일 아웃/캐시 활성화
- 문제 구간 임시 차단 또는 우회

## 5. 커뮤니케이션
- on-call or chat 공유
- 영향 범위 공지

## 6. 사후 작업
- 성능 개선 이슈 등록
- 대시보드/알람 튜닝
