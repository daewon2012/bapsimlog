# Common Scenario — OPS (배포·운영)

- 작성 : TASK-00000003 (2026-12-12)
- 관련 Use Case : [UC-OPS.md](../../use-cases/UC-OPS.md) (UC-OPS-001 ~ 005)
- Actor : Operator (Script·Command Line 사용, 관리자 Web 없음 — WA-06)
- 배포 대상 Host는 역할 이름(Test Host, Stage Host, Pub Host)으로만 쓴다. 접속 정보·Secret은 문서에 쓰지 않는다.
- Script 이름·명령·Runbook은 배포 설계(`.ai/templates/templates/app/docs/deploy.md` 기준 TASK)에서 정한다. 이 문서는 업무 흐름만 정의한다.

## 상태 모델 — Release (버전별)
```mermaid
stateDiagram-v2
    [*] --> 패키지생성: SCN-COM-OPS-001
    패키지생성 --> Test설치: SCN-COM-OPS-002 (Test Host)
    Test설치 --> Test확인통과: SCN-COM-OPS-004 통과
    Test설치 --> 되돌림: 확인 실패 → SCN-COM-OPS-003
    Test확인통과 --> Pub운영중: SCN-COM-OPS-002 (Pub Host)
    Pub운영중 --> 되돌림: 결함 → SCN-COM-OPS-003
    Pub운영중 --> Stage설치: 필요 시 장기 안정성 테스트
    되돌림 --> [*]: 수정 후 새 버전
```

```mermaid
flowchart TB
    B["SCN-COM-OPS-001<br/>Release Package Build"] --> T["SCN-COM-OPS-002<br/>Test Host 설치"]
    T --> V1["SCN-COM-OPS-004<br/>확인"]
    V1 -->|통과·확인 기록| P["SCN-COM-OPS-002<br/>Pub Host 설치 (같은 패키지)"]
    V1 -->|실패| R1["SCN-COM-OPS-003 Rollback"]
    P --> V2["SCN-COM-OPS-004"]
    V2 -->|실패| R2["SCN-COM-OPS-003 Rollback"]
    V2 -->|필요 시| S["SCN-COM-OPS-002<br/>Stage Host 설치"]
    P -.->|Server 먼저| APPD["SCN-COM-OPS-005<br/>Mobile App 내부 테스트 배포"]
```

---

## SCN-COM-OPS-001 Release Package Build

| 항목 | 내용 |
|---|---|
| Related Use Case | UC-OPS-001 Release Package Build |
| Purpose | 모든 배포 환경에 같은 내용으로 설치할 Release Package를 Release마다 한 번 만든다 (SRC-14). |
| Actors | Operator, System(빌드 Script) |
| Preconditions | 개발 PC에 Docker가 있다. 배포할 Source 버전이 회귀 테스트를 통과했다. |
| Trigger | Operator가 릴리즈 버전을 지정해 패키지 생성을 시작한다. |

**Main Flow**
1. Operator가 릴리즈 버전을 지정해 패키지 생성을 실행한다.
2. System이 Source 상태와 버전을 확인한다 (같은 버전 패키지가 없어야 한다).
3. System이 대상 Host Platform용 Server System Docker 이미지를 빌드한다.
4. System이 이미지와 배포 구성 파일을 Release Package로 묶고 무결성 확인 값을 만든다.
5. System이 패키지 위치와 버전을 보고한다.

| Entity | Before State | Action | After State |
|---|---|---|---|
| Release Package (버전 v) | 없음 | 생성 | 패키지생성 |

**Business Rules**
- 같은 버전(Tag) 재사용 금지 (UC-OPS-001 E2).
- 실패 시 불완전한 패키지를 남기지 않는다 (UC-OPS-001 E3).

**Related Scenarios** : [SCN-ERR-OPS-001](../error/operations.md) 빌드 실패, SCN-ERR-OPS-002 같은 버전 존재, SCN-ERR-OPS-012 저장 공간 부족

---

## SCN-COM-OPS-002 Server System Deployment

| 항목 | 내용 |
|---|---|
| Related Use Case | UC-OPS-002 Server System Deployment |
| Purpose | 개발 PC에서 Script 한 번으로 Release Package를 대상 Host에 복사하고 Docker Compose로 Container를 만들고 시작한다 (SRC-15, SRC-16). |
| Actors | Operator, System(배포 Script), 대상 Host |
| Preconditions | Release Package가 있다. 대상 환경 설정이 준비되어 있다. 대상 Host에 Docker·Docker Compose가 있다 (WA-04, Pub Host는 WA-17 가정). Pub·Stage Host 설치는 같은 패키지의 Test Host 확인 기록이 있다. |
| Trigger | Operator가 대상 환경과 버전을 지정해 배포를 실행한다. |

