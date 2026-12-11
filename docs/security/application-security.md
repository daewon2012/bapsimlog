# 밥심로그 Application Security 정책 (File / Content 포함)

- 작성 : TASK-00000006 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/security.md` 44 ~ 53절, 90절
- 상위 문서 : [security-policy.md](security-policy.md). API 고유 정책은 [api-security.md](api-security.md)
- 입력 범위 값은 기존 결정·가정(WA-31, WA-36, WA-48 등)을 그대로 쓰고 새 값을 만들지 않는다. Framework·ORM·Library는 Architecture에서 정한다.
- Related Features : TBD (TASK-00000008). 모든 정책 Status `Draft`.

---

## 1. 외부 입력 목록

| 입력 | 출처 | 신뢰 수준 | 검증 정책 |
|---|---|---|---|
| API 요청 (Body, Query, Header) | S1 App (변조 가능) | 불신 | SEC-APP-001, SEC-APP-005 |
| Web 안내 페이지 Form (새 비밀번호) | Browser | 불신 | SEC-APP-001, 003, 004 |
| Email Link 값 | Browser·App | 불신 | SEC-AUTHN-010 |
| Meal Photo 파일 | S1 App | 불신 | SEC-FILE-001 ~ 003 |
| Manual Entry 텍스트 (최대 200자) | S1 App | 불신 | SEC-APP-001, SEC-APP-008 |
| SNS 인증 결과 | S1 App 경유 | 불신 → Server 검증 | SEC-AUTHN-003 |
| AI Food Recognition Service 응답 | 외부 | 불신 | SEC-APP-008 |
| SNS Identity Provider·Email 시스템 응답 | 외부 | 불신 (형식 검증) | SEC-APP-008 |
| env 설정값 (Recognition Limit 등) | Operator | 반신뢰 — 기동 시 범위 검증 | SEC-OPS-001 |
| Backup 복원 데이터 | Operator | 반신뢰 — 복원 후 삭제 기록 재적용 | SEC-BACKUP-004 |

## 2. Application Security 정책

### SEC-APP-001 Server 측 입력 검증

| 항목 | 내용 |
|---|---|
| Purpose | App을 거치지 않은 직접 요청으로 규칙을 어긴 값이 저장되는 것을 막는다. |
| Applies To | 1절의 모든 외부 입력 |
| Policy | Server System은 App의 검사와 관계없이 모든 입력을 **최종 검증**한다. 검증 항목 : Type, Length, Range, Format, Allowed Value(코드 값), Required, 관계(소유·상태), Business Rule. 허용 목록(Allow-list) 방식으로 검증하고, 알 수 없는 Field는 거부하거나 무시한다 (SEC-APP-005). 주요 범위 : Email(SEC-AUTHN-005), 비밀번호(SEC-AUTHN-006), Daily Calorie Goal 정수 1,000 ~ 5,000 (WA-31), Food Item 양 0 초과 5,000g 이하 (WA-36), Manual Entry 텍스트 최대 200자 (WA-36), Direct Entry Calorie 0 ~ 5,000 kcal·Macro 0 ~ 1,000g·음식 이름 1 ~ 50자 (WA-48), 식사 일시(미래 허용 여부는 OQ-DOMAIN-011 결정 대기 — 결정 전에는 Server 시각 기준 허용 오차를 둔 미래 거부를 권장), User 시간대는 IANA 시간대 목록 값만. 문자열은 제어 문자를 거부하고 Unicode 정규화를 한 뒤 길이를 센다. |
| Denied | 범위·형식·코드 위반, 필수 누락, 크기 초과 |
| Threats | TH-11, TH-10 |
| Related | NFR-SEC-013, FR-MEAL-014, FR-USER-001, BR-USER-001, BR-MEAL-010, BR-MEAL-011, SCN-ERR-USER-001, SCN-ERR-MEAL-004 |
| Verification | TEST-SEC-042 (App 우회 직접 요청으로 경계값·위반 값 전송 → 저장 0건) |
| Status | Draft |

### SEC-APP-002 Injection 방지

| 항목 | 내용 |
|---|---|
| Policy | ① 사용자 입력을 문자열 결합으로 SQL에 넣지 않는다 — Parameter Binding 또는 안전한 Data Access 방식만 쓴다 ② 사용자 입력으로 OS Command·Shell을 실행하지 않는다 (이미지 처리도 Library 호출로) ③ 정렬·Filter 같은 동적 조건은 허용 목록 값만 쓴다 ④ Log에 입력을 남길 때 줄바꿈·제어 문자를 무력화한다 (Log Injection). 운영 Script도 인자를 Shell 문자열로 결합하지 않는다. |
| Threats | TH-11 |
| Related | 지침서 46절 |
| Verification | TEST-SEC-043 (SQL Injection Payload를 텍스트 Field에 전송 → 정상 거부·저장된 값 그대로) |
| Status | Draft |

### SEC-APP-003 출력 Encoding (XSS)

| 항목 | 내용 |
|---|---|
| Applies To | Web 안내 페이지 (Server가 HTML 제공), 메일 본문(HTML 메일인 경우), S1 App 화면 |
| Policy | ① Web 안내 페이지·HTML 메일에 넣는 값은 문맥에 맞게 Encoding한다 (Template 자동 Escape 사용) ② Web 안내 페이지는 User가 입력한 음식 이름 등 User 데이터를 표시하지 않는다 (Email Mask 값만) ③ S1 App은 User 입력·AI 응답을 HTML·Markdown으로 해석하지 않고 일반 Text로 표시한다 ④ Content-Security-Policy로 Script 출처를 자기 Domain으로 제한하고 Inline Script를 쓰지 않는다 (SEC-APP-010). |
| Threats | TH-12 |
| Related | FR-AUTH-012, WA-26 |
| Verification | TEST-SEC-044 (XSS Payload를 음식 이름·Manual Entry에 넣어 App·페이지 표시 확인) |
| Status | Draft |

### SEC-APP-004 CSRF

| 항목 | 내용 |
|---|---|
| Policy | ① S1 App용 API는 Cookie를 쓰지 않고 요청 Header로 Login Session을 보낸다 (SEC-SESS-008) — Browser가 자동으로 Credential을 붙이지 않으므로 **CSRF Protection : Not Required (API)**. Cookie 인증을 도입하면 이 판단을 다시 한다 ② Web 안내 페이지의 새 비밀번호 Form은 **CSRF 보호 필요** : Form 제출에 Email Link 값과 함께 Form 전용 1회용 값(또는 동등한 방식)을 요구하고, 다른 Origin에서 온 제출을 거부한다. Cookie를 쓰면 SameSite=Strict, Secure, HttpOnly ③ 상태를 바꾸는 요청은 GET으로 처리하지 않는다 (Email 인증 Link 예외 : Link 열기(GET)로 인증 완료 — 메일 보안 검사기의 자동 열기로 인증될 수 있으나 소유 확인 목적상 수용, 위험 RISK-SEC-011). |
| Threats | TH-12 |
| Related | FR-AUTH-006, FR-AUTH-012, 지침서 48절 |
| Verification | TEST-SEC-045 |
| Status | Draft |

### SEC-APP-005 Mass Assignment·Server 계산 값

| 항목 | 내용 |
|---|---|
| Purpose | Client가 보내면 안 되는 값을 끼워 넣어 권한·데이터를 조작하는 것을 막는다. |
| Policy | 요청 Field는 Action별 허용 목록으로만 받아들인다. 다음 값은 요청으로 받지 않거나 받아도 무시하고 Server가 정한다 : Account 식별자, Account 상태, Login Method, Consent 시각, Meal Record `version` 증가, 합계 Calorie·Macro(Food Item에서 Server 계산, NFR-INTEG-004), **Value Source**(`AI_ESTIMATED`는 Server가 보관한 Recognition Result에서 온 값에만 부여, Client 수정 값은 `USER_ENTERED` 또는 Server 재계산), Entry Method 전환 조건, Recognition Usage, 생성·수정 시각, Meal Photo 상태·저장 경로. |
| Threats | TH-10 |
| Related | NFR-INTEG-004, FR-MEAL-006, FR-MEAL-020, BR-MEAL-006, CR-04 |
| Verification | TEST-SEC-027 |
| Status | Draft |

### SEC-APP-006 Rate Limiting

| 항목 | 내용 |
|---|---|
| Purpose | 자동화된 남용(Brute Force, 메일 폭탄, AI 비용 남용, 요청 폭주)을 줄인다. |
| Policy | 다음 요청에 제한을 둔다. 수치가 정해진 것은 그 값을, 정해지지 않은 것은 보안 Architecture에서 기본값을 정하고 설정값으로 둔다 (코드 변경 없이 조정, NFR-MAIN-003). |
| 대상 | 아래 Rate Limit 표 |
| Controls | 진입점(SEC-NET-008)과 Application 양쪽, 제한 초과 응답은 일반 "잠시 후 다시 시도", 제한 초과는 보안 이벤트 (AUDIT-SEC-002) |
| Threats | TH-02, TH-08, TH-17, TH-25 |
| Related | NFR-SEC-006, NFR-SEC-007, FR-MEAL-012, WA-14, WA-38 |
| Verification | TEST-SEC-009, 012, 028, 046 |
| Status | Draft (TBD 값은 보안 Architecture) |

| 대상 요청 | 기준 | 값 |
|---|---|---|
| Email Login | Email별 연속 실패 / 출처별 | 5회 → 15분 대기 (SEC-AUTHN-009) / TBD |
| 메일 발송 (인증·재발송·재설정·이미 가입 안내) | Email별·용도별 / 출처별 | 60초 간격, 5회/시간, 10회/일 (SEC-AUTHN-012) / TBD |
| SNS Login, Email Sign Up | 출처별 | TBD |
| Account Deletion 재인증 | Account별 | SEC-AUTHN-009와 같은 기준 |
| Food Recognition, Manual Entry 추정 | Account별 하루 / 전체 하루 / 짧은 시간 연속 | 30회 (WA-14) / Daily AI Call Cap (WA-38, 기본 비활성) / TBD |
| Meal Photo 업로드 | Account별 | TBD (진행 중 임시 사진 수 상한 권장) |
| Login Session 갱신 | Login Session별 | TBD |
| 그 밖의 인증된 요청 | Account별·출처별 | TBD |
| Web 안내 페이지 | 출처별 | TBD |

### SEC-APP-007 오류 처리와 내부 정보 비노출

| 항목 | 내용 |
|---|---|
| Policy | User에게 보내는 오류 응답·Web 안내 페이지·App 화면에는 Stack Trace, SQL·Query, Database·Table 이름, 내부 경로, 내부 Host 이름·주소, Secret·Token, 외부 서비스 오류 원문, Library·Server 버전을 넣지 않는다. 오류 응답에는 업무 오류 코드와 **오류 식별자**만 주고, 상세는 Log에 남겨 식별자로 연결한다 (NFR-OBS-002). 예외 발생 시 거부 쪽으로 끝낸다 (Fail Securely) — 권한 확인 실패·Database 오류 시 데이터를 반환하지 않는다. 운영 Pub 환경에서는 Debug 응답 모드를 끈다 (SEC-OPS-001). |
| Threats | TH-24, TH-11 |
| Related | NFR-SEC-014, NFR-OBS-002, FR-COM-002, SCN-ERR-SYSTEM-001 |
| Verification | TEST-SEC-047 (강제 내부 오류 응답 검사) |
| Status | Draft |

### SEC-APP-008 외부·AI 응답 불신 (Prompt Injection 대응)

| 항목 | 내용 |
|---|---|
| Purpose | Vision LLM 기반 AI Food Recognition Service(WA-09)는 사진·텍스트 안의 지시문에 영향을 받을 수 있다. AI 응답을 그대로 믿어 잘못된 값 저장·다른 처리 실행이 일어나지 않게 한다. |
| Policy | ① AI 요청에는 정해진 지시(System 지시)와 User 데이터(사진, Manual Entry 텍스트)를 분리해 보내고, User 텍스트는 "데이터"로만 다룬다 ② AI 응답은 **정해진 구조(Schema)** 로만 받아들이고 구조 밖 내용은 버린다 ③ 값 범위 검증 : Food Item 이름 길이, 양(0 초과 5,000g 이하), Calorie·Macro(0 이상, Direct Entry 상한 WA-48과 같은 상한 적용 권장), Food Item 수 상한(Architecture) — 위반 시 인식 실패로 처리 ④ AI 응답으로 Server 기능 호출·URL 접근·명령 실행을 하지 않는다 ⑤ AI 응답 텍스트는 App에서 Text로만 표시한다 (SEC-APP-003) ⑥ SNS·Email 시스템 응답도 형식 검증 후 사용한다. |
| Threats | TH-15 |
| Related | FR-MEAL-005, FR-MEAL-007, FR-MEAL-011, NFR-MAIN-001, SCN-BACKEND-MEAL-001, WA-08, WA-09 |
| Verification | TEST-SEC-048 (지시문이 적힌 사진·Manual Entry 텍스트, 범위 밖 Mock 응답 → 저장 안 함) |
| Status | Draft |

### SEC-APP-009 SSRF·Path Traversal

| 항목 | 내용 |
|---|---|
| Policy | ① Server System은 User가 준 URL을 가져오지 않는다 (사진은 파일로만 받음) — SSRF 공격면 없음. 외부 호출 대상 주소는 설정값으로만 정한다 ② 파일 경로·이름은 Server가 만든 식별자로 정하고 User 입력(파일 이름 등)을 경로에 쓰지 않는다 ③ Meal Photo 제공 시 요청 값으로 저장 경로를 만들지 않는다 (식별자 → 소유 확인 → 저장 위치 조회). |
| Threats | TH-28 |
| Related | 지침서 44절 |
| Verification | TEST-SEC-049 (`../` 등 경로 문자 포함 요청 거부) |
| Status | Draft |

### SEC-APP-010 보안 Header

| 항목 | 내용 |
|---|---|
| Applies To | Web 안내 페이지, 공개 문서, API 응답 |
| Policy | Web 안내 페이지 : Content-Security-Policy(자기 Domain만, Inline Script 금지, Frame 금지), Strict-Transport-Security(Pub), X-Content-Type-Options: nosniff, Frame 차단(frame-ancestors 'none'), Referrer-Policy: no-referrer(Link 값 유출 방지), 캐시 금지(Link 처리 페이지). API 응답 : nosniff, 개인 데이터 응답 캐시 금지, 정확한 Content-Type. 구체 값은 Architecture에서 확정한다. |
| Threats | TH-12, TH-07 |
| Related | 지침서 90절 |
| Verification | TEST-SEC-037 |
| Status | Draft |

## 3. File / Content Security (Meal Photo)

```mermaid
flowchart TB
    A["S1 App : 촬영·앨범 선택"] --> B["App : 긴 변 1,600px JPEG 변환<br/>위치 등 메타데이터 제거<br/>(촬영 일시만 별도 값으로 전달)"]
    B --> C["업로드 (HTTPS, 5MB 상한)"]
    C --> D{"Server 검증<br/>크기·형식 서명·Decode·픽셀 상한"}
    D -- "실패" --> R["거부 (MEAL Photo 형식·크기 오류)"]
    D -- "통과" --> E["Server : 다시 Encoding<br/>메타데이터 전부 제거"]
    E --> F["Server가 만든 이름으로<br/>비공개 저장소에 TEMPORARY 저장"]
    F --> G["AI 전송 (식별 정보 없음)"]
    F --> H["Meal Record 저장 시 ATTACHED"]
    F --> I["미저장·취소 → 정리 (24시간 상한)"]
