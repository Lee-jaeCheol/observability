# Incident Report Template (updated for 2026-03-26)

> KPI reference: `docs/operability-kpi.md`
> Flow reference: `docs/observability-standard.md`
> UI/reporting reference: optional operator dashboard or incident review workflow

## 0. Standard Incident Response Routine
- Use the current observability response flow in this order for the same incident context:
  - 1) triage bundle
  - 2) handoff digest
  - 3) incident report draft
  - 4) sharing pack
- Triage bundle is the first-response entrypoint for severity, timing, affected service, and runbook/logs/traces/dashboard links.
- Handoff digest is the short active-incident share used when status must move between operators or channels before closure.
- Incident report draft is the structured reporting baseline once the initial timeline and actions are clear.
- Sharing pack is the short final share artifact for broader communication, review, and retrospective distribution.

## 1. Basic Info
- Incident ID:
- Date: `YYYY-MM-DD` (운영 기준 타임존 명시, 기본 `KST`)
- Severity: P0 / P1 / P2
- Service:
- Incident status: FIRING / ACKNOWLEDGED / RESOLVED / CLOSED
- Related alert:
- Runbook:
- Dashboard link:
- Logs link:
- Traces link:
- Snapshot captured at:

## 2. Impact
- User impact summary:
- Affected features:
- Start time (user impact):
- End time (service stabilized):

## 3. Detection Signal (Alert)
- Alert name:
- Alert fired time:
- Signal/metric:
- Threshold + duration:
- Detection channel:

## 4. Timeline
- HH:MM (KST) - 사용자 영향 시작
- HH:MM (KST) - 알림 발화
- HH:MM (KST) - snapshot captured / triage 시작
- HH:MM (KST) - 1차 대응
- HH:MM (KST) - 원인 특정
- HH:MM (KST) - 복구 조치 적용
- HH:MM (KST) - SLI 정상화 확인

## 5. Drilldown Evidence (Metrics / Logs / Traces)
- Metrics:
  - 대시보드/패널 또는 self-check 참고 위치:
  - 관측 증거:
- Logs:
  - 쿼리/필터:
  - 관측 증거:
- Traces:
  - traceId / span:
  - 관측 증거:

## 6. Actions
- Immediate actions:
  - 1)
  - 2)
- Recovery actions:
  - 1)
  - 2)
- Communication / handoff:
  - 1) on-call handoff digest 공유 여부:
  - 2) 공유 채널/대상:

## 7. Rollback
- Rollback needed: Yes / No
- If yes, what was rolled back:
- Rollback execution time:
- Rollback result:

## 8. KPI Calculation
- MTTD (Mean Time To Detect):
  - 정의: 사용자 영향 시작 ~ 최초 알림 발화
  - 계산식: `{alert_fired_time} - {impact_start_time}`
  - 결과:
- MTTR (Mean Time To Recover):
  - 정의: 알림 발화 ~ 복구(SLI 정상화)
  - 계산식: `{recovery_time} - {alert_fired_time}`
  - 결과:
- False Positive:
  - 정의: 사용자 영향 없음 + 조치 불필요 알림 여부
  - 결과: Yes / No
  - 근거:
- Noise Budget (weekly):
  - 주간 알림 건수:
  - P0/P1 비율:
  - 기준 충족 여부:

## 9. Follow-ups
- Action item 1:
  - owner:
  - due date:
- Action item 2:
  - owner:
  - due date:

## 10. Reporting / Sharing Pack
- Triage summary prepared: Yes / No
- Report draft prepared: Yes / No
- Sharing pack prepared: Yes / No
- Related weekly ops review link or note:
- Related runbook coverage / drift audit issue:

## 11. UI Publishing Checklist
- [ ] 운영 UI 또는 문서 뷰에서 incident 요약(심각도/시간/KPI) 조회 가능
- [ ] 운영자 화면 시간 표기가 보고서 타임존(`KST`)과 일치
- [ ] runbook/logs/traces 링크가 화면에서 유효
- [ ] KPI 계산값(MTTD/MTTR/False Positive)이 `docs/operability-kpi.md` 정의와 일치
- [ ] incident report draft / sharing pack / handoff digest 내용이 동일 incident 기준으로 모순 없이 생성됨
- [ ] self-check / recovery readiness / release readiness에서 관련 경고가 있으면 보고서 Notes에 반영됨

## 12. Notes
- 재발 방지 관점에서 알림 룰/런북/대시보드 개선점:
