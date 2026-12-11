# `identity` Schema Table 정의

- 작성 : TASK-00000010 (2026-12-12)
- Module : backend `identity` (BC-01 Identity & Account). 기능 21-01 ~ 21-12
- 형식 : 지침서 15절. 공통 정책(ID, 시각 UTC, FK, 등급 표기)은 [README.md](../README.md). 등급 : R(Restricted) / C(Confidential) / I(Internal) / P(Public) (SEC-DATA-001, CTRL-DATA-001)
- 오류 코드 이름은 [api-catalog.md](../../features/api-catalog.md) 4절, EBR Failure와 같다. "수렴"은 위반 시 오류 대신 기존 결과를 돌려주는 동작이다 ([constraints.md](../constraints.md) 1절).
- Hash Column(`*_hash`)은 모두 HMAC-SHA256 32 Byte다. Login Session·Ticket·Grant·Form Token·Web State는 SI-08, Email Link와 Email Keyed Hash는 SI-09 Key를 쓴다 (data-protection-design.md 3절, identity-access-design.md 2절). Key 교체 시 이전 Key로도 조회하므로 Key 버전 Column은 두지 않는다.

Table 목록 : `account`, `account_consent`, `account_deletion_step`, `login_session`, `email_link`, `reauth_grant`, `web_sns_verification`, `sns_registration_ticket`, `used_sns_credential`, `web_form_token`, `identity_cleanup_task`, `account_deletion_record`

---

## account

### 개요
- 설명 : 밥심로그 Account. Login Method(VO)와 Email Credential(VO)을 Column으로 펼친다.
- Domain 출처 : AG-01 Account Aggregate Root (Login Method V-01, Email Address V-02, Password Credential V-03)
- 보존 정책 : Account Deletion 완료 시 물리 삭제 (WA-13). `PENDING_VERIFICATION`은 생성 후 7일 경과 시 삭제 (WA-47). 삭제 후에는 `account_deletion_record`만 남는다 (WA-40)

### Columns
| Column | 논리 타입 | NULL | DEFAULT | 보안 등급 | 설명 | 출처 Rule |
|---|---|---|---|---|---|---|
| `id` | IDENTIFIER | N | | C | Account ID (UUIDv7). 재가입은 새 ID | EBR-SHARED-001, BR-USER-011 |
| `status` | CODE(24) | N | | C | `PENDING_VERIFICATION` / `ACTIVE` / `DELETING`. 초기값은 Login Method에 따라 다르므로 DEFAULT 없음 | BR-AUTH-009, BR-USER-006, 007 |
| `login_provider` | CODE(8) | N | | C | `GOOGLE` / `APPLE` / `KAKAO` / `EMAIL` | BR-AUTH-001, 004 |
| `provider_subject` | STRING(255) | Y | | C | SNS 고유 식별자(`sub`). NULL = Email Login Account | BR-AUTH-003, SEC-AUTHN-004 |
| `email` | STRING(254) | Y | | C | 입력 Email (앞뒤 공백 제거). Email Login만. SNS가 준 Email은 저장하지 않는다 (WA-23, SEC-DATA-005) | BR-AUTH-006 |
| `email_normalized` | STRING(254) | Y | | C | 소문자 정규화 Email. 로그인 조회·유일 Key. Column 암호화 안 함 (data-protection-design.md 2절) | BR-AUTH-005, EBR-IDENTITY-003 ① |
| `password_hash` | STRING(255) | Y | | R | Argon2id 인코딩 문자열(알고리즘·Parameter·Salt 포함). 원문 저장 금지 | BR-AUTH-007, 021, CTRL-AUTH-012 |
| `email_verified_at` | TIMESTAMP | Y | | C | Email 인증 완료 시각. NULL = 미인증 또는 SNS Account | BR-AUTH-010 |
| `age_confirmed_at` | TIMESTAMP | N | | C | 만 14세 이상 확인 시각 | WA-53, EBR-IDENTITY-004 ② |
| `deletion_requested_at` | TIMESTAMP | Y | | C | Account Deletion 최종 확인 시각. NULL = 삭제 요청 없음 | BR-USER-004 |
| `created_at` | TIMESTAMP | N | | C | 등록 시각 (미인증 정리 기준) | BR-AUTH-020 |
| `updated_at` | TIMESTAMP | N | | C | 마지막 변경 시각 | |

### Keys / Constraints
| 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|
| `pk_account` | PRIMARY KEY | `id` | | | |
| `uq_account_login_method` | UNIQUE | `login_provider`, `provider_subject` | 같은 SNS Login Method는 1개 Account (NULL끼리는 중복 아님) | `ACCOUNT_ALREADY_EXISTS` (내부) → 수렴 : 기존 Account로 로그인 | BR-AUTH-003, NFR-REL-003 |
| `uq_account_email_normalized` | UNIQUE | `email_normalized` | Email Login Account 사이 Email 유일 | `ACCOUNT_ALREADY_EXISTS` (내부) → 수렴 : 같은 접수 응답 + 안내 메일 (WA-52) | BR-AUTH-005 |
| `ck_account_status` | CHECK | `status` | `PENDING_VERIFICATION`, `ACTIVE`, `DELETING` | `INTERNAL_ERROR` | state-transition.md 1절 |
| `ck_account_login_provider` | CHECK | `login_provider` | `GOOGLE`, `APPLE`, `KAKAO`, `EMAIL` | `UNSUPPORTED_LOGIN_METHOD` | BR-AUTH-001 |
| `ck_account_login_method` | CHECK | `login_provider`, `provider_subject`, `email`, `email_normalized`, `password_hash` | `EMAIL`이면 Email·정규화 Email·비밀번호 Hash 필수이고 `provider_subject` NULL. SNS면 `provider_subject` 필수이고 Email·비밀번호 Hash NULL | `INTERNAL_ERROR` | BR-AUTH-004, WA-23 |
| `ck_account_email_length` | CHECK | `email`, `email_normalized` | NULL 또는 길이 3 ~ 254 | `INVALID_EMAIL_FORMAT` | BR-AUTH-006 |
| `ck_account_subject_length` | CHECK | `provider_subject` | NULL 또는 길이 1 ~ 255 | `INVALID_SNS_CREDENTIAL` | BR-AUTH-002 |
| `ck_account_pending_email` | CHECK | `status`, `login_provider` | `PENDING_VERIFICATION`은 `EMAIL`만 | `INTERNAL_ERROR` | EBR-IDENTITY-005 ① |
| `ck_account_verified` | CHECK | `login_provider`, `status`, `email_verified_at` | `EMAIL`이고 `PENDING_VERIFICATION`이 아니면 `email_verified_at` 필수 | `EMAIL_NOT_VERIFIED` | BR-AUTH-009 |
| `ck_account_deleting` | CHECK | `status`, `deletion_requested_at` | `DELETING`이면 `deletion_requested_at` 필수 | `INTERNAL_ERROR` | BR-USER-004, 006 |