```

### SEC-FILE-001 Meal Photo 업로드 검증

| 항목 | 내용 |
|---|---|
| Purpose | 악성 파일, 압축 폭탄(작은 파일·큰 픽셀), 다른 형식으로 위장한 파일이 저장·처리되는 것을 막는다. |
| Policy | ① 허용 형식 : **JPEG만** (App이 JPEG·PNG·HEIC를 JPEG로 변환해 업로드, WA-36, BR-MEAL-001) ② 최대 크기 **5MB** (WA-36, BR-MEAL-002) — 진입점과 Application 모두 검사 ③ 확장자·Content-Type이 아니라 **파일 서명(Magic Number)과 실제 Decode 성공**으로 판정 (손상 파일 거부, BR-MEAL-003) ④ Decode 전에 픽셀 크기를 확인해 상한(App 변환 기준 긴 변 1,600px에 여유를 둔 값, Architecture)을 넘으면 거부 ⑤ User가 보낸 파일 이름은 쓰지 않는다 ⑥ 업로드가 끝나지 않은 파일은 남기지 않는다 (NFR-REL-007). |
| Denied | JPEG 외 형식, 5MB 초과, 서명 불일치, Decode 실패, 픽셀 상한 초과 |
| Threats | TH-13 |
| Related | FR-MEAL-004, NFR-PERF-003, NFR-REL-007, BR-MEAL-001 ~ 003, SCN-ERR-MEAL-005, SCN-ERR-NETWORK-003 |
| Verification | TEST-SEC-050 (형식 위장 파일, 손상 파일, 큰 픽셀 파일, 5MB 초과 → 거부) |
| Status | Draft |

### SEC-FILE-002 Meal Photo 메타데이터 제거

| 항목 | 내용 |
|---|---|
| Purpose | 사진에 들어 있는 촬영 위치(GPS)·기기 정보가 저장·외부 AI 전송으로 새는 것을 막는다. |
| Policy | **위치 정보를 포함한 메타데이터를 제거한다** (NFR-PRIV-004 TBD 결정 : "제거"). ① S1 App은 업로드 전에 위치·기기 등 메타데이터를 제거한다. 식사 일시 기본값에 쓰는 촬영 일시(WA-29, FR-MEAL-013)는 App이 읽어 **별도 입력 값**으로 보낸다 ② Server는 App 처리와 관계없이 저장·AI 전송 전에 다시 Encoding하여 메타데이터를 모두 제거한다 (Defense in Depth) ③ 밥심로그는 위치 정보를 수집·저장하지 않는다 (SEC-PRIV-010). |
| Threats | TH-14, TH-16 |
| Related | NFR-PRIV-004, NFR-PRIV-003, FR-MEAL-013, WA-29, SCN-MOBILE-MEAL-001, SCN-MOBILE-MEAL-002 |
| Verification | TEST-SEC-051 (GPS 메타데이터가 있는 사진 기록 → 저장본·AI 전송본에 위치 정보 없음, NFR-PRIV-004 AC-1) |
| Status | Draft |

### SEC-FILE-003 Meal Photo 저장과 제공

| 항목 | 내용 |
|---|---|
| Policy | ① 저장 이름·경로는 Server가 만든 추측할 수 없는 식별자로 정한다 ② 저장 위치는 Web 공개 경로 밖이며 직접 접근할 수 없다 (SEC-NET-003) ③ 저장 파일에 실행 권한을 주지 않고, 업로드 파일을 Server에서 Code로 실행·해석하지 않는다 (지침서 52절) ④ 제공 시 Content-Type을 `image/jpeg`로 고정하고 nosniff를 붙이며, 소유 확인(SEC-AUTHZ-004)을 거친다 ⑤ 저장 위치(파일 Volume / Object Storage)는 Architecture에서 정한다 (WA-16) ⑥ 원본 보관 기간은 Meal Record 삭제 또는 Account Deletion까지 (WA-16, SEC-DATA-006). |
| Threats | TH-13, TH-28, TH-09 |
| Related | WA-16, FR-MEAL-017, NFR-SEC-002 AC-2 |
| Verification | TEST-SEC-026, TEST-SEC-049 |
| Status | Draft |

### SEC-FILE-004 임시 Meal Photo 정리

| 항목 | 내용 |
|---|---|
| Policy | Meal Record에 연결되지 않은 `TEMPORARY` Meal Photo는 식사 기록 진행이 끝나지 않으면 정리한다. 보관 상한은 **업로드 후 24시간**이며 (ASSUMPTION-SEC-012) 실제 정리 기준 시간은 Architecture에서 이 상한 안에서 정한다 (FR-MEAL-016 TBD는 Architecture). 정리 실패는 Cleanup Task로 재시도한다. |
| Threats | TH-21 |
| Related | FR-MEAL-016, NFR-PRIV-005, WA-24, BR-MEAL-019 |
| Verification | TEST-SEC-052 |
| Status | Draft |

### SEC-FILE-005 Malware 검사

| 항목 | 내용 |
|---|---|
| Policy | Malware 검사는 **필수로 하지 않는다**. Reason : 허용 형식이 JPEG 하나이며 Server가 Decode 후 다시 Encoding하여 원본 Byte를 저장·전달하지 않고(SEC-FILE-002 ②), 사진은 업로드한 User 본인에게만 제공되어 다른 User에게 퍼지지 않는다. 공유 기능·다른 형식 허용이 생기면 다시 검토한다. |
| Status | Draft (Not Required) |

## 4. Security Header

SEC-APP-010.

## 5. Open Questions

- OQ-DOMAIN-011 (미래 식사 일시 허용) 결정 대기 — SEC-APP-001 식사 일시 검증에 영향. 보안 정책은 결정 전 권장 기준만 둔다.
