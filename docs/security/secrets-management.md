# 밥심로그 Secrets Management 정책

- 작성 : TASK-00000006 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/security.md` 54 ~ 59절, 112절, 117절
- 상위 문서 : [security-policy.md](security-policy.md)
- 기본 규칙 출처 : AGENTS.md "실행에 필요한 정보" (env 파일 규칙), NFR-SEC-008, NFR-SEC-009
- 이 문서는 Secret의 **종류·보관 규칙**만 정한다. 실제 값은 어디에도 적지 않으며 Secret 생성·저장 제품(Docker Secret, Vault 등) 선택은 Architecture·보안 Architecture에서 정한다.
- Related Features : TBD (TASK-00000008). 모든 정책 Status `Draft`.

---

## 1. Overview

```mermaid
flowchart TB
    subgraph DEVPC["개발 PC (Operator)"]
        EX["env.example<br/>Key·설명만 (값 없음)"]
        ENV["env.sandbox / env.test / env.stage / env.pub<br/>설정값 (Secret 없음)"]
        LOC["env.test.local / env.pub.local<br/>(Stage 확정 시 env.stage.local)<br/>Secret만, Git 제외"]
        SIGN["App 서명 Key·Store 계정<br/>(저장소 밖)"]
    end
    subgraph REPO["Git 저장소 / Release Package / Docker Image"]
        NOSEC["Secret 0건"]
    end
    subgraph HOSTX["Host (Test / Pub)"]
        HLOC["Host의 env.*.local<br/>(Operator만 읽기)"]
        CT["Container<br/>필요한 Secret만 주입"]
    end
    EX --> REPO
    ENV --> REPO
    LOC -->|"Operator가 SSH로 배치 (배포 설계)"| HLOC
    HLOC --> CT
    SIGN -.->|"빌드 시에만 사용"| APPBUILD["S1 App 빌드"]