### Foreign Keys
없음 (Aggregate Root, 다른 Table을 참조하지 않음).

### Indexes
| 이름 | Column (순서) | UNIQUE | Access Pattern |
|---|---|---|---|
| `pk_account` | `id` | Y | AP-ID-001 |
| `uq_account_login_method` | `login_provider`, `provider_subject` | Y | AP-ID-002 |
| `uq_account_email_normalized` | `email_normalized` | Y | AP-ID-003 |
| `ix_account_status_created` | `status`, `created_at` | N | AP-ID-004 |

### 입력 검증 값 (API / UI 공유)
| Column | 필수 | 길이 / 범위 | 형식 / 허용 값 |
|---|---|---|---|
| `email` | Email Sign Up·Login 시 Y | 3 ~ 254 | 앞뒤 공백 제거, `로컬부@도메인`(도메인에 `.` 1개 이상), 제어 문자 금지. 비교는 소문자 (EBR-IDENTITY-003 ①) |
| 비밀번호 (저장 안 함) | Y | 8 ~ 64 | 문자 종류 강제 없음, Email과 같으면 거부, 거부 목록 (EBR-IDENTITY-003 ③) |
| `login_provider` | Y | | Android : `GOOGLE`, `KAKAO`, `EMAIL` / iOS : + `APPLE` (WA-27) |
| `age_confirmed_at` | Y | | 만 14세 이상 확인 true (WA-53) |

---

## account_consent

### 개요
- 설명 : 약관·개인정보 처리 방침 동의 기록. 가입 동의와 재동의를 이력으로 추가만 한다 (이전 기록 유지).
- Domain 출처 : AG-01 내부 Consent(V-04) 컬렉션 → 하위 Table
- 보존 정책 : Account와 함께 삭제 (CASCADE)

### Columns
| Column | 논리 타입 | NULL | DEFAULT | 보안 등급 | 설명 | 출처 Rule |
|---|---|---|---|---|---|---|
| `id` | IDENTIFIER | N | | I | 식별자 | |
| `account_id` | IDENTIFIER | N | | C | 동의한 Account | BR-AUTH-008 |
| `document_type` | CODE(24) | N | | C | `TERMS_OF_SERVICE` / `PRIVACY_POLICY` | V-04 |
| `document_version` | STRING(20) | N | | C | 동의한 문서 버전 (설정 `CONSENT_DOCUMENT_VERSIONS`의 값) | AS-FEAT-014 |
| `consent_kind` | CODE(12) | N | | C | `SIGN_UP`(가입) / `RENEWAL`(재동의) | WA-64, EBR-IDENTITY-013 ③ |
| `agreed_at` | TIMESTAMP | N | | C | 동의 시각 | NFR-PRIV-001 |

### Keys / Constraints
| 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|
| `pk_acct_consent` | PRIMARY KEY | `id` | | | |
| `uq_acct_consent_doc_version` | UNIQUE | `account_id`, `document_type`, `document_version` | 같은 문서 같은 버전 동의는 1건 | 수렴 (이미 동의함 → 성공 응답) | EBR-IDENTITY-013 ③ |
| `ck_acct_consent_doc_type` | CHECK | `document_type` | `TERMS_OF_SERVICE`, `PRIVACY_POLICY` | `CONSENT_REQUIRED` | BR-AUTH-008 |
| `ck_acct_consent_version_len` | CHECK | `document_version` | 길이 1 ~ 20 | `CONSENT_REQUIRED` | BR-AUTH-008 |
| `ck_acct_consent_kind` | CHECK | `consent_kind` | `SIGN_UP`, `RENEWAL` | `INTERNAL_ERROR` | WA-64 |

### Foreign Keys
| 이름 | Column | 참조 | ON DELETE | ON UPDATE |
|---|---|---|---|---|
| `fk_acct_consent_account` | `account_id` | `identity.account.id` | CASCADE | RESTRICT |

### Indexes
| 이름 | Column (순서) | UNIQUE | Access Pattern |
|---|---|---|---|
| `uq_acct_consent_doc_version` | `account_id`, `document_type`, `document_version` | Y | AP-ID-001 (Account와 함께 읽기, 재동의 판정), FK Index |

### 입력 검증 값 (API / UI 공유)
| Column | 필수 | 길이 / 범위 | 형식 / 허용 값 |
|---|---|---|---|
| `document_type` + `document_version` | Y (필수 문서 모두) | 1 ~ 20 | 현재 버전과 같아야 함 (EBR-IDENTITY-004 ①) |

