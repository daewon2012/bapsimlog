# 1단계 : 데이터 흐름 (Data Flow)

- 작성 : TASK-00000009 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/architecture-security.md` 6절
- 참조 (재정의하지 않음) : 보호 자산 ASSET-01 ~ 22·Actor SA-01 ~ 11·Trust Boundary TB-01 ~ 10은 [security-policy.md](../../security/security-policy.md), 데이터 등급(R / C / I / P)과 개인 데이터 목록은 [data-security.md](../../security/data-security.md) SEC-DATA-001·2절
- 구성 요소 이름은 [docs/architecture/diagrams/02-containers.mmd](../diagrams/02-containers.mmd), Zone 이름은 [07-security-boundary.mmd](../diagrams/07-security-boundary.mmd)와 같다.
- 다이어그램 : [diagrams/03-data-flow.mmd](diagrams/03-data-flow.mmd)

## 1. 자산의 실제 저장 위치

| 자산 (ASSET) | 등급 | 저장 구성 요소 | Zone | 저장 형태 | 관련 통제 |
|---|---|---|---|---|---|
| ASSET-01 Account (상태, Login Method, SNS 식별자) | C | `db` Schema `identity` | Z-DATA | 행. SNS는 (provider, subject)만 | CTRL-AUTH-008, CTRL-DATA-011 |
| ASSET-02 Email·비밀번호 Hash | C / R | `db` Schema `identity` | Z-DATA | 정규화 Email + Argon2id Hash 문자열 | CTRL-AUTH-010, 012 |
| ASSET-03 Login Session Credential | R | `db` `identity` (HMAC-SHA256 값만), `mobile` OS 보안 저장소 (원문) | Z-DATA / Z-PUB | Server는 원문 없음 | CTRL-AUTH-002, CTRL-CLIENT-001 |
| ASSET-04 Email Link 값 | R | `db` `identity` (HMAC 값), 메일 본문(User Mailbox) | Z-DATA / 외부 | Server는 원문 없음 | CTRL-AUTH-015 |
| 재인증 결과 · SNS 가입 Ticket · Web Form Token | R | `db` `identity` (Hash 값) | Z-DATA | 1회용, 분 단위 기한 | CTRL-AUTH-009, 019, CTRL-APP-006 |
| ASSET-05 Consent | C | `db` `identity` | Z-DATA | 문서 종류·버전·시각 | CTRL-DATA-011 |
| ASSET-06 Meal Photo | R | `meal-photos` Volume (메타데이터 제거 JPEG), 촬영 직후 `mobile` App 임시 영역 | Z-DATA / Z-PUB | 추측 불가 UUIDv4 파일 이름 | CTRL-APP-011 ~ 015, CTRL-AUTHZ-005, CTRL-CLIENT-002 |
| ASSET-07 Meal Record·Food Item·식사 일시 | C | `db` Schema `meal` | Z-DATA | 행 (account_id 소유 Column) | CTRL-AUTHZ-002 |
| ASSET-08 Daily Calorie Goal·Goal Change | C | `db` Schema `profile` | Z-DATA | 행 | CTRL-AUTHZ-002 |
| ASSET-09 Daily Intake·Monthly Eating Habit | C | 저장 안 함 (조회 시 계산, NFR-INTEG-001) | Z-APP (메모리) | - | CTRL-AUTHZ-002 |
| ASSET-10 Recognition Usage·AI 한도 설정 | C / I | `db` Schema `quota` / env 설정값 | Z-DATA / Host | 행 / `.env` | CTRL-AUTHZ-006, CTRL-SUPPLY-008 |
| ASSET-11 Account Deletion Record·Cleanup Task | C / I | `db` `identity`, `meal` | Z-DATA | Account ID·삭제 일시만 | CTRL-DATA-005 |
| ASSET-12 Audit 기록 | C | `db` Schema `platform` Table `audit` | Z-DATA | 추가 전용 | CTRL-LOG-001 ~ 003 |
| ASSET-13 Application Log | I | Host Docker `json-file` (서비스별 회전) | Host | JSON 한 줄 | CTRL-LOG-004 |
| ASSET-14 Database·Meal Photo 저장소 | R | Host 디렉터리 Bind Mount (`pgdata`, `meal-photos`) | Host Disk | Disk 암호화는 Pub 환경 확인 후 (CTRL-DATA-002) | CTRL-NET-001, 002 |
| ASSET-15 Backup | R | Z-BACKUP (Host 밖, 위치 TBD — OQ-SEC-006) | Z-BACKUP | 생성 시 공개 Key 암호화 | CTRL-DATA-007 ~ 009 |
| ASSET-16 Secret (SI-01 ~ 16) | R | 개발 PC `src/env.<환경>.local`, Host `{DEPLOY_DIR}` 서비스별 Secret 파일(600), Container 환경 변수 | Z-MGMT / Host | 값은 문서에 없음 | CTRL-SECRET-001 ~ 011 |
| ASSET-17 TLS 인증서·Private Key | R | `edge-data` Volume | Host | Caddy 관리 | CTRL-SECRET-008 |
| ASSET-18 Release Package·Image | I | 개발 PC → Host `{DEPLOY_DIR}/releases/` | Z-MGMT / Host | `tar.gz` + `sha256sums.txt` | CTRL-SUPPLY-003 |
| ASSET-19 App 서명 Key·Store 계정 | R | 개발 PC 저장소 밖 + Offline Backup, macOS Keychain(iOS) | Z-MGMT | - | CTRL-SECRET-009 |
| ASSET-20 Host 관리 접근 | R | Host SSH | Z-MGMT → Host | 개인 Credential | CTRL-NET-004, CTRL-AUTH-025 |
| ASSET-21 Web 안내 페이지 | P / R | `api` (Jinja2 Server 렌더링) | Z-APP | - | CTRL-APP-005, 006, 019 |
| ASSET-22 운영 Script·env 파일 | I / R | 개발 PC `src/deploy`, `src/script/operation`, Host 배포 디렉터리 | Z-MGMT / Host | - | CTRL-SUPPLY-005 |

- `mobile`에는 Login Session Credential만 영속 저장한다. 식사 데이터·Recognition Result는 메모리에만 둔다 (WA-05, WA-24, SEC-DEVICE-002).
- 외부 시스템이 보관하는 데이터 : AI Food Recognition Service(요청 처리 중 사진·텍스트, 제공자 정책 — WA-54), SNS Identity Provider(밥심로그와 연결 정보), Email 시스템(발송 메일 사본, 제공자 정책).

## 2. 데이터 흐름 목록

TB 열은 [security-policy.md](../../security/security-policy.md) 6절 경계 ID다. "등급"은 흐름이 운반하는 가장 높은 등급이다.

| DF | From → To | 운반 데이터 | 등급 | 통과 TB | 전송 보호 | 대표 진입점 / Feature | 주요 통제 |
|---|---|---|---|---|---|---|---|
| DF-01 | `mobile` → SNS Identity Provider → `mobile` | SNS 로그인, ID Token(nonce 포함), Apple authorization code | R | (User 기기 ↔ 외부, 밥심로그 경계 밖) | Provider SDK TLS | FD-IDENTITY-102 | CTRL-DATA-011 (최소 Scope) |
| DF-02 | `mobile` → `edge` → `api` | 로그인 요청 : ID Token + nonce / Email + 비밀번호 | R | TB-01, TB-02 | TLS (Pub), Host 내부 HTTP | IA-IDENTITY-001, 002 | CTRL-NET-005, CTRL-AUTH-008, 012 ~ 014 |
| DF-03 | `api` → `edge` → `mobile` | Login Session Credential (사용·갱신) | R | TB-02, TB-01 | TLS, `no-store` | IA-IDENTITY-001 ~ 003 | CTRL-AUTH-002, 007 |
| DF-04 | `mobile` → `edge` → `api` | Bearer + 식사·목표·현황 JSON | C | TB-01, TB-02 | TLS | IA-MEAL-001, 002, IA-PROFILE-001, IA-INTAKE-001, 002, IA-QUOTA-002 | CTRL-AUTH-003, CTRL-AUTHZ-001 ~ 003 |
| DF-05 | `mobile` → `edge` → `api` → `meal-photos` | Meal Photo (App에서 메타데이터 제거·JPEG 변환) → Server 재인코딩본 저장 | R | TB-01, TB-02, TB-03 | TLS / Volume | IA-MEAL-001, 008, 009 | CTRL-CLIENT-007, CTRL-NET-008, CTRL-APP-012 ~ 014 |
| DF-06 | `meal-photos` → `api` → `edge` → `mobile` | Meal Photo 제공 (소유 확인 후 Stream) | R | TB-03, TB-02, TB-01 | TLS, `no-store` | IA-MEAL-003 | CTRL-AUTHZ-005 |
| DF-07 | `api` → AI Food Recognition Service | 재인코딩 사진(base64) 또는 음식 이름·양 텍스트 + 고정 지시 | R | TB-04 | TLS + 인증서 검증 | IA-MEAL-010 | CTRL-DATA-003, CTRL-AUTH-023 |
| DF-08 | AI Food Recognition Service → `api` | 구조화 인식 결과 (신뢰하지 않는 입력) | C | TB-04 | TLS | IA-MEAL-010 | CTRL-APP-010 |
| DF-09 | `api` → SNS Identity Provider | JWKS 조회 (공개 Key) | P | TB-04 | TLS | IA-IDENTITY-016 | CTRL-AUTH-023 |
| DF-10 | `api`, `worker` → SNS Identity Provider | 연결 해제 요청 (subject, Apple authorization code, Server Credential SI-05 ~ 07) | R | TB-04 | TLS | IA-IDENTITY-014 | CTRL-AUTHZ-008, CTRL-DATA-005 |
| DF-11 | `api` → Email 시스템 → User Mailbox | 인증·재설정·이미 가입·비밀번호 변경 알림 메일 (Email Link 값 포함) | R | TB-04 | SMTP STARTTLS / TLS | IA-IDENTITY-019 | CTRL-AUTH-015, 017, 024 |
| DF-12 | Browser → `edge` → `api` | Web 안내 페이지 : Link 값(Query), 새 비밀번호, Form Token, Web 삭제 요청 Email·비밀번호 | R | TB-05, TB-02 | TLS (Pub) | IA-IDENTITY-006 | CTRL-APP-005, 006, 019, CTRL-AUTH-015 |
| DF-13 | `mobile` / OS → `edge` | App Links·Universal Links 연결 파일 확인 | P | TB-01 | TLS | FD-IDENTITY-003 | CTRL-NET-013, CTRL-CLIENT-006 |
| DF-14 | `api`, `worker` ↔ `db` | SQL (모든 Context 데이터, Audit) | R | TB-03 | Host 내부 `back` Network (internal) | IA-*-Gateway | CTRL-NET-002, CTRL-AUTH-022, CTRL-AUTHZ-002 |
| DF-15 | `worker` → `meal-photos` | 임시·삭제 대상 사진 정리 | R | TB-03 | Volume | IA-MEAL-004, 008 | CTRL-APP-015, CTRL-DATA-004 |
| DF-16 | `db` → Backup | 암호화 Database Dump (+ Meal Photo 포함 여부 SEC-BACKUP-006) | R | TB-07 | 생성 시 암호화 + 전송 암호화 | 운영 Script (81) | CTRL-DATA-007, 008 |
| DF-17 | 개발 PC (Operator) → Host | SSH 명령, Release Package(scp), Secret 파일 배치 | R | TB-06 | SSH | IA-OPS-001, 002 | CTRL-NET-004, CTRL-SECRET-002, CTRL-SUPPLY-003, 005 |
| DF-18 | Dependency 출처 → 개발 PC → App Distribution Platform | Package 내려받기, AAB·IPA 업로드 | I | TB-08 | TLS | FD-OPS-001, 003 | CTRL-SUPPLY-001, 002, CTRL-SECRET-009 |
| DF-19 | `edge`, `api`, `worker` → Host Log | Access Log, Application Log (개인 데이터·Secret 없음) | I | (Host 내부) | - | CF-02 | CTRL-LOG-004 |
| DF-20 | `api`, `worker` → `db` `platform.audit` | Audit 기록 | C | TB-03 | 내부 | CF-09 | CTRL-LOG-001 ~ 003 |
| DF-21 | `edge` ↔ 공인 인증 기관(ACME) | 인증서 발급·갱신 (Pub) | P | TB-04 | TLS | ADR-011 | CTRL-SECRET-008 |
| DF-22 | OS 카메라·사진 선택기 → `mobile` | 원본 사진 (위치 등 메타데이터 포함 가능) | R | User 기기 내부 | - | FD-MEAL-101, 102 | CTRL-CLIENT-005, 007 |

## 3. 흐름도

```mermaid
%% 03 Data Flow - data-flow.md
flowchart TB
    subgraph ZPUB[Z-PUB Public]
        mobile[mobile]
        browser([Browser])
    end
    subgraph HOST[Host - Docker Compose 1대]
        subgraph ZEDGE[Z-EDGE Public Entry Point]
            edge[edge]
        end
        subgraph ZAPP[Z-APP Application Zone]
            api[api]
            worker[worker]
        end
        subgraph ZDATA[Z-DATA Data Zone]
            db[(db)]
            photos[(meal-photos)]
        end
    end
    subgraph ZEXT[Z-EXT External Integration]
        ai[[AI Food Recognition Service]]
        idp[[SNS Identity Provider]]
        mail[[Email 시스템]]
    end
    subgraph ZMGMT[Z-MGMT Management]
        operator([Operator 개발 PC])
    end
    subgraph ZBACKUP[Z-BACKUP Backup Storage]
        backup[(Backup)]
    end

    mobile -->|DF-02·04·05 R·C / TLS| edge
    browser -->|DF-12 R Link·비밀번호 / TLS| edge
    edge -->|DF-02·04·05·12 내부 HTTP| api
    api -->|DF-03·06 R Credential·사진 / TLS| mobile
    api -->|DF-14·20 R·C SQL| db
    api -->|DF-05 R 재인코딩 JPEG| photos
    worker -->|DF-14 SQL| db
    worker -->|DF-15 삭제| photos
    api -->|DF-07 R 사진·텍스트 / TLS| ai
    api -->|DF-09·10 P·R / TLS| idp
    api -->|DF-11 R Email Link / SMTP TLS| mail
    mobile -.->|DF-01 R ID Token / SDK TLS| idp
    operator -->|DF-17 R Package·Secret / SSH| HOST
    db -.->|DF-16 R 암호화 Dump| backup
