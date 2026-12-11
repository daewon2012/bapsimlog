# OPS Use Cases

- 작성 : TASK-00000002 (2026-12-12)
- 공통 규칙·Actor 정의 : [overview.md](overview.md)
- 근거 : SRC-07, SRC-08, SRC-14 ~ SRC-16, CAP-08, F-12, F-13, ENV-01 ~ ENV-04, WA-04, WA-06, WA-10, WA-17, WA-18
- 배포 대상 Host는 역할 이름(Test Host, Stage Host, Pub Host)으로만 표기한다. 접속 정보·Secret은 문서에 쓰지 않는다.
- 이 문서는 Operator의 업무 목표만 정의한다. Script 이름, 명령, 단계별 Runbook은 배포 설계(`.ai/templates/templates/app/docs/deploy.md` 기준 TASK)에서 정의한다.

## Use Case 목록
| Use Case ID | Use Case Name | Actor | Goal |
|-------------|---------------|-------|------|
| UC-OPS-001 | Release Package Build | Operator | 배포할 Server System 릴리즈 패키지를 만든다. |
| UC-OPS-002 | Server System Deployment | Operator | 릴리즈를 대상 Host(Test·Stage·Pub)에 설치·기동한다. |
| UC-OPS-003 | Deployment Rollback | Operator | 문제가 있는 릴리즈를 이전 릴리즈로 되돌린다. |
| UC-OPS-004 | Service Health Verification | Operator | 배포 후·운영 중 Server System이 정상 동작하는지 확인한다. |
| UC-OPS-005 | Mobile App Internal Test Distribution | Operator | S1 App 빌드를 내부 테스터에게 배포한다. |

```mermaid
flowchart TB
    B["UC-OPS-001<br/>Release Package Build (개발 PC)"] --> T["UC-OPS-002<br/>Test Host 설치"]
    T --> V1["UC-OPS-004<br/>Health Verification"]
    V1 -->|통과| P["UC-OPS-002<br/>Pub Host 설치 (같은 패키지)"]
    V1 -->|실패| R1["UC-OPS-003 Rollback<br/>→ 수정 후 새 버전"]
    P --> V2["UC-OPS-004"]
    V2 -->|실패| R2["UC-OPS-003 Rollback"]
    V2 -->|필요 시| S["UC-OPS-002<br/>Stage Host 설치 (장기 안정성)"]
```

## 상세 Use Cases

### UC-OPS-001 Release Package Build

**Use Case ID:** UC-OPS-001
**Use Case Name:** Release Package Build

**Actor:** Operator

**Goal:** Operator가 개발 PC에서 Server System의 Docker 이미지를 빌드하고, 모든 배포 환경에 같은 내용으로 설치할 릴리즈 패키지를 한 번 만든다 (SRC-14).

**Preconditions:**
- 개발 PC에 Docker가 설치되어 있다 (ENV-01).
- 배포할 Source 버전이 정해져 있고 회귀 테스트를 통과했다.

**Trigger:** Operator가 새 릴리즈 패키지 생성을 시작한다.

**Main Flow:**
1. Operator가 릴리즈 버전을 정하고 패키지 생성을 실행한다.
2. System(빌드 Script)이 Source 상태와 버전을 확인한다.
3. System이 Server System의 Docker 이미지를 빌드한다.
4. System이 이미지와 배포 구성 파일을 릴리즈 패키지로 묶고 무결성 확인 값을 만든다.
5. System이 패키지 위치와 버전을 Operator에게 보고한다.

**Alternative Flow:**
- A1. 대상 Host Platform이 개발 PC와 다른 경우
  - 3a. System이 대상 Host Platform용 이미지를 빌드한다 (Platform 지정 방식은 배포 설계에서 정의).

**Exception Flow:**
- E1. 빌드 실패 (Source 오류, 의존성 다운로드 실패)
  - 3a. System이 실패 원인을 출력하고 중단한다. 패키지는 만들어지지 않는다. 원인 수정 후 재시도.
- E2. 같은 버전 패키지가 이미 있음 (중복)
  - 2a. System이 중단하고 새 버전을 사용하도록 안내한다 (같은 Tag 재사용 금지).