---

## account_deletion_step

### 개요
- 설명 : Account Deletion 진행 중 Module별 데이터 삭제 완료 기록. 모든 필수 Context가 완료되면 Account를 제거한다.
- Domain 출처 : AG-01 내부 (ABR-IDENTITY-016 Flow 2단계 "완료 Context 기록", BR-USER-005)
- 보존 정책 : Account와 함께 삭제 (CASCADE). 진행 기록 1년 보관 요구(SEC-DATA-006 "삭제 처리 기록")는 Audit(AUDIT-USER-002)로 충족

### Columns
| Column | 논리 타입 | NULL | DEFAULT | 보안 등급 | 설명 | 출처 Rule |
|---|---|---|---|---|---|---|
| `id` | IDENTIFIER | N | | I | 식별자 | |
| `account_id` | IDENTIFIER | N | | C | 삭제 중 Account | BR-USER-005 |
| `context_code` | CODE(16) | N | | I | `PROFILE` / `MEAL` / `QUOTA` (AccountDataPurged 발행 Module) | BR-USER-005 |
| `completed_at` | TIMESTAMP | N | | C | 완료 시각 | |

### Keys / Constraints
| 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|
| `pk_acct_del_step` | PRIMARY KEY | `id` | | | |
| `uq_acct_del_step_context` | UNIQUE | `account_id`, `context_code` | Context별 1건 | 수렴 (Job 재실행 멱등) | CF-11 멱등 |
| `ck_acct_del_step_context` | CHECK | `context_code` | `PROFILE`, `MEAL`, `QUOTA` | `INTERNAL_ERROR` | BR-USER-005 |

### Foreign Keys
| 이름 | Column | 참조 | ON DELETE | ON UPDATE |
|---|---|---|---|---|
| `fk_acct_del_step_account` | `account_id` | `identity.account.id` | CASCADE | RESTRICT |

### Indexes
| 이름 | Column (순서) | UNIQUE | Access Pattern |
|---|---|---|---|
| `uq_acct_del_step_context` | `account_id`, `context_code` | Y | AP-ID-008, FK Index |

### 입력 검증 값 (API / UI 공유)
없음 (내부 Job만 쓴다).

---

## login_session

### 개요
- 설명 : 기기별 Login Session. 사용·갱신 Credential은 HMAC 값만 저장한다.
- Domain 출처 : AG-02 Login Session Aggregate Root
- 보존 정책 : 종료(`REVOKED` 또는 갱신 기한 경과) 후 30일에 물리 삭제 (SEC-SESS-006, `identity.credential.purge` 1시간). Account 제거 전 모두 삭제 (ABR-IDENTITY-016)

### Columns
| Column | 논리 타입 | NULL | DEFAULT | 보안 등급 | 설명 | 출처 Rule |
|---|---|---|---|---|---|---|
| `id` | IDENTIFIER | N | | I | Session ID (`RequesterContext.session_id`) | |
| `account_id` | IDENTIFIER | N | | C | 로그인한 Account | BR-AUTH-018 |
| `status` | CODE(8) | N | `'ACTIVE'` | I | `ACTIVE` / `EXPIRED` / `REVOKED`. `EXPIRED`는 `expires_at`으로도 판정 | BR-AUTH-017 |
| `access_hash` | BINARY(32) | N | | R | 사용 Credential HMAC (SI-08) | SEC-SESS-006, CTRL-AUTH-002 |
| `refresh_hash` | BINARY(32) | N | | R | 현재 갱신 Credential HMAC | SEC-SESS-003 |
| `previous_refresh_hash` | BINARY(32) | Y | | R | 직전 갱신 Credential HMAC (재사용 감지). NULL = 갱신 이력 없음 | SEC-SESS-003 ③ |
| `expires_at` | TIMESTAMP | N | | I | 사용 Credential 만료 (발급·갱신 + 1시간) | EBR-IDENTITY-006 ②, WA-51 |
| `renewable_until` | TIMESTAMP | N | | I | 갱신 기한 (마지막 로그인·갱신 + 30일) | EBR-IDENTITY-006 ② |
| `revoked_reason` | CODE(24) | Y | | I | `LOGOUT` / `PASSWORD_RESET` / `ACCOUNT_DELETED` / `REFRESH_REUSE_DETECTED` / `OPERATOR_REVOKED`. NULL = 무효화 안 됨 | EBR-IDENTITY-006 ④ ~ ⑥, CTRL-AUTH-005 |
| `device_os` | CODE(8) | N | | C | `ANDROID` / `IOS` | IA-IDENTITY-009 |
| `created_at` | TIMESTAMP | N | | C | 발급 시각 | |
| `last_renewed_at` | TIMESTAMP | Y | | C | 마지막 갱신. NULL = 갱신 없음 | |
| `ended_at` | TIMESTAMP | Y | | I | 무효화 시각. NULL = 무효화 안 됨 (자연 만료는 `renewable_until`로 판정) | SEC-SESS-006 |
| `updated_at` | TIMESTAMP | N | | I | 마지막 변경 | |