**Main Flow**
1. Operator가 대상 환경(Test / Stage / Pub)과 버전을 지정해 배포를 실행한다.
2. System이 대상 환경, 패키지 무결성, (Pub·Stage이면) Test Host 확인 기록을 확인해 보여 준다.
3. System이 대상 Host에 접속해 패키지를 복사한다.
4. System이 Host에서 무결성을 다시 확인하고 이미지를 적재한다.
5. System이 현재 운영 버전을 이전 버전으로 기록한다.
6. Operator가 진행을 확인한다.
7. System이 Docker Compose로 Container를 만들고 시작한다 (Database 변경 포함, 방식은 배포·DB 설계).
8. System이 Health Check 정상까지 기다린다 (대기 시간 TBD).
9. Operator가 [SCN-COM-OPS-004](#scn-com-ops-004-service-health-verification)로 확인한다.
10. System이 현재 버전과 배포 기록을 남긴다.

**Alternative Flow**
- 2a. 최초 배포: Host 사전 점검, 배포 디렉터리 준비, 환경 설정·Secret 배치를 먼저 수행한다 (배포 설계).
- 1a. Stage Host: Pub Host 릴리즈 후 필요 시 같은 패키지를 설치한다.
- 6a. Operator가 중단하면 Container는 바뀌지 않는다.

| Entity | Before State | Action | After State |
|---|---|---|---|
| 대상 Host 운영 버전 | v-1 | 배포 | v (이전 버전 v-1 기록) |
| Release (v) | 패키지생성 / Test확인통과 | 설치 | Test설치 / Pub운영중 / Stage설치 |
| User 데이터 (Postgres) | 유지 | - | 유지 |

**Business Rules**
- Release는 Test Host 설치 검증 → Pub Host → 필요 시 Stage Host 순서 (AGENTS.md, deploy.md 9.5).
- Pub·Stage Host에는 Test Host 확인을 통과한 같은 패키지만 설치한다.
- 배포 중 Server System 일시 사용 불가 시간 허용 여부는 TBD ([SCN-ERR-SYSTEM-003](../error/system.md)).

**Related Scenarios** : [SCN-ERR-OPS-003](../error/operations.md) ~ 007, SCN-ERR-OPS-010 동시 배포, SCN-ERR-OPS-012 Host 저장 공간, [SCN-ERR-SYSTEM-003](../error/system.md)

---

## SCN-COM-OPS-003 Deployment Rollback

| 항목 | 내용 |
|---|---|
| Related Use Case | UC-OPS-003 Deployment Rollback |
| Purpose | 새 버전에 문제가 있을 때 대상 Host를 직전 정상 버전으로 되돌린다. |
| Actors | Operator, System(배포 Script) |
| Preconditions | 대상 Host에 이전 버전 기록과 이미지가 있다. |
| Trigger | 배포 후 확인 실패, Health Check 시간 초과, 운영 중 결함 발견. |

**Main Flow**
1. Operator가 대상 환경을 지정해 되돌리기를 실행한다.
2. System이 되돌릴 이전 버전을 보여 주고 Operator가 확인한다.
3. System이 이전 버전 이미지로 Container를 교체한다.
4. System이 Health Check를 기다리고, Operator가 [SCN-COM-OPS-004](#scn-com-ops-004-service-health-verification)로 확인한다.
5. System이 현재 버전과 되돌리기 기록을 남긴다.

| Entity | Before State | Action | After State |
|---|---|---|---|
| 대상 Host 운영 버전 | v | 되돌리기 | v-1 |
| Release (v) | Test설치 / Pub운영중 | 되돌리기 | 되돌림 |

**Related Scenarios** : [SCN-ERR-OPS-008](../error/operations.md) 이전 버전 없음, SCN-ERR-OPS-009 되돌릴 수 없는 Database 변경, SCN-ERR-OPS-005 기동 실패

---

## SCN-COM-OPS-004 Service Health Verification

| 항목 | 내용 |
|---|---|
| Related Use Case | UC-OPS-004 Service Health Verification |
| Purpose | 배포 직후·운영 중 Server System이 의도한 버전으로 정상 동작하고 외부 연동이 가능한지 확인한다. |
| Actors | Operator, System(확인 Script), AI Food Recognition Service, SNS Identity Provider, Email 시스템 |
| Preconditions | 대상 Host에 Server System이 배포되어 있다. |
| Trigger | SCN-COM-OPS-002 / 003 완료, 또는 정기 점검. |

**Main Flow**
1. Operator가 대상 환경을 지정해 확인을 실행한다.
2. System이 Container·Health 상태를 확인한다.
3. System이 동작 버전이 배포 기록과 같은지 확인한다.
4. System이 대표 기능을 확인한다 (Pub Host: 데이터를 바꾸지 않는 조회 위주, Test Host: 데이터 변경 포함 가능).
5. System이 외부 연동(AI Food Recognition Service, SNS Identity Provider, Email 시스템) 연결 가능 여부를 확인한다 (방법·비용 영향 TBD).
6. System이 최근 Log 오류를 확인한다.
7. System이 항목별 결과(성공·실패 개수와 실패 항목)를 보고한다. Test Host 확인 통과 시 확인 기록을 남긴다.

**Alternative Flow** : 1a. 정기 점검은 확인 기록 없이 결과만 보고한다.

| Entity | Before State | Action | After State |
|---|---|---|---|
| Release (v) | Test설치 | 확인 통과 | Test확인통과 (확인 기록) |

**Business Rules** : 항목 중 하나라도 실패하면 확인 기록을 남기지 않는다 (UC-OPS-004 Postconditions). 결과는 항목별로 보고한다 (Partial Failure 표시).

**Related Scenarios** : [SCN-ERR-OPS-005](../error/operations.md), SCN-ERR-OPS-007 외부 통신 불가, SCN-ERR-OPS-003 Host 접속 실패

---

## SCN-COM-OPS-005 Mobile App Internal Test Distribution

| 항목 | 내용 |
|---|---|
| Related Use Case | UC-OPS-005 Mobile App Internal Test Distribution |
| Purpose | S1 App의 Android·iOS 빌드를 내부 테스터가 설치할 수 있게 배포한다 (WA-10). 정식 스토어 출시는 범위 밖. |
| Actors | Operator, App Distribution Platform |
| Preconditions | 연결할 Server System 환경(Test Host / Pub Host)이 동작 중이다. 서명·빌드 환경과 개발자 계정이 준비되어 있다. |
| Trigger | Operator가 새 S1 App 버전의 내부 테스트 배포를 시작한다. |

**Main Flow**
1. Operator가 App 버전과 연결할 Server System 환경을 정한다.
2. Operator가 연결할 Server System 버전이 App과 호환되는지 확인한다.
3. Operator가 Android·iOS 빌드를 만들고 서명한다.
4. Operator가 빌드를 App Distribution Platform에 올린다.
5. App Distribution Platform이 빌드를 처리해 내부 테스터에게 배포 가능 상태로 만든다.
6. Operator가 내부 테스터에게 배포를 알린다.

| Entity | Before State | Action | After State |
|---|---|---|---|
| 내부 테스트 빌드 (플랫폼별) | 이전 빌드 | 업로드·처리 | 새 빌드 배포 가능 |

**Business Rules**
- Server System을 먼저 배포하고 App을 배포한다 (UC-OPS-005 E3).
- Android·iOS는 각각 독립적으로 처리된다. 한 플랫폼만 성공한 경우(Partial Failure) 성공한 플랫폼 빌드는 유지하고 실패한 플랫폼만 다시 올린다.

**Related Scenarios** : [SCN-MOBILE-OPS-001](../mobile/operations.md) Android / iOS 배포 차이, [SCN-ERR-OPS-011](../error/operations.md) 빌드·서명 실패, Platform 거절, [SCN-ERR-SYSTEM-004](../error/system.md) 버전 비호환

---

## Failure Checklist (지침서 20절)

| 항목 | OPS-001 | OPS-002 | OPS-003 | OPS-004 | OPS-005 |
|---|---|---|---|---|---|
| Network Failure | OPS-001 (의존성 다운로드) | OPS-003 | OPS-003 | OPS-003 | OPS-011 |
| Authentication Failure | N/A | OPS-003 (Host 인증) | OPS-003 | OPS-003 | OPS-011 (개발자 계정) |
| Permission Denied | N/A | OPS-003 | OPS-003 | OPS-003 | OPS-011 |
| Invalid Input | OPS-001 (버전 형식) | OPS-004, 006 | 2 (확인) | 대상 환경 오류 → 중단 | OPS-011 |
| Missing Input | OPS-001 | 설정 누락 → 2a 중단 | OPS-008 | N/A | OPS-011 |
| Duplicate Request | OPS-002 | OPS-006 (같은 버전 운영 중) | 같은 버전 → 중단 | 결과만 다시 보고 | OPS-011 (빌드 번호) |
| Resource Not Found | N/A | 패키지 없음 → 중단 | OPS-008 | N/A | N/A |
| State Conflict | N/A | OPS-006 | OPS-009 | N/A | SYSTEM-004 |
| Server Error | N/A | OPS-005 | OPS-005 | OPS-005 | N/A |
| External API Failure | OPS-001 | OPS-007 | N/A | OPS-007 | OPS-011 |
| Timeout | N/A | OPS-005 | OPS-005 | OPS-005 | OPS-011 |
| Retry | Operator 수동 | Operator 수동 | Operator 수동 | Operator 수동 | Operator 수동 |
| Partial Failure | OPS-012 | OPS-003 (복사 중단) | N/A | 7 (항목별 결과) | Android / iOS 개별 (Business Rule) |
| Concurrent Request | N/A | OPS-010 | OPS-010 | N/A | N/A |