- E3. 개발 PC Disk 부족 등 저장 실패
  - 4a. System이 실패를 보고하고 불완전한 패키지를 남기지 않는다.

**Postconditions:**
- Success: 버전별 릴리즈 패키지와 무결성 확인 값이 개발 PC에 있다.
- Failure: 해당 버전의 패키지가 없다.

**Related Requirements:** TBD — 근거: SRC-14, F-12, SRC-07
**Related APIs:** 해당 없음 (Operator Script). Script 정의는 배포 설계 단계에서 정의
**Related Screens:** 해당 없음 (Command Line)

---

### UC-OPS-002 Server System Deployment

**Use Case ID:** UC-OPS-002
**Use Case Name:** Server System Deployment

**Actor:** Operator

**Goal:** Operator가 개발 PC에서 Script 한 번으로 릴리즈 패키지를 대상 Host에 복사하고 Docker Compose로 Container를 만들고 시작해 새 버전을 서비스한다 (SRC-15, SRC-16).

**Preconditions:**
- UC-OPS-001로 만든 릴리즈 패키지가 있다.
- 대상 환경(Test / Stage / Pub)의 설정이 준비되어 있고, 개발 PC에서 대상 Host로 ssh 접속이 가능하다.
- 대상 Host에 Docker와 Docker Compose가 설치되어 있다 (Test·Stage Host: Compose 1.29.2, WA-04. Pub Host는 Test Host와 같은 구성으로 가정, WA-17).
- Pub Host·Stage Host에 설치하려면 같은 패키지가 Test Host 설치 확인(UC-OPS-004)을 통과한 기록이 있다.

**Trigger:** Operator가 대상 환경을 지정하여 배포를 실행한다.

**Main Flow:**
1. Operator가 대상 환경과 릴리즈 버전을 지정해 배포를 실행한다.
2. System(배포 Script)이 대상 환경과 패키지 무결성을 확인하고 Operator에게 보여 준다.
3. System이 ssh로 대상 Host에 접속하여 scp로 패키지를 복사한다.
4. System이 Host에서 패키지 무결성을 다시 확인하고 Docker 이미지를 적재한다.
5. System이 현재 운영 중인 버전을 이전 버전으로 기록한다.
6. Operator가 진행을 확인한다.
7. System이 Docker Compose로 Container를 만들고 시작한다 (필요한 Database 변경 포함, 방식은 배포·DB 설계에서 정의).
8. System이 Health Check가 정상이 될 때까지 기다린다.
9. Operator가 UC-OPS-004로 배포 후 확인을 수행한다.
10. System이 현재 버전과 배포 기록을 남긴다.

**Alternative Flow:**
- A1. 최초 배포 (대상 Host에 처음 설치)
  - 2a. Host 사전 점검, 배포 디렉터리 준비, 환경 설정·Secret 배치를 먼저 수행한다 (최초 준비 절차는 배포 설계에서 정의). Main Flow 3번으로 진행한다.
- A2. Stage Host 장기 안정성 테스트용 설치
  - 1a. Pub Host 릴리즈 후 필요할 때 같은 패키지를 Stage Host에 설치한다. 이후 흐름은 같다.
- A3. 확인 지점에서 중단
  - 6a. Operator가 중단한다. Container는 바뀌지 않는다.

**Exception Flow:**
- E1. ssh 접속 실패 / 패키지 복사 중단 (통신 오류)
  - 3a. System이 실패를 보고하고 중단한다. 서비스 영향 없음. 재시도 가능.
- E2. 무결성 불일치
  - 2a/4a. System이 중단한다. 서비스 영향 없음.
- E3. Container 기동 실패 / Health Check 시간 초과
  - 8a. System이 실패를 보고한다. Operator가 UC-OPS-003으로 되돌린다.
- E4. 상태 충돌 (Test Host 확인 기록 없음·불일치, 같은 버전이 이미 운영 중)
  - 2a. System이 Pub Host·Stage Host 설치를 중단한다. 서비스 영향 없음.
- E5. 대상 Host 외부 통신 불가 (WA-18 가정이 틀린 경우)
  - 9a. 배포는 되었지만 AI Food Recognition Service·SNS Identity Provider 연동 확인이 실패한다. UC-OPS-004 실패 처리에 따른다.