### Keys / Constraints
| 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|
| `pk_login_session` | PRIMARY KEY | `id` | | | |
| `uq_login_session_access_hash` | UNIQUE | `access_hash` | Credential 유일 | `INTERNAL_ERROR` (난수 충돌 — 재발급) | SEC-SESS-006 |
| `uq_login_session_refresh_hash` | UNIQUE | `refresh_hash` | 같음 | `INTERNAL_ERROR` | SEC-SESS-003 |
| `uq_login_session_prev_refresh` | UNIQUE | `previous_refresh_hash` | 같음 (NULL 여러 건 허용) | `INTERNAL_ERROR` | SEC-SESS-003 ③ |
| `ck_login_session_status` | CHECK | `status` | `ACTIVE`, `EXPIRED`, `REVOKED` | `INTERNAL_ERROR` | state-transition.md 2절 |
| `ck_login_session_reason` | CHECK | `revoked_reason` | NULL 또는 5개 허용 값 | `INTERNAL_ERROR` | EBR-IDENTITY-006 |
| `ck_login_session_revoked` | CHECK | `status`, `revoked_reason`, `ended_at` | `REVOKED`이면 `revoked_reason`·`ended_at` 필수 | `INTERNAL_ERROR` | EBR-IDENTITY-006 |
| `ck_login_session_period` | CHECK | `expires_at`, `renewable_until` | `expires_at <= renewable_until` | `INTERNAL_ERROR` | EBR-IDENTITY-006 ② |
| `ck_login_session_hash_len` | CHECK | Hash 3개 | NULL 또는 32 Byte | `INTERNAL_ERROR` | ADR-005 |
| `ck_login_session_device_os` | CHECK | `device_os` | `ANDROID`, `IOS` | `VALIDATION_FAILED` | BR-AUTH-001 |

### Foreign Keys
| 이름 | Column | 참조 | ON DELETE | ON UPDATE |
|---|---|---|---|---|
| `fk_login_session_account` | `account_id` | `identity.account.id` | RESTRICT (다른 Aggregate. Account 제거 전 Session 삭제 — ABR-IDENTITY-016) | RESTRICT |

### Indexes
| 이름 | Column (순서) | UNIQUE | Access Pattern |
|---|---|---|---|
| `uq_login_session_access_hash` | `access_hash` | Y | AP-ID-010 |
| `uq_login_session_refresh_hash` | `refresh_hash` | Y | AP-ID-011 |
| `uq_login_session_prev_refresh` | `previous_refresh_hash` | Y | AP-ID-011 |
| `ix_login_session_acct_status` | `account_id`, `status` | N | AP-ID-012, AP-ID-013, FK Index |
| `ix_login_session_ended_at` | `ended_at` | N | AP-ID-014 |
| `ix_login_session_renewable` | `renewable_until` | N | AP-ID-014 |

### 입력 검증 값 (API / UI 공유)
| Column | 필수 | 길이 / 범위 | 형식 / 허용 값 |
|---|---|---|---|
| 갱신 Credential (Body) | Y | 43자 | base64url (저장은 Hash) |
| `device_os` | Y | | `ANDROID`, `IOS` |

---

## email_link

### 개요
- 설명 : Email 인증·비밀번호 재설정 Link. Link 값은 HMAC만 저장한다.
- Domain 출처 : AG-03 Email Link Aggregate Root
- 보존 정책 : 생성 후 8일(유효 최대 24시간 + 종료 후 7일)에 물리 삭제 (ASSUMPTION-SEC-011, `identity.credential.purge`). Account 제거·미인증 정리 시 먼저 삭제

### Columns
| Column | 논리 타입 | NULL | DEFAULT | 보안 등급 | 설명 | 출처 Rule |
|---|---|---|---|---|---|---|
| `id` | IDENTIFIER | N | | I | Link ID | |
| `account_id` | IDENTIFIER | N | | C | 대상 Account (Email Login만, BR-AUTH-012 — Application 보장) | BR-AUTH-012 |
| `purpose` | CODE(20) | N | | I | `EMAIL_VERIFICATION` / `PASSWORD_RESET` | V-04, state-transition.md 3절 |
| `link_hash` | BINARY(32) | N | | R | Link 값 HMAC (SI-09) | SEC-AUTHN-010, CTRL-AUTH-015 |
| `status` | CODE(12) | N | `'ISSUED'` | I | `ISSUED` / `USED` / `SUPERSEDED`. 만료는 `expires_at`으로 판정 (IA-IDENTITY-010) | BR-AUTH-010 |
| `expires_at` | TIMESTAMP | N | | I | 인증 24시간 / 재설정 1시간 | EBR-IDENTITY-007 ① |
| `created_at` | TIMESTAMP | N | | I | 발급 시각 (정리 기준) | |
| `used_at` | TIMESTAMP | Y | | I | 사용 시각. NULL = 미사용 | |
| `updated_at` | TIMESTAMP | N | | I | 마지막 변경 | |

### Keys / Constraints
| 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|
| `pk_email_link` | PRIMARY KEY | `id` | | | |
| `uq_email_link_link_hash` | UNIQUE | `link_hash` | 유일 | `INTERNAL_ERROR` (난수 충돌) | SEC-AUTHN-010 |
| `ck_email_link_purpose` | CHECK | `purpose` | 2개 허용 값 | `EMAIL_LINK_INVALID` | BR-AUTH-010 |
| `ck_email_link_status` | CHECK | `status` | `ISSUED`, `USED`, `SUPERSEDED` | `INTERNAL_ERROR` | state-transition.md 3절 |
| `ck_email_link_used` | CHECK | `status`, `used_at` | `USED`이면 `used_at` 필수 | `INTERNAL_ERROR` | BR-AUTH-010 |
| `ck_email_link_expiry` | CHECK | `expires_at`, `created_at` | `expires_at > created_at` | `INTERNAL_ERROR` | EBR-IDENTITY-007 ① |
| `ck_email_link_hash_len` | CHECK | `link_hash` | 32 Byte | `INTERNAL_ERROR` | ADR-005 |

### Foreign Keys
| 이름 | Column | 참조 | ON DELETE | ON UPDATE |
|---|---|---|---|---|
| `fk_email_link_account` | `account_id` | `identity.account.id` | RESTRICT (Account 제거 전 Link 삭제 — ABR-IDENTITY-016, 018) | RESTRICT |