```

## 4. 흐름별 경계 통과 요약

| TB | 통과 DF | 경계 통제 |
|---|---|---|
| TB-01 | DF-02 ~ 06, 13 | TLS 종료·크기 제한·경로 허용 목록 (`edge`), 인증·인가 (`api`) |
| TB-02 | DF-02 ~ 06, 12 | `front` Network, `api`만 수신, 출처 정보는 `edge` 설정 값만 신뢰 |
| TB-03 | DF-05, 06, 14, 15, 20 | `back` Network(internal), Database 계정 분리, Repository 소유 조건 |
| TB-04 | DF-07 ~ 11, 21 | Outbound TLS·인증서 검증, Server 전용 Credential, 응답 검증 |
| TB-05 | DF-12 | Link 1회 처리, CSRF Form Token, CSP·Referrer-Policy |
| TB-06 | DF-17 | SSH 개인 Credential, 허용 출처(Pub), 운영 기록 |
| TB-07 | DF-16 | 생성 시 공개 Key 암호화, Key 분리 |
| TB-08 | DF-18 | Lock 파일, 취약점 검사, 서명 Key 보호 |
| TB-09 | DF-04 ~ 06 | `RequesterContext` 소유 조건, 다른 Account = 없음 |
| TB-10 | DF-17 (환경 선택) | 환경별 Secret, Test 데이터만, Pub 평문 예외 없음 |
