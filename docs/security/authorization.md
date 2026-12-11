# 밥심로그 Authorization 정책

- 작성 : TASK-00000006 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/security.md` 24 ~ 34절, 75절, 110절, 115절
- 상위 문서 : [security-policy.md](security-policy.md), 인증은 [authentication.md](authentication.md)
- Related Features : Feature 설계(TASK-00000008) 전이므로 TBD. 모든 정책 Status `Draft`.

---

## 1. Overview

```text
Authentication : 당신은 누구인가?   → authentication.md
Authorization  : 당신은 무엇을 할 수 있는가? → 이 문서
```

밥심로그의 권한 판단은 **Account 소유(Resource Ownership)** 하나가 중심이다. 역할이 다른 User 종류(관리자, 설치자 등)가 없고(WA-06), 여러 조직(Tenant)을 나누어 쓰는 서비스가 아니다.

```mermaid
flowchart TB
    REQ["요청 (S1 App)"] --> AUTHN{"유효한 Login Session?<br/>SEC-AUTHN-001"}
    AUTHN -- "아니오" --> DENY1["거부 : 다시 로그인 필요"]
    AUTHN -- "예" --> STATE{"Account ACTIVE?<br/>SEC-AUTHZ-005"}
    STATE -- "아니오 (DELETING 등)" --> DENY1
    STATE -- "예" --> ALLOW{"허용 목록에 있는 Action?<br/>SEC-AUTHZ-001"}
    ALLOW -- "아니오" --> DENY2["거부 (Default Deny)"]
    ALLOW -- "예" --> OWN{"대상 Resource의 소유 Account<br/>= Login Session의 Account?<br/>SEC-AUTHZ-002"}
    OWN -- "아니오 / 없음" --> NF["'대상을 찾을 수 없음'<br/>(존재 비노출, SEC-AUTHZ-003)"]
    OWN -- "예" --> RULE{"업무 조건<br/>(Recognition Limit 등)"}
    RULE -- "위반" --> DENY3["업무 오류 코드"]
    RULE -- "만족" --> OK["처리"]
