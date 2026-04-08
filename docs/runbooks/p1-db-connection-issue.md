# P1 Runbook — DB Connection Issue

> Single source of truth: docs/observability-standard.md

## 1. 개요
- 심각도: P1
- 대상 서비스: YOUR_SERVICE_NAME
- 증상: DB 연결 실패/타임아웃/커넥션 풀 고갈

## 2. 즉시 대응
- DB 상태 및 커넥션 수 확인
- 최근 배포/설정 변경 확인

## 3. 진단 절차
- 에러 로그 확인(SQLState/timeout)
- 커넥션 풀 설정 확인
- DB 리소스(메모리/디스크/IO) 확인

## 4. 복구/완화
- DB 재기동 또는 커넥션 풀 조정
- 읽기 부하 분산/쿼리 최적화

## 5. 커뮤니케이션
- on-call or chat 공유
- 장애 영향 공지

## 6. 사후 작업
- 재발 방지 조치
- 회고 작성
