# Functional Specification Assumptions

- 작성 : TASK-00000008 (2026-12-12)
- 우선순위 : D(확정 결정) > PLAN/Require.md > WA(작업 가정) > 이 문서의 AS-FEAT. AS-FEAT는 위 문서에 없는 세부를 설계하려고 둔 가정이며, 사용자 답변·상위 결정이 나오면 해당 Feature만 고친다.
- "질문" 열이 있으면 [open-questions.md](open-questions.md)와 `TASKS/TASK-00000008/open-request.md`에 확인 요청이 있다.

| ID | 가정 | 근거 / 이유 | 영향 Feature | 질문 / 상태 |
|---|---|---|---|---|
| AS-FEAT-001 | Feature ID의 DOMAIN은 Use Case DOMAIN(AUTH, USER, MEAL ...)이 아니라 **Module 이름**(IDENTITY, PROFILE, MEAL, QUOTA, INTAKE, SHARED, OPS)을 쓴다 | 지침서 14절은 UC DOMAIN을 권하지만, 하나의 UC(UC-USER-002)가 여러 Module에 걸치고 코드 위치(Module)와 ID를 맞추는 것이 추적에 유리. UC 연결은 각 Feature의 Related Use Cases와 feature-traceability.md 2절로 유지 | 전체 | - |
| AS-FEAT-002 | ~~가정~~ → **WA-61로 확정** : 양만 바꾸고 이전 양이 있으면 AI 재추정 없이 비례 계산(새 값 = 이전 값 × 새 양 / 이전 양), Recognition Limit 미사용 | WA-61 (Q-56 답) | EBR-MEAL-003, ABR-MEAL-005, 014, 019 | Closed (WA-61) |
| AS-FEAT-003 | ~~가정(저장과 함께 반영)~~ → **WA-63으로 대체** : 수정 저장 시 AI 재추정을 1회(모든 AI 변경 묶음, Limit 1회) 호출하고 결과를 저장 전 확인 화면에 보여 준 뒤 확정한다. 이를 위해 Correction Preview(EBR-MEAL-009, ABR-MEAL-019, `POST .../correction-previews`)를 추가했고, 확정(PATCH)은 AI를 부르지 않는다 | WA-63 (Q-58 답) | EBR-MEAL-009, ABR-MEAL-014, 019, 105, IA-MEAL-002, 013, 103 | Closed (WA-63) |
| AS-FEAT-004 | SNS 첫 로그인은 **SNS 가입 Ticket**(10분, 1회 사용)을 발급하고 동의 후 Ticket으로 가입을 완료한다 | ID Token 재사용 금지(SEC-AUTHN-003)와 동의 화면 사이의 연결 수단 필요 | EBR-IDENTITY-011, ABR-IDENTITY-001, 002 | - |
| AS-FEAT-005 | 날짜를 판단하는 API는 `X-Time-Zone`(IANA)이 **필수**이며, 없으면 Asia/Seoul로 대신하지 않고 거부한다 | WA-22(기기 시간대 기준), BR-MEAL-015 | 날짜 의존 API 전체 | - |
| AS-FEAT-006 | Calorie·Macro·양은 Decimal **소수 1자리**(반올림 Half-Up), Goal은 정수 | 표시 단위와 합계 일치(NFR-INTEG-004) | EBR-SHARED-002 | - |
| AS-FEAT-007 | 식사 일시 허용 범위 : 현재 + 5분 이하, 2000-01-01 이후 | OQ-DOMAIN-011 미정 상태에서 기기 시계 오차만 허용 | EBR-MEAL-005 | OQ-FEAT-002 (= OQ-DOMAIN-011, 기존 질문) |
| AS-FEAT-008 | Recognition Result·Meal Record의 Food Item은 **최대 20개** | 요청 크기·AI 응답 불신(SEC-APP-008) | EBR-MEAL-004, 007, IA-MEAL-001, 002 | - |
| AS-FEAT-009 | 오류 코드는 business-rules.md 8절 Domain 코드를 기준으로 하고, common-foundation.md 3.1절 예시 코드 중 이름이 다른 것은 Domain 코드로 통일한다 (api-catalog.md 4절 "대체" 열) | 한 오류에 코드 하나 | api-catalog.md, 모든 IA Error Mapping | OQ-FEAT-005 (Architecture 문서 동기화) |
| AS-FEAT-010 | 5MB = 5 × 1,048,576 byte. 미저장 Draft는 생성 후 **6시간** 뒤 만료(`DISCARDED`) | 임시 Meal Photo 정리 기준(6시간, data-architecture.md 4.2절)과 같게 | EBR-MEAL-001, 006 | - |
| AS-FEAT-011 | Draft 상태 `RECOGNIZING`은 "인식 요청 대기"와 "인식 진행 중"을 함께 뜻한다 (상태 추가 없음) | state-transition.md 4절 상태 목록 유지 | EBR-MEAL-006 | - |
| AS-FEAT-012 | 미래 날짜·미래 월 조회는 거부(`VALIDATION_FAILED`)한다 | 기록이 있을 수 없음, OQ-007 미정 부분 | ABR-INTAKE-001, 002, EBR-INTAKE-101 | - |
| AS-FEAT-013 | ~~가정(Web 삭제는 Email만)~~ → **WA-62로 대체** : Email Account는 Web 로그인 후 삭제, SNS Account는 Web에서 해당 SNS 로그인으로 본인 확인 후 삭제 요청 접수 → Server 처리 (기능 21-11) | WA-62 (Q-57 답) | ABR-IDENTITY-020, 022 ~ 024, IA-IDENTITY-006, 021 ~ 023 | Closed (WA-62) |
| AS-FEAT-014 | 동의 문서 버전·제목은 설정값으로 관리하고, 문서 본문은 Web 페이지 Template로 제공한다 | 문서 변경이 코드 배포 없이 가능하도록 하되 재동의는 제공 안 함(AS-FEAT-018) | EBR-IDENTITY-004, IA-IDENTITY-020 | - |
| AS-FEAT-015 | AI 호출 요청의 멱등성은 Recognition 예약의 (Account, Idempotency Key) 유일성으로 보장하고, 별도 범용 Idempotency 저장소는 두지 않는다 | ADR-009 예약 구조 재사용 | EBR-QUOTA-001, IA-QUOTA-004 | OQ-FEAT-006 (DB 설계 확인) |
| AS-FEAT-016 | Direct Entry는 Server가 Draft 상태(`LIMIT_REACHED` / `AI_UNAVAILABLE`, 전체 상한 포함)로 허용 여부를 판정한다. App 표시만으로 허용하지 않는다 | WA-50, SEC-AUTHZ-006 | EBR-MEAL-006, ABR-MEAL-009 | - |
| AS-FEAT-017 | 비밀번호 재설정 완료 시 "비밀번호 변경 알림" 메일을 보낸다 (Should) | RG-04, SEC-AUTHN-013 ④ | ABR-IDENTITY-008 | - |
| AS-FEAT-018 | ~~가정(재동의 미제공)~~ → **WA-64로 대체** : 중요 변경 시 다음 App 실행 때 재동의, 동의 전 기능 제한 (기능 21-12) | WA-64 (Q-59 답) | EBR-IDENTITY-013, ABR-IDENTITY-010, 013, 025, 109 | Closed (WA-64) |
| AS-FEAT-019 | Meal Record 삭제도 `version`을 받아 수정과 같은 충돌 검사를 한다. 이미 삭제된 대상은 성공(204)과 같다 | 다른 기기에서 수정된 내용을 모르고 삭제하는 것 방지, BR-MEAL-022 | ABR-MEAL-015, IA-MEAL-002 | - |
| AS-FEAT-020 | 인증·재설정 메일은 요청 안에서 Commit 후 바로 보내고, 실패 시 `MAIL_SEND_FAILED`(503)로 알린다. 메일 재시도 Job은 두지 않는다 | 사용자가 재발송으로 회복 가능, Link는 이미 발급되어 재발송 시 이전 Link가 대체됨 | ABR-IDENTITY-003, 004, 007, IA-IDENTITY-019 | - |
| AS-FEAT-021 | Web SNS 본인 확인에서 받은 연결 해제용 값(provider Token)은 Web 삭제 확인 결과와 함께 **암호화해 최대 5분** 보관하고, 삭제 확정 직후 연결 해제에 쓰고 지운다. 확인만 하고 떠나면 만료 시 삭제 | SEC-PRIV-007(장기 저장 금지, 재인증 값 사용)과 WA-62(Web에서 접수 후 Server 처리)를 함께 만족하는 최소 보관 | EBR-IDENTITY-012, ABR-IDENTITY-023, 024, IA-IDENTITY-012 | - |
| AS-FEAT-022 | 재동의 전 허용 기능(`ESSENTIAL`) = 동의 문서 조회, 재동의, 내 Account, Session 갱신, Logout, 재인증·Account Deletion. 나머지 인증 필요 기능은 `CONSENT_RENEWAL_REQUIRED`(403) | WA-64 "동의 전 기능 사용 제한" + 동의 거부 시 떠날 권리 | EBR-IDENTITY-013, api-catalog.md 2.7절 | - |
| AS-FEAT-023 | 수정 확인 화면에서 취소해도 Correction Preview 생성 때 쓴 Recognition 1회는 돌려주지 않는다 (실제 AI 호출) | WA-63 "저장 시점 1회 호출", ADR-009 확정 규칙 | EBR-MEAL-009 ⑤ | - |
| AS-FEAT-024 | "중요 변경"은 운영자가 동의 문서 설정의 재동의 기준 버전을 올리는 것으로 표시한다 (중요 여부 판단은 운영자·법무 판단, 시스템은 기준 버전만 비교) | WA-64, 설정으로 배포 없이 반영 | EBR-IDENTITY-013, IA-IDENTITY-020 | - |