### Indexes
| 이름 | Column (순서) | UNIQUE | Access Pattern |
|---|---|---|---|
| `pk_email_link` | `id` | Y | AP-ID-017 |
| `uq_email_link_link_hash` | `link_hash` | Y | AP-ID-015 |
| `ix_email_link_account_purpose` | `account_id`, `purpose`, `status` | N | AP-ID-016, AP-ID-018, FK Index |
| `ix_email_link_created_at` | `created_at` | N | AP-ID-019 |

### 입력 검증 값 (API / UI 공유)
| Column | 필수 | 길이 / 범위 | 형식 / 허용 값 |
|---|---|---|---|
| Link 값 (`token`) | Y | 43자 | base64url |

---

## reauth_grant

### 개요
- 설명 : 재인증 결과(Reauthentication Grant). App(같은 Login Session) 또는 Web(같은 Browser, WA-62)의 Account Deletion 1회에만 쓴다. Web 결과는 SNS 연결 해제용 값을 암호화해 최대 5분 함께 보관한다.
- Domain 출처 : 기능 설계 개념 (EBR-IDENTITY-009, 012, `ReauthenticationGrantRepository`) — Domain Aggregate 밖의 보안 기록
- 보존 정책 : 유효 5분. 사용 즉시 `encrypted_unlink_value` 비움. 만료 후 1일 내 물리 삭제 (`identity.credential.purge`, data-protection-design.md 7절)

### Columns
| Column | 논리 타입 | NULL | DEFAULT | 보안 등급 | 설명 | 출처 Rule |
|---|---|---|---|---|---|---|
| `id` | IDENTIFIER | N | | I | 식별자 | |
| `grant_hash` | BINARY(32) | N | | R | Grant 값 HMAC (SI-08) | CTRL-AUTH-002 |
| `account_id` | IDENTIFIER | N | | C | 대상 Account | EBR-IDENTITY-009 |
| `channel` | CODE(4) | N | | I | `APP` / `WEB` | WA-62 |
| `session_id` | IDENTIFIER | Y | | I | 발급한 Login Session (`APP`만) | EBR-IDENTITY-009 ① |
| `browser_binding_hash` | BINARY(32) | Y | | R | Browser 결합 Cookie 값 HMAC (`WEB`만) | EBR-IDENTITY-012 ④ |
| `encrypted_unlink_value` | BINARY | Y | | R | SNS 연결 해제용 Token, Application 암호화(Key `UNLINK_VALUE_ENCRYPTION_KEY`, 인증 암호화). `WEB`만, 사용·만료 즉시 NULL | EBR-IDENTITY-012 ⑤, SEC-PRIV-007, AS-FEAT-021 |
| `expires_at` | TIMESTAMP | N | | I | 발급 + 5분 | WA-51 |
| `used_at` | TIMESTAMP | Y | | I | 사용 시각. NULL = 미사용 | |
| `created_at` | TIMESTAMP | N | | I | 발급 시각 | |

### Keys / Constraints
| 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|
| `pk_reauth_grant` | PRIMARY KEY | `id` | | | |
| `uq_reauth_grant_grant_hash` | UNIQUE | `grant_hash` | 유일 | `INTERNAL_ERROR` | SEC-AUTHN-014 |
| `ck_reauth_grant_channel` | CHECK | `channel` | `APP`, `WEB` | `INTERNAL_ERROR` | WA-62 |
| `ck_reauth_grant_binding` | CHECK | `channel`, `session_id`, `browser_binding_hash`, `encrypted_unlink_value` | `APP` : `session_id` 필수, Browser·암호화 값 NULL / `WEB` : `browser_binding_hash` 필수, `session_id` NULL | `REAUTHENTICATION_REQUIRED` | EBR-IDENTITY-009, 012 |
| `ck_reauth_grant_used_clear` | CHECK | `used_at`, `encrypted_unlink_value` | 사용 후 암호화 값 NULL | `INTERNAL_ERROR` | EBR-IDENTITY-012 ⑤ |
| `ck_reauth_grant_hash_len` | CHECK | Hash 2개 | NULL 또는 32 Byte | `INTERNAL_ERROR` | ADR-005 |

### Foreign Keys
| 이름 | Column | 참조 | ON DELETE | ON UPDATE |
|---|---|---|---|---|
| `fk_reauth_grant_account` | `account_id` | `identity.account.id` | RESTRICT | RESTRICT |
| `fk_reauth_grant_login_session` | `session_id` | `identity.login_session.id` | CASCADE (발급 Session 없이는 쓸 수 없는 값) | RESTRICT |

### Indexes
| 이름 | Column (순서) | UNIQUE | Access Pattern |
|---|---|---|---|
| `uq_reauth_grant_grant_hash` | `grant_hash` | Y | AP-ID-021 |
| `ix_reauth_grant_account` | `account_id` | N | AP-ID-022, FK Index |
| `ix_reauth_grant_session` | `session_id` | N | FK Index |
| `ix_reauth_grant_expires_at` | `expires_at` | N | AP-ID-023 |

### 입력 검증 값 (API / UI 공유)
| Column | 필수 | 길이 / 범위 | 형식 / 허용 값 |
|---|---|---|---|
| Grant 값 | Y | 43자 | base64url |

---

## web_sns_verification

### 개요
- 설명 : Web SNS 본인 확인(Authorization Code 흐름)의 State. 10분·1회·시작한 Browser에만 결합 (WA-62).
- Domain 출처 : 기능 설계 개념 (EBR-IDENTITY-012 ②, `WebSnsVerificationRepository`)
- 보존 정책 : 만료 후 1일 내 물리 삭제 (`identity.credential.purge`)

