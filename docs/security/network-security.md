# 밥심로그 Network Security 정책

- 작성 : TASK-00000006 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/security.md` 35 ~ 43절, 111절, 116절
- 상위 문서 : [security-policy.md](security-policy.md) (Trust Boundary TB 정의)
- Host는 역할 이름(개발 PC, Test Host, Stage Host, Pub Host)으로만 적는다. 주소·Port 번호·접속 계정은 이 문서에 적지 않는다 (AGENTS.md). 구체적인 Port 번호·제품(Reverse Proxy, Firewall)·Docker Network 구성은 Architecture(TASK-00000007)·배포 설계(TASK-00000011)에서 정한다.
- Related Features : TBD (TASK-00000008). 모든 정책 Status `Draft`.

---

## 1. Overview

Server System은 환경마다 **Host 1대의 Docker Compose**로 실행된다 (WA-34, TC-03, TC-04). 따라서 Network Zone은 물리 Subnet이 아니라 **Host 안의 논리 영역(Container Network)과 Host 경계**로 정의한다.

| 환경 | Host | Network 조건 | 근거 |
|---|---|---|---|
| Development | 개발 PC | Agent·Operator 작업 PC. Sandbox 실행 (배포 대상 아님) | AGENTS.md |
| Test | Test Host | 내부망, Outbound 가능 | constraints.md 2절, WA-18 |
| Stage | Stage Host | 내부망, Outbound 가능 | constraints.md 2절, WA-18 |
| Production | Pub Host | 외부에서 접근 가능한 HTTPS 경로가 있다고 가정, 상세 TBD | WA-17, OQ-SEC-006 |

## 2. Trust Boundaries (Network 관련)

정의는 [security-policy.md](security-policy.md) 6절. 이 문서는 TB-01 ~ TB-08, TB-10의 Network 통제를 다룬다.

## 3. Network Zones

```mermaid
flowchart TB
    subgraph ZPUB["Z-PUB Public (Internet)"]
        APP["S1 App (User 기기)"]
        BROWSER["Browser (Email Link Web 안내 페이지)"]
    end
    subgraph HOST["Host (Test / Stage / Pub) — Docker Compose 1대"]
        subgraph ZEDGE["Z-EDGE Public Entry Point"]
            RP["HTTPS 진입점<br/>(TLS 종료, 크기·속도 제한)"]
        end
        subgraph ZAPP["Z-APP Application Zone"]
            API["Server System 요청 처리"]
            BG["배경 처리 (정리 작업 등)"]
        end
        subgraph ZDATA["Z-DATA Data Zone"]
            DB[("Database (Postgres)")]
            PHOTO[("Meal Photo 저장소")]
        end
    end
    subgraph ZEXT["Z-EXT External Integration"]
        AI["AI Food Recognition Service"]
        IDP["SNS Identity Provider"]
        MAIL["Email 시스템"]
    end
    subgraph ZMGMT["Z-MGMT Management"]
        DEV["개발 PC (Operator)"]
    end
    subgraph ZBAK["Z-BACKUP Backup Storage (위치 TBD)"]
        BAK[("Backup")]
    end
    APP -->|"HTTPS"| RP
    BROWSER -->|"HTTPS"| RP
    RP -->|"내부 Network"| API
    API --> DB
    API --> PHOTO
    BG --> DB
    BG --> PHOTO
    API -->|"HTTPS Outbound"| AI
    API -->|"HTTPS Outbound"| IDP
    API -->|"HTTPS / 암호화 발송 연결"| MAIL
    DEV -->|"SSH / scp (허용 출처만)"| HOST
    DB -.->|"암호화된 Backup"| BAK
