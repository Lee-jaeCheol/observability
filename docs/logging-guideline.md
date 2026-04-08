# Logging Guideline — v0.1

문서 상태: 확정
최종 수정: 2026-02-13

## 1) 목적
- JSON 구조화 로그로 검색/필터/상관관계를 빠르게 만든다.
- `traceId`/`spanId`/`requestId`를 공통 상관 키로 사용한다.

## 2) JSON 필드(기본)
- `timestamp`
- `level`
- `message`
- `logger`
- `thread`
- `service.name`
- `deployment.environment`
- `service.version`
- `traceId` / `trace_id`
- `spanId` / `span_id`
- `requestId`

## 3) Request ID 정책
- 헤더: `X-Request-Id`
- 요청 헤더에 값이 있으면 재사용
- 없으면 서버에서 UUID 생성
- 응답 헤더에도 동일 값 반환

## 4) Loki 라벨 정책(저카디널리티)
허용(예시):
- `service_name`
- `deployment_environment`
- `level`

금지:
- `userId`, `email`, `phone`, `ip` 원문
- `requestId`, `traceId`, `spanId` (라벨 금지, 로그 필드로만 사용)
- URL 원문, QueryString 원문

## 5) PII/Secret
- 토큰/비밀번호/쿠키/개인정보 원문 로그 금지
- 필요 시 마스킹 후 기록

## 6) 운영 확인
- 앱 로그가 JSON 한 줄 이벤트로 출력되는지 확인
- `requestId` 검색이 가능한지 확인
- trace 연동 환경에서는 `traceId` 검색 후 Tempo로 드릴다운