### Columns
| Column | 논리 타입 | NULL | DEFAULT | 보안 등급 | 설명 | 출처 Rule |
|---|---|---|---|---|---|---|
| `id` | IDENTIFIER | N | | I | 식별자 | |
| `state_hash` | BINARY(32) | N | | R | `state` 값 HMAC (SI-08) | SEC-APP-004 |
| `provider` | CODE(8) | N | | I | `GOOGLE` / `APPLE` / `KAKAO` | EBR-IDENTITY-012 ① |
| `nonce_hash` | BINARY(32) | N | | R | nonce HMAC. ID Token nonce와 Hash로 비교 (원문 미보관 — IA-IDENTITY-022 `nonce`의 저장 형식 결정) | SEC-AUTHN-003 |
| `browser_binding_hash` | BINARY(32) | N | | R | Browser 결합 Cookie 값 HMAC | EBR-IDENTITY-012 ② |
| `expires_at` | TIMESTAMP | N | | I | 생성 + 10분 | EBR-IDENTITY-012 ② |
| `used_at` | TIMESTAMP | Y | | I | 사용 시각. NULL = 미사용 | |
| `created_at` | TIMESTAMP | N | | I | 생성 시각 | |

### Keys / Constraints
| 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|
| `pk_web_sns_verif` | PRIMARY KEY | `id` | | | |
| `uq_web_sns_verif_state_hash` | UNIQUE | `state_hash` | 유일 | `INTERNAL_ERROR` | EBR-IDENTITY-012 |
| `ck_web_sns_verif_provider` | CHECK | `provider` | `GOOGLE`, `APPLE`, `KAKAO` | `WEB_VERIFICATION_INVALID` | EBR-IDENTITY-012 ① |
| `ck_web_sns_verif_hash_len` | CHECK | Hash 3개 | 32 Byte | `INTERNAL_ERROR` | ADR-005 |

### Foreign Keys
없음 (Account 확인 전 단계).

### Indexes
| 이름 | Column (순서) | UNIQUE | Access Pattern |
|---|---|---|---|
| `uq_web_sns_verif_state_hash` | `state_hash` | Y | AP-ID-024 |
| `ix_web_sns_verif_expires_at` | `expires_at` | N | AP-ID-025 |

### 입력 검증 값 (API / UI 공유)
| Column | 필수 | 길이 / 범위 | 형식 / 허용 값 |
|---|---|---|---|
| `state` (Callback) | Y | 43자 | base64url |
| `provider` | Y | | `GOOGLE`, `APPLE`, `KAKAO` |

---

## sns_registration_ticket

### 개요
- 설명 : SNS 가입 Ticket (GLOSSARY). 처음 쓰는 SNS 계정 로그인 후 동의 화면 뒤 Account 등록에 1회 쓴다.
- Domain 출처 : 기능 설계 개념 (EBR-IDENTITY-011, AS-FEAT-004, `SnsRegistrationTicketRepository`)
- 보존 정책 : 유효 10분, 만료 후 1일 내 물리 삭제 (`identity.credential.purge`)

### Columns
| Column | 논리 타입 | NULL | DEFAULT | 보안 등급 | 설명 | 출처 Rule |
|---|---|---|---|---|---|---|
| `id` | IDENTIFIER | N | | I | 식별자 | |
| `ticket_hash` | BINARY(32) | N | | R | Ticket 값 HMAC (SI-08) | CTRL-AUTH-002 |
| `provider` | CODE(8) | N | | C | `GOOGLE` / `APPLE` / `KAKAO` | EBR-IDENTITY-011 ② |
| `provider_subject` | STRING(255) | N | | C | 검증된 SNS 식별자 (Client 값 불신) | SEC-AUTHZ-006 |
| `expires_at` | TIMESTAMP | N | | I | 발급 + 10분 | AS-FEAT-004 |
| `used_at` | TIMESTAMP | Y | | I | 사용 시각. NULL = 미사용 | |
| `created_at` | TIMESTAMP | N | | I | 발급 시각 | |

### Keys / Constraints
| 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|
| `pk_sns_reg_ticket` | PRIMARY KEY | `id` | | | |
| `uq_sns_reg_ticket_hash` | UNIQUE | `ticket_hash` | 유일 | `INTERNAL_ERROR` | EBR-IDENTITY-011 |
| `ck_sns_reg_ticket_provider` | CHECK | `provider` | 3개 허용 값 | `UNSUPPORTED_LOGIN_METHOD` | BR-AUTH-001 |
| `ck_sns_reg_ticket_subject_len` | CHECK | `provider_subject` | 길이 1 ~ 255 | `INVALID_SNS_CREDENTIAL` | BR-AUTH-002 |
| `ck_sns_reg_ticket_hash_len` | CHECK | `ticket_hash` | 32 Byte | `INTERNAL_ERROR` | ADR-005 |

### Foreign Keys
없음 (Account 생성 전).

### Indexes
| 이름 | Column (순서) | UNIQUE | Access Pattern |
|---|---|---|---|
| `uq_sns_reg_ticket_hash` | `ticket_hash` | Y | AP-ID-026 |
| `ix_sns_reg_ticket_expires_at` | `expires_at` | N | AP-ID-027 |

### 입력 검증 값 (API / UI 공유)
| Column | 필수 | 길이 / 범위 | 형식 / 허용 값 |
|---|---|---|---|
| Ticket 값 | Y | 43자 | base64url |

---

## used_sns_credential

### 개요
- 설명 : 검증에 쓴 SNS ID Token의 사용 기록. 같은 Token 재사용을 거부한다.
- Domain 출처 : 기능 설계 개념 (EBR-IDENTITY-002 ②, SEC-AUTHN-003, `UsedSnsCredentialRepository`)
- 보존 정책 : Token `exp` 경과 후 1일 내 물리 삭제 (`identity.credential.purge`)

