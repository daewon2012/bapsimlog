# 밥심로그 Security Assumptions

- 작성 : TASK-00000006 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/security.md` 104절
- 확정 정책과 섞지 않기 위해 보안 가정을 따로 모았다. 가정은 사용자 확인(`TASKS/TASK-00000006/open-request.md`) 전까지 설계 기준으로만 쓰며, 답변이 다르면 해당 정책의 값만 바꾼다 (정책 ID 유지).
- 수치 가정은 근거(공개 보안 기준)가 있는 값만 두었다. 근거가 없는 값은 TBD로 남겼다 (예 : 출처 단위 Rate Limit 값 → 보안 Architecture).

## 1. 보안 가정 (ASSUMPTION-SEC)

| ID | 가정 | 근거 (Reason) | 사용 정책 | 확인 질문 | Status |
|---|---|---|---|---|---|
| ASSUMPTION-SEC-001 | 비밀번호 8 ~ 64자, 문자 조합 강제 없음, Email과 같은 값·흔한/유출 비밀번호 거부, 주기적 변경 없음 | NIST SP 800-63B (Memorized Secret) 권고. 요구사항에 규칙 값 없음 (BR-AUTH-007 TBD) | SEC-AUTHN-006 | Q-46 | Needs Validation |
| ASSUMPTION-SEC-002 | 같은 Email 연속 5회 실패 → 15분 대기, 영구 잠금 없음, 출처 단위 제한 병행 | OWASP Authentication Cheat Sheet (계정 잠금과 DoS 균형) | SEC-AUTHN-009 | Q-46 | Needs Validation |
| ASSUMPTION-SEC-003 | 메일 발송 : 같은 Email·용도 60초 간격, 1시간 5회, 24시간 10회 | 일반적인 OTP·인증 메일 재발송 관행, 초기 규모(WA-34) | SEC-AUTHN-012 | Q-46 | Needs Validation |
| ASSUMPTION-SEC-004 | Login Session : 사용 Credential 1시간, 갱신 가능 기한 마지막 갱신 후 30일(Sliding), 절대 상한 없음 | OWASP Session Management·OAuth 2.0 보안 권고(짧은 사용 Credential + Rotation 갱신), 모바일 App 사용 관행, WA-28 | SEC-SESS-002 | Q-46 | Needs Validation |
| ASSUMPTION-SEC-005 | Email 인증 Link 24시간, 비밀번호 재설정 Link 1시간 | OWASP Forgot Password Cheat Sheet (재설정 Token은 짧게), 인증 메일은 수신 지연을 고려해 길게 | SEC-AUTHN-010 | Q-46 | Needs Validation |
| ASSUMPTION-SEC-006 | Account Deletion 재인증 결과는 5분 동안 1회만 유효 | 민감 작업 재인증 관행 (OWASP ASVS 재인증 요구) | SEC-AUTHN-014 | Q-46 | Needs Validation |
| ASSUMPTION-SEC-007 | 보안 Audit·운영 기록·Account Deletion 처리 기록·Account Deletion Record 보관 1년 | 개인정보 처리 시스템 접속 기록 1년 이상 보관 국내 기준 관행. Backup 최대 보관(14일)보다 길어야 재삭제 가능 (WA-40) | SEC-AUDIT-006, SEC-DATA-006 | Q-46, Q-50 | Needs Validation |
| ASSUMPTION-SEC-008 | 개인정보 보호법(대한민국)이 적용된다 | 국내 출시·한국어 (WA-12), 국내 User 개인정보 처리 | SEC-PRIV-001 ~ 010 | Q-50 | Needs Validation |
| ASSUMPTION-SEC-009 | 외부 AI 서비스 전송은 처리위탁으로 다룰 수 있다 (제공자가 학습 등 자기 목적에 쓰지 않는 조건) | 제공자 선정 전 (WA-09). 조건 불충족 시 제3자 제공 | SEC-PRIV-004, SEC-DATA-005 | Q-49 | Needs Validation |
| ASSUMPTION-SEC-010 | Pub Host는 공개 Domain과 공인 TLS 인증서를 가질 수 있다 | WA-17 (외부 HTTPS 경로 가정), Email Link·App Links에 필요 | SEC-NET-002, 005, 010 | Q-51 | Needs Validation |
| ASSUMPTION-SEC-011 | 끝난 Login Session 기록은 30일, Email Link 기록은 7일 후 삭제 | 최소 보관 원칙. 조사에 필요한 사실은 Audit(1년)에 있음 | SEC-SESS-006, SEC-DATA-006 | Q-46 | Needs Validation |
| ASSUMPTION-SEC-012 | 임시(`TEMPORARY`) Meal Photo 보관 상한 24시간 (실제 정리 기준 시간은 Architecture에서 이 안에서 결정) | 저장 전 취소·이탈 후 사진 잔존 최소화 (WA-24, NFR-PRIV-005) | SEC-FILE-004 | Q-46 | Needs Validation |
| ASSUMPTION-SEC-013 | 만 14세 미만 가입은 받지 않는다 — 가입 시 "만 14세 이상" 확인 | 개인정보 보호법상 아동 개인정보 처리 시 법정대리인 동의 필요. 요구사항에 연령 정책 없음 | SEC-PRIV-003 ⑤ | Q-48 | Needs Validation |
| ASSUMPTION-SEC-014 | Test·Stage Host에는 Test 데이터만 있고 실제 User(일반 공개 사용자) 개인정보가 없다 | 1차 범위는 내부 테스트 배포 (WA-10), Test·Stage는 내부망 | SEC-NET-006, SEC-DATA-009 | - | Needs Validation |
| ASSUMPTION-SEC-015 | SNS Token(갱신 Token 등)을 Account Deletion 대비로 장기 보관하지 않고, 연결 해제는 재인증 때 받은 값으로 수행한다 | 저장 Secret 최소화. Apple 해지는 Authorization Code·Token 필요 | SEC-PRIV-007, SEC-AUTHN-014 | - (Architecture 확인) | Needs Validation |
| ASSUMPTION-SEC-016 | Operator는 1명(개발자 겸임)이다 | BC-03, GLOSSARY Operator | SEC-AUTHZ-007, RISK-SEC-008 | - | Needs Validation |

## 2. 사용한 작업 가정 (WA)과 요구사항 해석 (AS)

| ID | 사용 내용 | 사용 정책 |
|---|---|---|
| WA-02, WA-27 | Login Method (Google·Kakao·Email, iOS는 Apple 추가) | SEC-AUTHN-003, 2절 |
| WA-05 | 로그인 후 사용, Offline 저장 없음 | SEC-AUTHN-001, SEC-DEVICE-002 |
| WA-06 | 관리자 Web·App Role 없음 | SEC-AUTHZ-007, SEC-AUTHN-016 |
| WA-09 | 외부 Vision LLM AI 서비스, Adapter 교체 | SEC-APP-008, SEC-DATA-005, SEC-PRIV-004 |
| WA-10, WA-12 | 내부 테스트 배포, 국내·한국어 | SEC-PRIV-001, ASSUMPTION-SEC-008, 014 |
| WA-13, WA-16, WA-30, WA-40 | Account Deletion, Meal Photo 보관, 부분 실패 재시도, Backup 내 삭제 데이터 처리 | SEC-DATA-006, 007, SEC-BACKUP-004 |
| WA-14, WA-25, WA-38 | Recognition Limit, 사용 수 기준, 전체 AI 상한 | SEC-AUTHZ-008, SEC-APP-006 |
| WA-15 | App Variant 무관 API | authorization.md 3.3, SEC-API |
| WA-17, WA-18 | Pub Host HTTPS 경로, Test·Stage Outbound 가능 | SEC-NET-002, 006, 007 |
| WA-19, WA-26, WA-41 | Email Login·인증·재설정, Web 안내 페이지 | SEC-AUTHN-010, 011, SEC-APP-003, 004 |
| WA-22, WA-29 | 시간대, 촬영 일시 사용 | SEC-FILE-002, SEC-PRIV-010 |
| WA-23 | Login Method별 별도 Account | SEC-AUTHN-004 |
| WA-24 | 미저장 Recognition Result 버림 | SEC-DEVICE-002, SEC-FILE-004 |
| WA-28 | 여러 기기 로그인 | SEC-SESS-005 |
| WA-31, WA-36, WA-48 | 입력 범위 | SEC-APP-001, SEC-FILE-001 |
| WA-34, WA-35 | 규모·단일 Host, Backup 14일 | SEC-NET-001, SEC-BACKUP-004 |
| WA-39, WA-50 | Direct Entry 제공 조건 | SEC-AUTHZ-008 |
| WA-47 | 미인증 Account 7일 자동 삭제 | SEC-AUTHN-015 |
| AS-01 | 인증 전 허용 요청 범위 | SEC-AUTHN-001 (Validated — 공개 문서·최소 App 버전 확인 추가) |
| AS-04 | 동의 시각·문서 버전 기록 | SEC-PRIV-003 (Validated) |