```

## 2. Authorization Model

| 모델 | 적용 | 근거 |
|---|---|---|
| RBAC | 최소 적용 — App 안 Role은 `User` 하나. Operator는 App Role이 아니라 Host 접근 권한 | WA-06, OUT-11 |
| Resource Ownership | **주 모델**. 모든 User 데이터는 한 Account에 속한다 | CR-02, A-04, NFR-SEC-002 |
| 상태 기반 (ABAC 일부) | Account 상태(`ACTIVE`만 허용), Recognition Limit·Daily AI Call Cap, Email Link 상태 | BR-AUTH-019, BR-MEAL-027, BR-MEAL-030 |
| Tenant Isolation | Not Applicable (3.3절) | - |
| Relationship-Based | Not Applicable — User 사이 공유·친구·Coach 기능 없음 | scope (S1) |

## 3. Roles

### 3.1 App Role
| Role | 설명 | 부여 방법 |
|---|---|---|
| `User` | 로그인한 `ACTIVE` Account. 자기 데이터만 다룬다. | 로그인 성공 (SEC-SESS-001) |
| (Anonymous) | Role 아님. 인증 전 허용 요청만 (SEC-AUTHN-001) | - |

- Administrator, Installer, Support 등 다른 App Role은 **없다**. 새 Role을 추가하려면 이 문서의 Permission Matrix와 Audit 대상을 먼저 갱신한다.

### 3.2 Operator (Privileged, App 밖)
- Host(OS)·Docker·Database·Backup 전체에 접근할 수 있는 **특권 주체**다 (SEC-AUTHZ-007).
- App API로 다른 User 데이터를 보는 기능은 없다.

### 3.3 Tenant Isolation — Not Applicable
- Reason : 밥심로그는 개인 User가 각자 쓰는 단일 서비스이며 조직·Tenant 개념이 없다. Tenant 경계 대신 **Account 경계(TB-09)** 를 Resource Ownership으로 강제한다.
- App Variant(S1, 이후 S2·S3)는 Tenant가 아니다. Server System을 함께 쓰게 되어도(WA-15) 데이터 범위는 Account이며, App Variant 값은 권한 판단 근거가 아니다 (Client가 보낸 값이므로).

## 4. Permissions (Action 단위)

| Resource | Action | 설명 |
|---|---|---|
| Account | Read Own Status | 로그인 상태·Account 정보 확인 |
| Account | Delete Own | Account Deletion (재인증 필요, SEC-AUTHN-014) |
| Login Session | Revoke Own (현재 기기) | Logout |
| Daily Calorie Goal | Read Own / Update Own / Reset Own | FR-USER-001, 002 |
| Meal Photo | Upload (Create Own TEMPORARY) / Read Own / Delete Own(기록 삭제·취소 시) | FR-MEAL-001 ~ 004, 016, 017, 019 |
| Food Recognition | Request (AI 호출) | Recognition Limit·Daily AI Call Cap 안에서만 |
| Manual Entry 추정 | Request (AI 호출) | 같은 한도 (WA-25) |
| Direct Entry | Create Own | 한도 도달·AI 장애 시 (WA-39, WA-50) |
| Meal Record | Create Own / Read Own / Update Own / Delete Own | FR-MEAL-015, 017 ~ 019 |
| Daily Intake / Monthly Eating Habit | Read Own (계산 결과) | FR-INTAKE-* |
| Recognition Usage | Read Own (남은 횟수) | FR-MEAL-012 |
| 운영 설정 (Recognition Limit, Daily AI Call Cap) | Change | Operator만 (Host 설정) |
| Release / Deployment | Build / Deploy / Rollback / Verify | Operator만 (Script) |

## 5. Permission Matrix (지침서 27절, 115절)

| Resource / Action | Anonymous | User | Operator (Host) | Server 내부 배경 처리 |
|---|---|---|---|---|
| Account 생성 (SNS·Email) | Yes (동의 필수, SEC-PRIV-003) | - | No (App 밖에서 생성하지 않음) | No |
| Account 조회 | No | Own | 장애 조사 시 Need-to-Know (SEC-AUTHZ-007) | Yes (정리 작업) |
| Account 삭제 | No | Own (재인증) | 법적 요청·장애 시 절차로만 (기록) | Yes (미인증 7일, 삭제 진행) |
| Login Session 무효화 | No | Own 현재 기기 | 긴급 무효화 (SEC-SESS-004 ⑤) | Yes (만료 정리) |
| Daily Calorie Goal 조회·변경 | No | Own | No (조사 시 조회만) | No |
| Meal Photo 업로드 | No | Own | No | No |
| Meal Photo 조회 | No | Own | 조사 시 Need-to-Know, 기록 | No |
| Meal Photo 삭제 | No | Own (기록 삭제 경유) | 정리 실패 처리 시 (기록) | Yes (임시·삭제 대기 정리) |
| Food Recognition·Manual Entry 요청 | No | Own, 한도 안 | No | No |
| Meal Record 생성·수정·삭제 | No | Own | No | Yes (Account Deletion 삭제만) |
| Meal Record 조회 | No | Own | 조사 시 Need-to-Know, 기록 | No |
| Daily Intake·Monthly Eating Habit 조회 | No | Own | No | No |
| Recognition Limit·AI Cap 설정 변경 | No | No | Yes (설정값, 기록) | No |
| Audit 기록 조회 | No | No | Yes (조사) | 기록 추가만 |
| Audit 기록 수정·삭제 | No | No | 보관 기간 만료 정리만 (SEC-AUDIT-004) | 보관 기간 만료 정리 |
| Backup 생성·복원 | No | No | Yes (복원은 기록, SEC-BACKUP-003) | Backup 생성 (예약 실행 시) |
| 배포·되돌리기·확인 | No | No | Yes (기록) | No |
| Email Link 처리 | Link 소지자 (Link 대상 Account에만) | Link 소지자 | No | No |
| Health Check | 공개 부분만 | 공개 부분만 | 상세 (Host 내부) | - |

- "Own" = 요청 대상의 소유 Account가 Login Session의 Account와 같은 경우만. 다른 Account 대상이면 "없음"과 같은 응답 (SEC-AUTHZ-003).
- Operator 칸의 "조사 시"는 App 기능이 아니라 Host·Database 직접 접근이다. 운영 절차와 기록은 SEC-AUTHZ-007.

## 6. Authorization 정책

### SEC-AUTHZ-001 Default Deny

| 항목 | 내용 |
|---|---|
| Purpose | 실수로 추가된 요청·경로가 인증·권한 확인 없이 열리는 것을 막는다. |
| Applies To | Server System 모든 요청 처리, Web 안내 페이지, Host 방화벽 (SEC-NET-009) |
| Policy | 명시적으로 허용한 Action만 처리한다 (Default = Deny, Explicit Permission = Allow). 인증 전 허용 요청은 SEC-AUTHN-001 목록으로 한정한다. 권한 확인이 실패하거나 오류가 나면 거부한다 (Fail Securely). |
| Denied | 목록에 없는 요청, 권한 확인 중 오류 |
| Threats | TH-09, TH-10 |
| Related | NFR-SEC-001, NFR-SEC-002 |
| Verification | TEST-SEC-001, TEST-SEC-024 (요청 목록과 허용 목록 대조 자동 검사) |
| Status | Draft |

### SEC-AUTHZ-002 Account 소유 기반 접근

| 항목 | 내용 |
|---|---|
| Purpose | User A가 User B의 식사 데이터를 보거나 바꾸지 못하게 한다 (IDOR 방지). |
| Applies To | Meal Record(Food Item 포함), Meal Photo, 식사 기록 진행(Draft), Daily Calorie Goal(이력 포함), Daily Intake·Monthly Eating Habit, Recognition Usage, Consent, Login Session |
| Policy | ① 모든 User 데이터 요청은 **Server에서** 대상의 소유 Account와 Login Session의 Account를 비교한다 ② 요청자의 Account 식별자는 **Login Session에서만** 얻는다. Request Body·Query·Header로 받은 Account 식별자는 쓰지 않는다 ③ 목록·집계 조회는 Login Session Account로 범위를 제한한 뒤 수행한다 (Query 조건 누락 금지) ④ 하위 Resource(Food Item, Meal Photo)는 상위(Meal Record)의 소유 확인을 거친다 ⑤ 식별자를 알거나 추측했다는 사실은 권한이 아니다 |
| Allowed | 소유 Account = Login Session Account |
| Denied | 다른 Account 소유, 소유자 없는 대상 |
| Threats | TH-09, TH-10 |
| Related | NFR-SEC-002, FR-AUTH-014, BR-AUTH-016, CR-02, SCN-ERR-AUTHZ-001 |
| Verification | TEST-SEC-025 (User A Session으로 User B의 Meal Record·Meal Photo 조회·수정·삭제 → 모두 거부, 식별자 직접 변경 포함) |
| Status | Draft |

### SEC-AUTHZ-003 다른 Account 데이터의 존재 비노출

| 항목 | 내용 |
|---|---|
| Purpose | 응답 차이로 다른 User 데이터의 존재를 알아내지 못하게 한다. |
| Policy | 다른 Account 대상 요청의 응답(상태·문구·응답 내용)은 존재하지 않는 대상과 같다 ("기록을 찾을 수 없음"). 거부 사실은 Audit에 남긴다 (AUDIT-AUTHZ-001). Resource 식별자는 순차 번호처럼 추측 가능한 값을 쓰지 않는 것을 권장한다 (Should, Database 설계). |
| Related | NFR-SEC-002, FR-AUTH-014 AC-2, SCN-ERR-AUTHZ-001, SCN-ERR-MEAL-008 |
| Verification | TEST-SEC-025 |
| Status | Draft |

### SEC-AUTHZ-004 Meal Photo 접근 통제

| 항목 | 내용 |
|---|---|
| Purpose | Meal Photo(얼굴·장소가 찍힐 수 있는 가장 민감한 User 데이터)가 주소만으로 공개되는 것을 막는다. |
| Policy | ① Meal Photo는 SEC-AUTHZ-002 소유 확인을 거쳐서만 받을 수 있다 (NFR-SEC-002 AC-2) ② 공개 URL·추측 가능한 경로·Directory Listing을 두지 않는다 ③ 성능을 위해 임시 접근 주소(서명된 URL 등)를 쓰려면 **Account에 묶이고 짧은 기한(분 단위)** 이어야 하며 Log에 주소를 남기지 않는다 (방식은 Architecture) ④ 저장 위치는 외부에서 직접 접근할 수 없다 (SEC-NET-003, SEC-FILE-003) ⑤ `DISCARD_PENDING`·삭제된 사진은 제공하지 않는다. |
| Threats | TH-09, TH-14 |
| Related | NFR-SEC-002 AC-2, FR-MEAL-017, WA-16 |
| Verification | TEST-SEC-026 |
| Status | Draft |

### SEC-AUTHZ-005 Account 상태 기반 접근

| 항목 | 내용 |
|---|---|
| Policy | `ACTIVE` Account만 User 기능을 쓸 수 있다. `PENDING_VERIFICATION` : Login Session 없음 (Email Link 처리·재발송만). `DELETING` : 모든 요청 거부, 다시 `ACTIVE`로 돌아가지 않는다 (BR-USER-007). 상태 확인은 요청마다 Server에서 한다 (Login Session이 유효해도 Account 상태가 바뀌면 거부). |
| Related | BR-AUTH-009, BR-AUTH-019, BR-USER-007, FR-AUTH-016, FR-USER-003 |
| Verification | TEST-SEC-022 |
| Status | Draft |

### SEC-AUTHZ-006 Server 측 판정과 Client 값 불신

| 항목 | 내용 |
|---|---|
| Purpose | 화면 숨김·App 검사만으로 권한·업무 규칙을 지키는 것을 금지한다. |
| Policy | 권한, Account 상태, Recognition Limit, Daily AI Call Cap, 입력 규칙은 모두 Server에서 판정한다. Client가 보낸 값 중 **Account 식별자, 사용 수, 한도, Value Source(AI 추정 여부), 합계 Calorie·Macro, 상태 값**은 신뢰하지 않고 Server가 결정·계산한다 (SEC-APP-005). |
| Threats | TH-10, TH-17 |
| Related | NFR-SEC-013, NFR-INTEG-004, BR-MEAL-027, BR-MEAL-030 |
| Verification | TEST-SEC-027 |
| Status | Draft |

### SEC-AUTHZ-007 Operator 특권 접근 (Privileged Role)

| 항목 | 내용 |
|---|---|
| Purpose | 전체 데이터에 접근할 수 있는 Operator 권한의 오용·실수를 줄이고 추적할 수 있게 한다. |
| Applies To | Host OS, Docker, Database 직접 접근, Meal Photo 저장소, Backup, env 파일 |
| Actors | SA-03 (현재 1인 개발자 겸임, BC-03) |
| Policy | ① **누가 Operator인가** : 사용자(프로젝트 소유자)가 지정한 사람만. 현재 1명. 추가·제거는 Host 접속 Credential 발급·회수로 한다 ② **Need-to-Know** : User 개인 데이터(Meal Photo, Meal Record, Email)는 장애 조사·User 요청 처리·법적 요구가 있을 때만 조회하고, 조회 목적·대상 Account·시각을 운영 기록에 남긴다 (AUDIT-OPS-006) ③ 운영 작업(배포, 되돌리기, 설정 변경, Backup 복원, 긴급 무효화)은 Script로 수행하고 기록한다 (NFR-OPER-001, SEC-AUDIT-007) ④ Database에서 User 데이터를 직접 수정·삭제하지 않는다 (예외 : 정리 실패 처리 절차, 법적 요청 — 기록 필수) ⑤ App 안에 Operator·관리자 기능을 만들지 않는다 (WA-06) ⑥ Operator가 2명 이상이 되면 개인별 Credential·권한 분리를 다시 설계한다. |
| Denied | 목적 없는 개인 데이터 열람, 기록 없는 직접 수정, 공용 Operator 계정 |
| Controls | 개인 Host Credential (SEC-AUTHN-017), 운영 기록 (SEC-AUDIT-007), Separation of Duties는 1인 운영이라 적용 불가 → 기록·사후 검토로 보완 |
| Threats | TH-29 |
| Related | NFR-OPER-001, NFR-OPER-005, NFR-AUDIT-001, WA-06 |
| Verification | 운영 절차 점검 (운영 설계 TASK), TEST-SEC-040 (운영 기록 존재 확인) |
| Status | Draft |

### SEC-AUTHZ-008 비용 기능 사용 한도

| 항목 | 내용 |
|---|---|
| Purpose | 외부 AI 호출 비용을 노린 남용(Denial of Wallet)을 권한 수준에서 막는다. |
| Policy | Food Recognition·Manual Entry 추정 요청은 ① `ACTIVE` Account만 ② User별 하루 Recognition Limit(기본 30회, WA-14) 안에서 ③ Daily AI Call Cap이 켜져 있으면 그 안에서만 허용한다 (WA-38). 판정과 사용 수 반영은 Server에서 원자적으로 한다 (OQ-DOMAIN-010, Architecture). Direct Entry는 AI를 호출하지 않으므로 비용 위험이 없고, 제공 조건(WA-50) Server 강제 여부는 보안 요구가 아니다 (OQ-DOMAIN-008은 사용자 결정 유지). |
| Threats | TH-17 |
| Related | FR-MEAL-012, BR-MEAL-027 ~ 030, WA-14, WA-25, WA-38, NFR-OPER-002, NFR-OPER-003 |
| Verification | TEST-SEC-028 (한도 도달 후 추가 요청 거부, 동시 요청 시 한도 초과 0건) |
| Status | Draft |

## 7. Device / Service Permissions

| 주체 | 권한 |
|---|---|
| Device (관리 기기) | Not Applicable — 없음 |
| S1 App | User 대신 요청을 보내는 Client일 뿐 자체 권한이 없다. App에 포함된 값(Client 식별자 등)은 권한이 아니다. |
| Server 내부 배경 처리 (SA-06) | 정리 작업(Cleanup Task), 미인증 Account 삭제, 만료 Login Session·Email Link 정리, Backup 생성. User 요청 처리 권한과 같은 Database 계정을 쓸 수 있으나 User 데이터 조회 결과를 외부로 보내지 않는다. |
| 외부 시스템 | 밥심로그 데이터에 접근하는 권한 없음 (밥심로그가 호출하는 방향만). Webhook 수신 없음. |

## 8. Authorization Tests

TEST-SEC-001, 022, 024 ~ 028, 040 — 상세 [security-traceability.md](security-traceability.md) 4절. 필수 Negative Test : 인증 없이 호출, 다른 User의 Meal Record·Meal Photo 식별자 사용, 만료·변조 Credential, `DELETING` Account Credential, 한도 초과 AI 요청.

## 9. Open Questions

- 없음 (이 문서 범위의 결정은 모두 요구사항·WA로 판단 가능). Operator 수 증가 시 재검토 — RISK-SEC-008.