### Columns
| Column | 논리 타입 | NULL | DEFAULT | 보안 등급 | 설명 | 출처 Rule |
|---|---|---|---|---|---|---|
| `id` | IDENTIFIER | N | | I | 식별자 | |
| `provider` | CODE(8) | N | | I | `GOOGLE` / `APPLE` / `KAKAO` | |
| `credential_id` | STRING(128) | N | | R | `jti` 또는 ID Token SHA-256 16진수 (64자) | identity-access-design.md 2절 |
| `expires_at` | TIMESTAMP | N | | I | Token `exp` | |
| `created_at` | TIMESTAMP | N | | I | 사용 시각 | |

### Keys / Constraints
| 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|
| `pk_used_sns_cred` | PRIMARY KEY | `id` | | | |
| `uq_used_sns_cred_provider_id` | UNIQUE | `provider`, `credential_id` | 같은 Token 1회 | `INVALID_SNS_CREDENTIAL` (`mark_used` = false) | EBR-IDENTITY-002 ②, SEC-AUTHN-003 |
| `ck_used_sns_cred_provider` | CHECK | `provider` | 3개 허용 값 | `INTERNAL_ERROR` | BR-AUTH-001 |
| `ck_used_sns_cred_id_len` | CHECK | `credential_id` | 길이 1 ~ 128 | `INVALID_SNS_CREDENTIAL` | SEC-AUTHN-003 |

### Foreign Keys
없음.

### Indexes
| 이름 | Column (순서) | UNIQUE | Access Pattern |
|---|---|---|---|
| `uq_used_sns_cred_provider_id` | `provider`, `credential_id` | Y | AP-ID-028 |
| `ix_used_sns_cred_expires_at` | `expires_at` | N | AP-ID-029 |