```

| Zone | 구성 | 들어오는 Traffic | 인증 | 암호화 |
|---|---|---|---|---|
| Z-PUB | User 기기, Browser, 인터넷 | - | - | - |
| Z-EDGE | HTTPS 진입점 (Reverse Proxy 역할) | Z-PUB의 HTTPS만 | Login Session은 Z-APP에서 확인 | TLS 필수 (Pub) |
| Z-APP | Server System 요청 처리, 배경 처리 | Z-EDGE에서만 | 요청별 인증 (SEC-AUTHN-001) | Host 내부 — 필수 아님 (SEC-NET-005 ③) |
| Z-DATA | Database, Meal Photo 저장소 | Z-APP에서만 | Database Credential (SEC-AUTHN-018) | Host 내부 — 필수 아님 |
| Z-EXT | 외부 서비스 | (밥심로그 → 외부 Outbound만) | 서버 Credential | TLS 필수 |
| Z-MGMT | 개발 PC | (Host 관리 접근 시작점) | 개인 Host Credential | SSH (암호화) |
| Z-BACKUP | Backup 저장 위치 | Host에서만 쓰기 | 저장소 Credential | Backup 자체 암호화 (SEC-BACKUP-001) |

## 4. Network Exposure Matrix (지침서 116절)

| Component | Public | Private (Host 내부) | Management Only | TLS Required |
|---|---|---|---|---|
| HTTPS 진입점 (API, Web 안내 페이지) | Yes (Pub) / 내부망 (Test·Stage) | - | No | Yes (Pub 필수, Test·Stage는 EXC-SEC-001) |
| Server System 요청 처리 | No (진입점 뒤) | Yes | No | Host 내부 불필요 |
| 배경 처리 | No | Yes | No | - |
| Database | **No** | Yes (Z-APP에서만) | No | Host 내부 불필요 |
| Meal Photo 저장소 | **No** | Yes | No | - |
| Health Check 상세 | No | Yes (Host 안에서) | Yes | - |
| Health Check 공개 부분 | Yes (최소 정보, SEC-API-007) | - | - | Yes |
| SSH (Host 관리) | **No (인터넷 전체 공개 금지)** | - | Yes (허용 출처만) | SSH |
| Docker 관리 Interface | **No** | No (원격 노출 금지) | Host 안에서만 | - |
| Backup 저장소 | No | - | Yes | Backup 암호화 |

## 5. Network Security 정책

### SEC-NET-001 Network Zone과 Zone 사이 기본 거부

| 항목 | 내용 |
|---|---|
| Purpose | 한 구성 요소가 뚫려도 다른 Zone으로 바로 넘어가지 못하게 한다 (Defense in Depth). |
| Applies To | Test Host, Stage Host, Pub Host의 Compose 구성 |
| Policy | ① Zone은 3절 표로 정의한다 ② Zone 사이 통신은 3절 그림의 화살표 방향만 허용하고 나머지는 거부한다 ③ Z-DATA는 Z-APP에서만 접근한다 (Z-EDGE → Z-DATA 직접 금지) ④ Container를 Host Network 모드로 실행하지 않는다 (Architecture에서 예외 필요 시 근거 기록) ⑤ 같은 Host 안이라는 이유로 인증을 생략하지 않는다 (SEC-AUTHN-018). |
| Threats | TH-20 |
| Related | NFR-DEPLOY-001, NFR-DEPLOY-002 |
| Verification | TEST-SEC-034 (Container 연결 가능성 점검) |
| Status | Draft |

### SEC-NET-002 Public 노출 최소화

| 항목 | 내용 |
|---|---|
| Purpose | 외부 공격면을 HTTPS 진입점 하나로 줄인다. |
| Policy | Pub Host에서 인터넷에 공개하는 것은 **HTTPS 진입점 하나**(API + Web 안내 페이지 + 공개 문서)뿐이다. 평문 HTTP 접근은 처리하지 않는다 : API는 거부, Web 안내 페이지·공개 문서는 HTTPS로 전환(Redirect)만 허용 (NFR-SEC-003 AC-1). 그 밖의 서비스(Database, 관리 Interface, Monitoring, Docker)는 공개하지 않는다. |
| Allowed | HTTPS 진입점 (Port 번호는 Architecture), HTTP → HTTPS 전환 응답 |
| Denied | Database·관리 Port 공개, 평문 API 처리 |
| Threats | TH-19, TH-20 |
| Related | NFR-SEC-003, WA-17 |
| Verification | TEST-SEC-035 (외부에서 Port Scan → 진입점 외 열린 Port 없음) |
| Status | Draft |

### SEC-NET-003 Database·저장소 비공개

| 항목 | 내용 |
|---|---|
| Policy | Database와 Meal Photo 저장소는 Host 밖(인터넷, 내부망 다른 기기 포함)에서 접근할 수 없어야 한다. Compose에서 Database Port를 Host에 게시하지 않는다. Operator의 Database 접근은 Host 접속 후 Host 안에서 하거나 SSH Tunnel로 한다. 원격 Database 접속 공개가 필요하면 이 정책을 바꾸는 결정이 필요하다. |
| Threats | TH-20 |
| Related | NFR-SEC-002, TC-05 |
| Verification | TEST-SEC-035 |
| Status | Draft |

### SEC-NET-004 관리 접근 (Management Access)

| 항목 | 내용 |
|---|---|
| Purpose | 전체 권한을 주는 Host 관리 경로를 보호한다. |
| Policy | ① 관리 접근은 SSH(파일 복사 포함)만 쓴다 (TC-06) ② **Pub Host의 SSH는 인터넷 전체에 공개하지 않는다** — 허용한 출처(Operator 고정 출처, VPN, 관리용 접근 서비스 중 하나)에서만 받는다. 방식은 Pub Host 환경 정보 확인 후 결정 (OQ-SEC-006) ③ Test·Stage Host는 내부망 접근으로 한정한다 ④ 반복 인증 실패를 막는 수단(접속 시도 제한)을 둔다 (Should) ⑤ Docker 관리 Interface를 원격에 열지 않는다. |
| Denied | 인터넷 전체 공개 SSH (Pub), 원격 Docker API |
| Threats | TH-20, TH-29, TH-02 |
| Related | constraints.md 2절, WA-17, NFR-DEPLOY-003 |
| Verification | TEST-SEC-035, 배포 설계 점검 |
| Status | Draft (Pub Host 방식 OQ-SEC-006) |

### SEC-NET-005 전송 구간 암호화 (TLS)

| 항목 | 내용 |
|---|---|
| Purpose | User Credential·Meal Photo·식사 데이터의 도청·변조를 막는다. |
| Applies To | ① S1 App ↔ Server System ② Browser ↔ Web 안내 페이지 ③ Server System → AI Food Recognition Service, SNS Identity Provider, Email 시스템 ④ 개발 PC → Host (SSH) ⑤ Host → Backup 저장소 |
| Policy | ① Pub Host의 ①·②는 **TLS 1.2 이상**(1.3 권장), 공인 인증서, 인증서 검증 필수. 약한 Cipher·프로토콜 비활성 ② Pub Host 진입점은 HSTS를 사용한다 ③ Host 안 Container 사이 통신(Z-EDGE → Z-APP → Z-DATA)은 Host 밖으로 나가지 않으므로 암호화를 필수로 하지 않는다 (Architecture에서 Host 밖으로 나가는 구성이 생기면 TLS 필수) ④ 외부 호출(③)은 TLS + 인증서·Host 이름 검증 (SEC-AUTHN-019) ⑤ S1 App **릴리즈 빌드는 평문 통신을 허용하지 않는다** (NFR-SEC-003 AC-2, SEC-DEVICE-003) ⑥ Backup을 Host 밖으로 옮길 때는 암호화된 Backup을 암호화된 경로로 옮긴다. |
| Denied | Pub Host 평문 API, 인증서 검증 끄기, TLS 1.1 이하 |
| Threats | TH-19 |
| Related | NFR-SEC-003, WA-17 |
| Verification | TEST-SEC-036 (TLS 설정 점검, 평문 요청 거부, 릴리즈 빌드 평문 차단 확인) |
| Status | Draft |

### SEC-NET-006 Test·Stage Host 내부망 예외 (EXC-SEC-001)

| 항목 | 내용 |
|---|---|
| Purpose | 내부망 Test·Stage Host에 공인 인증서를 두기 어려운 경우의 평문 통신을 통제된 범위에서만 허용한다 (NFR-SEC-003 "Test Host 내부 통신 예외 여부 TBD" 해소). |
| Policy | Test·Stage Host는 TLS를 **권장**(Should, 내부 인증서 포함)하며, 평문 HTTP는 다음 조건을 **모두** 만족할 때만 허용한다 : ① 내부망 안에서만 접근 가능 ② **실제 User 개인 데이터가 없는 Test 데이터**만 있음 (SEC-DATA-009) ③ 평문 허용은 내부 테스트용 App 빌드(Debug·내부 Flavor)의 Test·Stage 주소에만 적용하고 릴리즈 빌드에는 포함하지 않음 ④ 외부 서비스 호출(Outbound)은 예외 없이 TLS ⑤ Test·Stage용 Secret은 Pub과 다름 (SEC-SECRET-003). 조건이 깨지면 예외가 사라지고 TLS 필수이다. |
| Related | NFR-SEC-003, WA-18, constraints.md 2절 |
| Verification | TEST-SEC-036 (릴리즈 빌드 평문 차단), 배포 설계 점검 |
| Status | Draft (Exception) |

### SEC-NET-007 Outbound 통제

| 항목 | 내용 |
|---|---|
| Purpose | 침해된 Container가 임의 외부로 데이터를 보내는 것을 어렵게 하고, 필요한 외부 통신만 허용한다. |
| Policy | Server System이 Host 밖으로 나가는 통신은 업무상 필요한 대상(AI Food Recognition Service, SNS Identity Provider, Email 시스템, OS·Image 갱신 출처, Backup 저장소)으로 한정하는 것을 권장한다 (Should, 허용 목록 방식은 Architecture). Database·Meal Photo 저장소 Container는 외부 통신이 필요 없다. Test·Stage Host는 내부망에서 필요한 외부 통신이 가능하다고 가정한다 (WA-18). |
| Threats | TH-29, TH-16 |
| Related | WA-18, SCN-ERR-OPS-007 |
| Verification | 배포 후 점검 (외부 연동 Health 확인) |
| Status | Draft |

### SEC-NET-008 HTTPS 진입점 (Reverse Proxy 역할)

| 항목 | 내용 |
|---|---|
| Purpose | 공개 진입점에서 1차 방어를 수행한다. 제품은 Architecture에서 정한다. |
| Policy | 진입점은 ① TLS 종료 ② 요청 크기 상한 (Meal Photo 5MB + 여유, 그 밖의 요청은 작게, SEC-API-003) ③ 요청 속도 제한 (SEC-APP-006) ④ 보안 Header 추가 (SEC-APP-010) ⑤ 공개 경로만 전달 (Health Check 상세·내부 경로 차단) ⑥ 내부 오류 정보 숨김 ⑦ Server 제품·버전 정보 노출 최소화 ⑧ 원래 요청 출처 정보를 신뢰할 수 있는 방식으로만 Z-APP에 전달 (Client가 보낸 출처 Header를 그대로 믿지 않음 — Rate Limit 우회 방지) 역할을 한다. |
| Threats | TH-25, TH-13, TH-19 |
| Related | NFR-SEC-014, NFR-PERF-003 |
| Verification | TEST-SEC-037 |
| Status | Draft |

### SEC-NET-009 Host 방화벽 정책

| 항목 | 내용 |
|---|---|
| Policy | Host 방화벽은 Default Deny로 Inbound를 막고, ① HTTPS 진입점 (Pub : 인터넷 / Test·Stage : 내부망) ② HTTP → HTTPS 전환용 Port (사용하는 경우만) ③ SSH (허용 출처만, SEC-NET-004)만 Explicit Allow 한다. Docker가 방화벽 규칙을 우회해 Port를 게시할 수 있으므로 Compose에서 Port 게시 자체를 최소화한다 (진입점만 게시). 방화벽 제품·규칙 작성은 배포 설계에서 한다. |
| Threats | TH-20 |
| Related | 지침서 39절 |
| Verification | TEST-SEC-035 |
| Status | Draft |

### SEC-NET-010 Email Link·App 연결 Domain

| 항목 | 내용 |
|---|---|
| Purpose | Email Link가 가짜 Domain·가짜 App으로 열려 Link 값이 탈취되는 것을 막는다. |
| Policy | Email Link는 Pub Host의 HTTPS Domain만 사용한다. Android App Links·iOS Universal Links는 Domain 소유 검증 파일(Domain 연결 확인)로 밥심로그 App만 Link를 열 수 있게 하고, 사용자 정의 Scheme(`bapsimlog://` 등)만으로 Link 값을 전달하지 않는다. 검증 파일은 HTTPS로만 제공한다. |
| Threats | TH-07 |
| Related | FR-AUTH-012, SCN-MOBILE-AUTH-002 |
| Verification | TEST-SEC-038 |
| Status | Draft (Pub Domain TBD, OQ-SEC-006) |