**Postconditions:**
- Success: 대상 Host에서 새 버전 Container가 정상 동작하고, 현재·이전 버전과 배포 기록이 남아 있다. User 데이터(Postgres)는 유지된다.
- Failure: 이전 버전이 계속 동작하거나(E1, E2, E4, A3), UC-OPS-003으로 이전 버전을 복구해야 한다(E3).

**Related Requirements:** TBD — 근거: SRC-08, SRC-15, SRC-16, F-13, ENV-02 ~ ENV-04, WA-04, WA-17, WA-18
**Related APIs:** 해당 없음 (Operator Script). Script 정의는 배포 설계 단계에서 정의
**Related Screens:** 해당 없음 (Command Line)

---

### UC-OPS-003 Deployment Rollback

**Use Case ID:** UC-OPS-003
**Use Case Name:** Deployment Rollback

**Actor:** Operator

**Goal:** 새 버전에 문제가 있을 때 Operator가 대상 Host를 직전 정상 버전으로 되돌려 서비스를 복구한다.

**Preconditions:**
- 대상 Host에 이전 버전 기록과 이전 버전 이미지가 있다 (UC-OPS-002 Main Flow 5번).

**Trigger:** 배포 후 확인 실패, Health Check 시간 초과, 또는 운영 중 새 버전 결함 발견.

**Main Flow:**
1. Operator가 대상 환경을 지정해 되돌리기를 실행한다.
2. System이 되돌릴 이전 버전을 보여 주고 Operator가 확인한다.
3. System이 이전 버전 이미지로 Container를 교체한다.
4. System이 Health Check를 기다린다.
5. Operator가 UC-OPS-004로 확인한다.
6. System이 현재 버전과 되돌리기 기록을 남긴다.

**Alternative Flow:**
- A1. 되돌리기 취소
  - 2a. Operator가 취소한다. 현재 상태가 유지된다.

**Exception Flow:**
- E1. 이전 버전 없음 (최초 배포 실패)
  - 2a. System이 되돌릴 버전이 없음을 알리고 중단한다. Operator는 원인을 수정한 새 버전을 배포한다.
- E2. 되돌릴 수 없는 Database 변경
  - 3a. 새 버전의 Database 변경이 이전 버전과 호환되지 않는다.
  - 3b. System이 중단한다. 조치 방식(Backup 복구 등)은 배포·운영 설계에서 정의한다 (TBD).
- E3. 이전 버전 기동 실패
  - 4a. System이 실패를 보고한다. 운영 장애 대응 절차로 넘긴다 (TBD, 운영 설계).

**Postconditions:**
- Success: 대상 Host에서 이전 버전이 정상 동작한다. User 데이터는 유지된다.
- Failure: 서비스가 중단된 상태일 수 있으며 장애 대응이 필요하다.

**Related Requirements:** TBD — 근거: CAP-08 (운영 상태 관리), deploy.md 9.3 (지침서)
**Related APIs:** 해당 없음 (Operator Script)
**Related Screens:** 해당 없음 (Command Line)

---

### UC-OPS-004 Service Health Verification

**Use Case ID:** UC-OPS-004
**Use Case Name:** Service Health Verification

**Actor:** Operator

**Goal:** Operator가 배포 직후와 운영 중에 Server System이 의도한 버전으로 정상 동작하고 외부 연동이 가능한지 확인한다.

**Preconditions:**
- 대상 Host에 Server System이 배포되어 있다.

**Trigger:** UC-OPS-002 / UC-OPS-003 완료, 또는 Operator가 운영 상태 점검을 시작한다.

**Main Flow:**
1. Operator가 대상 환경을 지정해 확인을 실행한다.
2. System이 Container 상태와 Health 상태를 확인한다.
3. System이 동작 중인 버전이 배포 기록과 같은지 확인한다.
4. System이 대표 기능을 확인한다 (Pub Host: 데이터를 바꾸지 않는 조회 위주. Test Host: 데이터 변경 Scenario 포함 가능).
5. System이 외부 연동(AI Food Recognition Service, SNS Identity Provider, Email 시스템)의 연결 가능 여부를 확인한다 (확인 방법·비용 영향 TBD).
6. System이 최근 Log의 오류 여부를 확인한다.
7. System이 항목별 결과를 보고한다. Test Host 확인 통과 시 확인 기록을 남긴다.