```

## 2. Secret Types — Secret Inventory (지침서 117절)

| ID | Secret | Owner | Used By | Storage | Rotation | Logging |
|---|---|---|---|---|---|---|
| SI-01 | Database Application 계정 비밀번호 | Operator | Server System (Z-APP) | env.*.local → Container 주입 | 수동, 재기동 필요 | Never |
| SI-02 | Database 관리(초기화·Schema 변경) 계정 비밀번호 | Operator | 배포·Schema 변경 Script | env.*.local | 수동, 재기동 필요 | Never |
| SI-03 | AI Food Recognition Service API Key | Operator | Server System | env.*.local | 수동, 재기동 필요 (무중단 교체는 Architecture) | Never (끝 4자리 Mask만 허용) |
| SI-04 | Email 시스템 발송 Credential | Operator | Server System | env.*.local | 수동, 재기동 필요 | Never |
| SI-05 | Kakao Server 호출 Key (연결 해제·검증에 필요한 경우) | Operator | Server System | env.*.local | 수동 | Never |
| SI-06 | Apple Sign in with Apple Server Key (Client Secret 생성·Token 해지용) | Operator | Server System | env.*.local (Key File은 Host 보호 경로) | Apple 정책에 따라 재발급 | Never |
| SI-07 | Google Server Credential (Token 해지·검증에 필요한 경우) | Operator | Server System | env.*.local | 수동 | Never |
| SI-08 | Login Session 서명·Hash Key (서명 Token 또는 Keyed Hash를 쓰는 경우) | Server System | Server System | env.*.local | 정기 교체 가능 설계 (이전 Key 일시 병행) | Never |
| SI-09 | Email Link·Email 식별 Keyed Hash Key (제한 카운터 등) | Server System | Server System | env.*.local | 교체 시 진행 중 Link 무효 허용 | Never |
| SI-10 | TLS 인증서 Private Key (Pub Host) | Operator | HTTPS 진입점 | Host 보호 경로 (자동 갱신 방식은 Architecture) | 인증서 갱신 시 | Never |
| SI-11 | Backup 암호화 Key | Operator | Backup Script | Backup과 **다른 위치** (SEC-SECRET-011) | 연 1회 권장 + 유출 의심 시 | Never |
| SI-12 | Backup 저장소 접근 Credential | Operator | Backup Script | env.*.local | 수동 | Never |
| SI-13 | Host 접속 Credential (SSH 비밀번호 또는 Private Key) | Operator | 배포·운영 Script | env.*.local (비밀번호) / 개발 PC 보호 경로 (Key) | Operator 변경·유출 의심 시 | Never |
| SI-14 | Android App 서명 Key (Upload Key) | Operator | App 빌드 | 개발 PC 저장소 밖 + Offline Backup | 분실·유출 시 Platform 절차 | Never |
| SI-15 | iOS 서명 인증서·Provisioning, App Store Connect API Key | Operator | App 빌드 (macOS 환경) | 빌드 환경 Keychain / 저장소 밖 | Apple 정책 | Never |
| SI-16 | Google Play Console 배포 Credential (자동 배포 시) | Operator | 내부 테스트 배포 | 저장소 밖 | 수동 | Never |

- Secret이 **아닌** 값 (env 설정 파일에 둘 수 있음) : SNS Client 식별자(App에 포함되는 공개 값), 공개 Domain, Recognition Limit·AI Cap 설정값, 외부 서비스 Endpoint 주소, 보관 기간 설정. 단 Host 주소·접속 계정은 문서에는 적지 않는다.
- SI-05 ~ SI-07은 SNS별 연결 해제 범위(SEC-PRIV-007)와 검증 방식(Architecture)에 따라 필요 여부가 바뀐다.

## 3. Secrets Management 정책

### SEC-SECRET-001 저장소·산출물에 Secret 금지

| 항목 | 내용 |
|---|---|
| Purpose | Secret이 Git 이력·Docker Image·Release Package·문서로 퍼지는 것을 막는다. |
| Applies To | Source Code, 문서(`docs/`, `TASKS/`, `PLAN/` 결과물), env.example / env.sandbox / env.test / env.stage / env.pub, Docker Image, Release Package, Build Log |
| Policy | ① Secret 값은 Source Code·문서·설정 파일(local 제외)에 쓰지 않는다 ② env.example에는 모든 Key와 설명만 두고 값은 비우거나 가짜 예시만 쓴다 ③ `env.*.local`은 Git에서 제외한다 ④ Docker Image Build 단계에 Secret을 넣지 않는다 (Build 인자·Layer에 남음) ⑤ Release Package에 `env.*.local`을 넣지 않는다 ⑥ 실수로 Commit된 Secret은 이력 삭제가 아니라 **즉시 교체(SEC-SECRET-007)** 로 대응한다. |
| Denied | 위 위치의 Secret 값, Secret이 든 Image Layer |
| Threats | TH-18 |
| Related | NFR-SEC-008, NFR-DEPLOY-004, AGENTS.md |
| Verification | TEST-SEC-031 (저장소·Package·Image Secret 검색 0건), TEST-SEC-039 (env.example 값 없음) |
| Status | Draft |

### SEC-SECRET-002 Secret 저장 위치

| 항목 | 내용 |
|---|---|
| Policy | ① Server System Secret은 `env.test.local`, `env.pub.local`(Stage 확정 시 `env.stage.local`)에만 둔다 (AGENTS.md) ② Host에 배치한 local 파일은 Operator 계정만 읽을 수 있는 권한으로 둔다 ③ Container에는 그 Container가 쓰는 Secret만 주입한다 (Database Container에 AI Key 주입 금지 등) ④ 환경 변수 주입은 Process 정보·Container 조회·오류 출력으로 노출될 수 있으므로, Container 조회 권한을 Operator로 제한하고 오류·Health 출력에 환경 변수를 포함하지 않는다. 파일 방식 주입(Secret File) 채택 여부는 보안 Architecture에서 정한다 ⑤ 개발 PC의 local 파일은 저장소 밖 Backup(Operator 보관)을 유지한다 (NFR-RECOVERY-003). |
| Threats | TH-18, TH-29 |
| Related | NFR-SEC-008, NFR-RECOVERY-003, 지침서 56·57절 |
| Verification | 배포 설계 점검, TEST-SEC-031 |
| Status | Draft |

### SEC-SECRET-003 환경 분리

| 항목 | 내용 |
|---|---|
| Policy | 한 환경의 Secret을 다른 환경에 재사용하지 않는다 (Test ≠ Stage ≠ Pub). env.sandbox는 Agent 전용이며 실제 외부 서비스 Secret 대신 가짜 값·Mock을 기본으로 쓴다 (실제 Key가 필요하면 Test 전용 Key). Agent는 env.stage·env.pub(및 그 local)을 사용하지 않는다 (AGENTS.md). 외부 서비스 Key는 제공자가 허용하면 환경별로 따로 발급한다. |
| Threats | TH-18, TH-30 |
| Related | NFR-SEC-008 AC-3, AGENTS.md |
| Verification | TEST-SEC-039 (env.test.local·env.pub.local 값 비교 — 값은 출력하지 않고 일치 여부만) |
| Status | Draft |

### SEC-SECRET-004 S1 App 패키지에 Secret 금지

| 항목 | 내용 |
|---|---|
| Purpose | 누구나 내려받는 App 파일에서 Secret을 꺼내 쓰는 것을 막는다. |
| Policy | S1 App에는 Server Secret(SI-01 ~ SI-13)을 넣지 않는다. S1 App은 AI Food Recognition Service·Email 시스템을 직접 호출하지 않는다 (NFR-SEC-009). App에 들어가는 SNS Client 식별자·Server 주소는 공개 값으로 취급하며 권한 근거로 쓰지 않는다. |
| Threats | TH-18 |
| Related | NFR-SEC-009, A-05 |
| Verification | TEST-SEC-030 (Android·iOS 빌드 결과물 문자열 검사) |
| Status | Draft |

### SEC-SECRET-005 Secret 접근 최소화

| 항목 | 내용 |
|---|---|
| Policy | Secret을 읽을 수 있는 사람은 Operator뿐이다. Agent는 env.sandbox, env.test(env.test.local 포함)만 쓴다. Secret을 채팅·메일·Issue·작업 문서로 전달하지 않는다. 외부 서비스 Console 계정(AI, Email, SNS 개발자 계정, App Store·Play Console)은 개인 계정 + 2단계 인증을 사용한다 (Should). |
| Threats | TH-18, TH-29 |
| Related | AGENTS.md |
| Verification | 운영 점검 |
| Status | Draft |

### SEC-SECRET-006 Rotation

| 항목 | 내용 |
|---|---|
| Policy | ① **교체 계기** : 유출 의심, Operator 변경, 외부 제공자 요구, 정기 교체(주기는 운영 설계에서 정함 — 기본 권장 연 1회) ② **분류** : SI-01·02·04·05·07·12·13은 "교체 + 재기동 필요", SI-03은 "교체 + 재기동"(제공자가 Key 2개 병행을 지원하면 무중단), SI-08·09는 "이전 Key 병행 기간을 둘 수 있게 설계"(교체 시 Login Session을 모두 끊지 않기 위해, 보안 Architecture), SI-10은 만료 전 자동·수동 갱신, SI-14·15는 Platform 절차로만 교체 가능(사실상 Non-Rotatable, 분실 대비 Backup 필수) ③ 교체 절차는 운영 Runbook에 둔다 (운영 설계 TASK) ④ 교체 실행은 기록한다 (AUDIT-OPS-004). |
| Related | 지침서 58절 |
| Verification | 운영 Runbook 검토, Test Host에서 교체 연습 (Should) |
| Status | Draft |

### SEC-SECRET-007 폐기·유출 대응

| 항목 | 내용 |
|---|---|
| Policy | Secret 유출이 의심되면 ① 해당 Secret을 제공자 쪽에서 폐기(Revoke)하고 새 값으로 교체 ② SI-08 유출 시 모든 Login Session 무효화 (SEC-SESS-004 ⑤) ③ SI-01·02 유출 시 Database 접근 기록 확인 ④ SI-03 유출 시 제공자 사용량 확인·상한 설정 ⑤ 영향 범위를 기록하고 개인정보 유출 여부를 판단한다 (SEC-MON-003, SEC-PRIV-009). |
| Threats | TH-18 |
| Related | 지침서 112절 Incident Response |
| Verification | 운영 Runbook 검토 |
| Status | Draft |

### SEC-SECRET-008 Secret Log 기록 금지와 Masking

| 항목 | 내용 |
|---|---|
| Policy | 다음 값은 Application Log, Audit, 오류 응답, Health Check, Build·배포 Log, Script 출력에 기록하지 않는다 : 비밀번호, Login Session Credential(사용·갱신), Authorization Header 전체, Email Link 값, SNS 인증 결과 원문, API Key, Private Key, Database 연결 문자열의 비밀번호, Backup 암호화 Key. 식별이 필요하면 API Key 끝 4자리 등 **Mask된 값**만 쓴다 (`****ABCD`). 배포 Script는 `--dry-run`·오류 출력에서도 Secret을 출력하지 않는다. |
| Threats | TH-18, TH-24 |
| Related | NFR-SEC-008, NFR-PRIV-002, NFR-SEC-004 AC-2 |
| Verification | TEST-SEC-023, TEST-SEC-041 (Log·Script 출력 Secret 검색) |
| Status | Draft |

### SEC-SECRET-009 인증서 관리

| 항목 | 내용 |
|---|---|
| Policy | Pub Host TLS 인증서는 공인 인증서를 쓰고 만료 전에 갱신한다 (자동 갱신 권장). 만료 임박은 감시 대상이다 (SEC-MON-002). Private Key는 Host 보호 경로에 두고 저장소에 넣지 않는다. 발급 방식·제품은 Architecture·배포 설계에서 정한다. |
| Related | NFR-SEC-003 |
| Verification | TEST-SEC-036 |
| Status | Draft |

### SEC-SECRET-010 App 서명 Key·Store 계정 보호

| 항목 | 내용 |
|---|---|
| Purpose | 서명 Key 유출로 가짜 밥심로그 App이 배포되거나, 분실로 업데이트를 못 하는 상황을 막는다. |
| Policy | Android Upload Key·iOS 서명 자료(SI-14 ~ 16)는 저장소 밖 보호된 위치에 두고 암호화된 Offline Backup을 유지한다. 가능하면 Platform 관리 서명(Google Play App Signing)을 사용한다 (Should). Store Console 계정은 2단계 인증을 사용한다. |
| Threats | TH-18, TH-26 |
| Related | UC-OPS-005, NFR-DEPLOY-007 |
| Verification | 개발 환경 설계(TASK-00000014) 점검 |
| Status | Draft |

### SEC-SECRET-011 Backup Key 분리 보관

| 항목 | 내용 |
|---|---|
| Policy | Backup 암호화 Key(SI-11)는 Backup 파일과 같은 저장 위치에 두지 않는다. Key 분실 시 Backup을 복원할 수 없으므로 Operator가 별도 보관본을 유지한다. |
| Related | NFR-BACKUP-003, SEC-BACKUP-001 |
| Verification | 복원 연습 (NFR-BACKUP-005) |
| Status | Draft |

## 4. Secret Distribution

- 개발 PC의 `env.<환경>.local` → Operator가 SSH로 Host에 배치 → Container 기동 시 주입. 배치·주입 방식은 배포 설계(TASK-00000011)에서 정한다.
- Release Package에는 Secret이 없으므로 같은 Package를 env.test, env.pub에 함께 쓴다 (NFR-DEPLOY-004).

## 5. Environment Separation

SEC-SECRET-003. env 파일 역할은 AGENTS.md를 따른다.

## 6. Access Control

SEC-SECRET-002, SEC-SECRET-005.

## 7. Device Credential Management

Not Applicable — 관리 기기 없음. User 기기의 Login Session 보관은 SEC-DEVICE-001.

## 8. Backup Credential

SI-11, SI-12, SEC-SECRET-011.

## 9. Incident Response

SEC-SECRET-007, SEC-MON-003.

## 10. Open Questions

- 없음 (Secret 저장 제품·주입 방식은 보안 Architecture 결정 항목, [open-questions.md](open-questions.md) 4절)