## 6. Database Network Access

SEC-NET-003. Application 계정 권한은 SEC-AUTHN-018.

## 7. Internal Service Traffic

SEC-NET-001, SEC-AUTHN-018. Host 안 Container 사이 통신 암호화는 필수가 아니다 (SEC-NET-005 ③).

## 8. Device Connectivity

Not Applicable — 관리 기기 없음. User 기기는 Z-PUB에서 HTTPS 진입점으로만 연결한다.

## 9. External Integration

| 대상 | 방향 | 통제 |
|---|---|---|
| AI Food Recognition Service | Server → 외부 | TLS, 서버 Credential, 시간 한도, 응답 검증 (SEC-AUTHN-019, SEC-APP-008), 전송 최소화 (SEC-DATA-005) |
| SNS Identity Provider | Server → 외부 (검증·연결 해제), App → 외부 (로그인 화면) | TLS, Token 검증 (SEC-AUTHN-003) |
| Email 시스템 | Server → 외부 | TLS 또는 암호화 발송 연결, 발송 Domain 인증 (SEC-AUTHN-020) |
| App Distribution Platform | 개발 PC(또는 빌드 환경) → 외부 | Platform 계정 보호 (SEC-SECRET-010) |
| Webhook (외부 → 밥심로그) | 없음 | Not Applicable (SEC-API-008) |

## 10. Open Questions

- OQ-SEC-006 : Pub Host의 공개 Domain, 관리 접근 방식(고정 출처·VPN 등), Backup 저장 위치 (Q-51)