**Alternative Flow:**
- A1. 정기 점검 (배포와 무관)
  - 1a. Operator가 운영 중 점검으로 실행한다. 확인 기록은 남기지 않고 결과만 보고한다.

**Exception Flow:**
- E1. 확인 항목 실패 (Container 비정상, 버전 불일치, 대표 기능 실패)
  - 7a. System이 실패 항목을 보고한다. 배포 직후이면 Operator가 UC-OPS-003을 수행한다.
- E2. 외부 연동 실패 (외부 시스템 오류·Outbound 차단)
  - 5a. System이 실패를 보고한다. 원인(외부 장애 / Host Network)에 따른 판단 기준은 운영 설계에서 정의한다 (WA-18).
- E3. Host 접속 실패
  - 1a. System이 확인할 수 없음을 보고한다. 확인 기록을 남기지 않는다.

**Postconditions:**
- Success: 확인 결과가 보고되고, Test Host이면 다음 단계(Pub Host 설치)에 필요한 확인 기록이 남는다.
- Failure: 실패 항목이 보고되고 확인 기록은 남지 않는다.

**Related Requirements:** TBD — 근거: CAP-08, IN-10, deploy.md 9.4 (지침서)
**Related APIs:** TBD — Health·버전 확인 Endpoint는 기능 설계 단계(TASK-00000008)의 IA 설계에서 정의
**Related Screens:** 해당 없음 (Command Line)

---

### UC-OPS-005 Mobile App Internal Test Distribution

**Use Case ID:** UC-OPS-005
**Use Case Name:** Mobile App Internal Test Distribution

**Actor:** Operator
**Secondary Actor:** App Distribution Platform (Google Play Console 내부 테스트 트랙, TestFlight)

**Goal:** Operator가 S1 App의 Android·iOS 빌드를 내부 테스터가 설치할 수 있게 배포한다 (WA-10). 정식 스토어 출시는 범위 밖이며 사용자가 수행한다.

**Preconditions:**
- 연결할 Server System 환경(Test Host / Pub Host)이 동작 중이다.
- Android 서명 정보와 iOS 빌드 환경(macOS, Xcode)이 준비되어 있다 (constraints.md 2절, 개발 환경 설계에서 확정).
- App Distribution Platform의 개발자 계정이 준비되어 있다 (사용자 준비).

**Trigger:** Operator가 새 S1 App 버전의 내부 테스트 배포를 시작한다.

**Main Flow:**
1. Operator가 App 버전과 연결할 Server System 환경을 정한다.
2. Operator가 Android·iOS 빌드를 만들고 서명한다.
3. Operator가 빌드를 App Distribution Platform에 올린다.
4. App Distribution Platform이 빌드를 처리하고 내부 테스터에게 배포 가능 상태로 만든다.
5. Operator가 내부 테스터에게 배포를 알린다.

**Alternative Flow:**
- A1. Alternative Flow - Android
  - 3a. Google Play Console 내부 테스트 트랙에 올린다.
- A2. Alternative Flow - iOS
  - 3a. macOS 환경에서 빌드하여 TestFlight에 올린다. 외부 테스터 배포 시 Apple 심사가 필요할 수 있다 (TBD).

**Exception Flow:**
- E1. 빌드·서명 실패
  - 2a. Operator가 원인을 수정하고 다시 빌드한다. 배포 없음.
- E2. App Distribution Platform 처리 거절·오류 (외부 시스템 오류)
  - 4a. Platform이 거절 사유를 알린다. Operator가 수정 후 새 빌드 번호로 다시 올린다.
- E3. Server System API 버전 비호환
  - 1a. App이 요구하는 Server System 버전이 대상 환경에 없다. Server System을 먼저 배포한다 (버전 호환 정책은 배포 설계 `client-distribution.md`에서 정의).

**Postconditions:**
- Success: 내부 테스터가 새 S1 App 빌드를 설치할 수 있다.
- Failure: 이전 내부 테스트 빌드가 유지된다.

**Related Requirements:** TBD — 근거: WA-10, product-definition.md 6절 (App Store), deploy.md 13.3 (지침서)
**Related APIs:** 해당 없음
**Related Screens:** 해당 없음