### 입력 검증 값 (API / UI 공유)
| Column | 필수 | 길이 / 범위 | 형식 / 허용 값 |
|---|---|---|---|
| ID Token (원문 저장 안 함) | Y | ≤ 8,192자 | JWT (entry-point-controls.md 3절 #1) |

---

## web_form_token

### 개요
- 설명 : Web 안내 페이지 Form의 CSRF Token. Hash + 용도 + 대상을 저장하고 제출 1회만 허용한다.
- Domain 출처 : 보안 아키텍처 결정 (identity-access-design.md 2절 "Web Form Token", CTRL-APP-006). 기능 설계에 Repository Port가 없다 → OQ-DB-004
- 보존 정책 : 유효 30분, 만료 후 1일 내 물리 삭제 (`identity.credential.purge`)

### Columns
| Column | 논리 타입 | NULL | DEFAULT | 보안 등급 | 설명 | 출처 Rule |
|---|---|---|---|---|---|---|
| `id` | IDENTIFIER | N | | I | 식별자 | |
| `token_hash` | BINARY(32) | N | | R | Form Token HMAC (SI-08) | CTRL-APP-006 |
| `purpose` | CODE(24) | N | | I | `EMAIL_VERIFICATION` / `PASSWORD_RESET` / `ACCOUNT_DELETION` / `SNS_ACCOUNT_DELETION` | api-catalog.md 2.6절 W1 ~ W11 |
| `target_hash` | BINARY(32) | Y | | R | 대상 결합 값 (Email Link Hash 또는 Browser 결합 Hash). NULL = Form 종류만 결합 | identity-access-design.md 2절 |
| `expires_at` | TIMESTAMP | N | | I | 발급 + 30분 | identity-access-design.md 2절 |
| `used_at` | TIMESTAMP | Y | | I | 제출 시각. NULL = 미사용 | |
| `created_at` | TIMESTAMP | N | | I | 발급 시각 | |

### Keys / Constraints
| 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|
| `pk_web_form_token` | PRIMARY KEY | `id` | | | |
| `uq_web_form_token_hash` | UNIQUE | `token_hash` | 유일 | `INTERNAL_ERROR` | CTRL-APP-006 |
| `ck_web_form_token_purpose` | CHECK | `purpose` | 4개 허용 값 | `INTERNAL_ERROR` | CTRL-APP-006 |
| `ck_web_form_token_hash_len` | CHECK | Hash 2개 | NULL 또는 32 Byte | `INTERNAL_ERROR` | ADR-005 |

### Foreign Keys
없음.

### Indexes
| 이름 | Column (순서) | UNIQUE | Access Pattern |
|---|---|---|---|
| `uq_web_form_token_hash` | `token_hash` | Y | AP-ID-030 |
| `ix_web_form_token_expires_at` | `expires_at` | N | AP-ID-031 |

### 입력 검증 값 (API / UI 공유)
| Column | 필수 | 길이 / 범위 | 형식 / 허용 값 |
|---|---|---|---|
| Form Token (Hidden Field) | Y | 43자 | base64url |

---

## identity_cleanup_task

### 개요
- 설명 : SNS 연결 해제 실패 정리 작업. Account 제거 후에도 남는다 (IA-IDENTITY-013).
- Domain 출처 : AG-09 Cleanup Task (kind `SNS_UNLINK`)
- 보존 정책 : `DONE`·`MANUAL_CLOSED` 후 30일에 물리 삭제 (SEC-DATA-006 "Cleanup Task 완료 후 30일" — 이 설계에서 확정). `provider_subject`(C)가 남으므로 완료 즉시 삭제 대상 목록에 포함

### Columns
| Column | 논리 타입 | NULL | DEFAULT | 보안 등급 | 설명 | 출처 Rule |
|---|---|---|---|---|---|---|
| `id` | IDENTIFIER | N | | I | Task ID | |
| `kind` | CODE(24) | N | `'SNS_UNLINK'` | I | `SNS_UNLINK`만 (identity) | AG-09 |
| `account_id` | IDENTIFIER | N | | C | 삭제된 Account ID (FK 없음 — Account 제거 후에도 유지) | BR-USER-008 |
| `provider` | CODE(8) | N | | C | `GOOGLE` / `APPLE` / `KAKAO` | SEC-PRIV-007 |
| `provider_subject` | STRING(255) | N | | C | 연결 해제에 필요한 최소 값. 연결 해제용 Token은 저장 안 함 | IA-IDENTITY-013, CTRL-AUTHZ-008 |
| `status` | CODE(16) | N | `'PENDING'` | I | `PENDING` / `DONE` / `NEEDS_OPERATOR` / `MANUAL_CLOSED` | EBR-IDENTITY-010, CTRL-AUTHZ-008 |
| `attempt_count` | INTEGER | N | `0` | I | 시도 횟수 (상한 설정값, 기본 10) | BR-USER-009 |
| `next_attempt_at` | TIMESTAMP | Y | | I | 다음 시도. NULL = 재시도 없음 | NFR-REL-006 |
| `last_error_code` | STRING(64) | Y | | I | 마지막 실패 분류 (`RETRYABLE` 원인 코드 등, 개인 데이터 없음) | NFR-OPER-005 |
| `closed_reason_code` | CODE(32) | Y | | I | `MANUAL_CLOSED` 사유 코드. 상세 사유는 AUDIT-OPS-007 | CTRL-AUTHZ-008 |
| `created_at` | TIMESTAMP | N | | I | 생성 | |
| `updated_at` | TIMESTAMP | N | | I | 마지막 변경 | |
| `completed_at` | TIMESTAMP | Y | | I | `DONE`·`MANUAL_CLOSED` 시각 (보존 기준) | |

### Keys / Constraints
| 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|
| `pk_id_cleanup_task` | PRIMARY KEY | `id` | | | |
| `ck_id_cleanup_task_kind` | CHECK | `kind` | `SNS_UNLINK` | `INTERNAL_ERROR` | AG-09 |
| `ck_id_cleanup_task_provider` | CHECK | `provider` | 3개 허용 값 | `INTERNAL_ERROR` | SEC-PRIV-007 |
| `ck_id_cleanup_task_status` | CHECK | `status` | 4개 허용 값 | `INTERNAL_ERROR` | EBR-IDENTITY-010 |
| `ck_id_cleanup_task_attempts` | CHECK | `attempt_count` | 0 이상 | `INTERNAL_ERROR` | BR-USER-009 |
| `ck_id_cleanup_task_pending` | CHECK | `status`, `next_attempt_at` | `PENDING`이면 `next_attempt_at` 필수 | `INTERNAL_ERROR` | NFR-REL-006 |
| `ck_id_cleanup_task_completed` | CHECK | `status`, `completed_at` | `DONE`·`MANUAL_CLOSED`이면 `completed_at` 필수 | `INTERNAL_ERROR` | EBR-IDENTITY-010 ④ |

### Foreign Keys
없음 (`account_id`는 Account 제거 후에도 남는 식별자 — README 7절).

### Indexes
| 이름 | Column (순서) | UNIQUE | Access Pattern |
|---|---|---|---|
| `ix_id_cleanup_task_status_next` | `status`, `next_attempt_at` | N | AP-ID-034, AP-OPS-003 |
| `ix_id_cleanup_task_completed` | `completed_at` | N | AP-ID-035 |

### 입력 검증 값 (API / UI 공유)
없음 (내부 Job·운영 Script만).

---

## account_deletion_record

### 개요
- 설명 : Account Deletion 기록 (Account ID·삭제 일시만). Backup 복원 후 재삭제 기준이자 삭제 이행 증빙.
- Domain 출처 : AG-04 Account Deletion Record Aggregate Root
- 보존 정책 : 삭제 일시 후 1년 (OQ-DOMAIN-009 결정, SEC-DATA-006). Backup 최대 보관(14일)보다 먼저 지우지 않는다. 삭제는 하한(365일)이 고정된 정리 함수 `identity.purge_expired_deletion_record()`만 (monitoring-design.md 2절)

### Columns
| Column | 논리 타입 | NULL | DEFAULT | 보안 등급 | 설명 | 출처 Rule |
|---|---|---|---|---|---|---|
| `id` | IDENTIFIER | N | | I | 대리 키 | |
| `account_id` | IDENTIFIER | N | | C | 삭제한 Account ID (FK 없음 — Account는 제거됨) | BR-USER-010, WA-40 |
| `deleted_at` | TIMESTAMP | N | | C | 삭제 일시 (최종 확인 시각) | WA-40 |

그 밖의 Column(Email, Login Method, 식사 데이터)은 두지 않는다 (BR-USER-010, CTRL-LOG-003).

### Keys / Constraints
| 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|
| `pk_acct_del_record` | PRIMARY KEY | `id` | | | |
| `uq_acct_del_record_account` | UNIQUE | `account_id` | Account당 1건 | 수렴 (중복 무시, IA-IDENTITY-011) | EBR-IDENTITY-010 ① |

### Foreign Keys
없음.

### Indexes
| 이름 | Column (순서) | UNIQUE | Access Pattern |
|---|---|---|---|
| `uq_acct_del_record_account` | `account_id` | Y | AP-ID-036, AP-OPS-005 |
| `ix_acct_del_record_deleted_at` | `deleted_at` | N | AP-ID-037 |

### 입력 검증 값 (API / UI 공유)
없음.
