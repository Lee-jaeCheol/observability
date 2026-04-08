# P0 Runbook — Service Down

> Single source of truth: docs/observability-standard.md

## 1. 개요
- 심각도: P0
- 대상 서비스: YOUR_SERVICE_NAME, YOUR_FRONTEND_SERVICE_NAME
- 증상: 헬스체크 실패 / 5xx 급증

## 2. 즉시 대응
- 최근 배포/변경 사항 확인
- 장애 범위 확인(전체/부분)
- 트래픽 우회 또는 롤백 여부 판단

## 3. 진단 절차
- 서비스 프로세스 상태 확인
- 에러 로그/트레이스 확인
- DB/외부 연동 상태 확인

## 4. 복구/완화
- 롤백 또는 재기동
- 임시 설정 변경(레이트리밋/캐시)

## 5. 커뮤니케이션
- 온콜 알림
- 장애 공지 및 진행 상황 공유

## 6. 사후 작업
- 회고 작성
- 재발 방지 조치
