# 개발 공통 작업 지침서

## 1. 목적과 읽는 순서

Clean Architecture 4계층(EBR → ABR → IA → FD)으로 설계된 기능을 코드로 구현할 때 **모든 계층에 공통으로 적용되는 규칙**을 정의한다.

개발 TASK를 수행할 때는 다음 순서로 문서를 읽는다.

```text
1. {TEMPLATE}/docs/dev.md            ← 공통 규칙 (이 문서)
2. {TEMPLATE}/docs/dev-{layer}.md    ← 해당 계층 규칙
3. {TEMPLATE}/TEST.md               ← 테스트 규칙
```

계층별 문서는 이 문서의 내용을 반복하지 않는다. 두 문서가 충돌하면 **계층별 문서를 우선**하고, 충돌 내용을 `open-request.md`에 기록한다.

용어는 `GLOSSARY.md`를 따른다.

---

## 2. 개발 흐름과 계층별 지침서

```text
EBR 개발  ({TEMPLATE}/docs/dev-ebr.md)   Enterprise Business Rule   비즈니스 개념·규칙
   ↓
ABR 개발  ({TEMPLATE}/docs/dev-abr.md)   Application Business Rule  Use Case 처리 흐름, Port 정의
   ↓
IA 개발   ({TEMPLATE}/docs/dev-ia.md)    Interface Adapters         형식 변환, Port 구현
   ↓
FD 개발   ({TEMPLATE}/docs/dev-fd.md)    Frameworks & Drivers       실제 외부 요소, 조립·설정
   ↓
배포 / 운영
```

* 하나의 기능은 안쪽 계층부터 바깥 계층 순서로 개발한다.
* 각 계층은 이전 계층 TASK의 `report.md`("다음 단계로 넘기는 것")를 입력으로 사용한다.
* 바깥 계층 개발 중 안쪽 계층의 문제를 발견하면, 바깥 계층에서 우회하지 않고 해당 계층 TASK로 돌아가 수정한다.

---

## 3. 공통 확인 문서

모든 개발 TASK는 작업 전에 다음 문서를 확인한다. 계층별 추가 문서는 각 계층 지침서에 정의한다.

```text
AGENTS.md
GLOSSARY.md
{TEMPLATE}/TEST.md
docs/features/
    {layer}/{domain}.md              # 구현 대상 Feature
    dependencies.md                  # Port 목록, 기능 간 선후 관계
    feature-traceability.md          # Requirement ↔ Feature 추적
docs/architecture/
    technology-stack.md              # 언어, Framework, 테스트 도구
    repository-architecture.md       # 코드 위치, Package 규칙
docs/architecture/security/
    security-controls.md             # 구현할 보안 통제(CTRL)와 구현 위치(계층), 검증 방법
이전 계층 TASK의 report.md
```

* 보안은 정책(`docs/security/`)이 아니라 **통제**(`docs/architecture/security/`)를 기준으로 구현한다. 구현 대상 Feature와 계층에 해당하는 CTRL을 모두 구현하고, 검증 방법에 맞는 테스트를 작성한다.

* 설계 문서에 없는 기능, 규칙, 기술을 임의로 추가하지 않는다.
* 설계 문서끼리 내용이 다르거나 구현이 불가능하면 `open-request.md`에 기록하고, 가능한 범위에서 진행한다.

---

## 4. 의존성 규칙

### 4.1 방향

의존성은 항상 **바깥에서 안쪽으로만** 향한다.

```text
FD  →  IA  →  ABR  →  EBR
```

### 4.2 계층별 허용 범위 요약

| 사용 대상 → | EBR | ABR | IA | FD | Framework / Library |
|---|---|---|---|---|---|
| **EBR** | ○ | × | × | × | 언어 표준만 |
| **ABR** | ○ | ○ | × | × | 언어 표준 + 공통 기반 기능의 추상화 |
| **IA** | ○ (Mapping) | ○ | ○ | Interface만 | 변환·검증 목적 |
| **FD** | 조립 목적 | 조립 목적 | ○ | ○ | 모두 |

세부 허용·금지 항목은 각 계층 지침서의 "의존성 규칙"을 따른다.

### 4.3 자동 검사

* 가능하면 Lint 규칙 또는 Architecture Test로 금지 의존성을 자동 검사하고, `test:regression`에 포함한다.
* 바깥 계층의 타입(Framework, DB, HTTP 타입)이 안쪽 계층의 시그니처에 나타나면 안 된다.

---

## 5. 코드 위치

코드 위치는 `docs/architecture/repository-architecture.md`를 따른다.
별도 정의가 없으면 다음 구조를 기본으로 한다.

```text
src/
├── {application}/                     # backend, web, mobile, desktop ...
│   ├── domain/{domain}/               # EBR
│   ├── application/{domain}/          # ABR
│   ├── adapters/                      # IA
│   │   ├── inbound/{domain}/
│   │   └── outbound/{domain}/
│   ├── infrastructure/                # FD
│   └── main/                          # FD: 진입점, Composition Root
├── shared/                            # 여러 Application이 공유하는 EBR 등
├── deploy/                            # 배포 Script (Application 코드와 분리)
├── script/                            # 운영 Script (Application 코드와 분리)
│   ├── deploy/                        # 배포 Script ({TEMPLATE}/docs/deploy.md 11절)
│   └── operation/                     # 운영 Script ({TEMPLATE}/docs/operation.md 14절)
└── tests/                             # 계층별 / 전체 테스트 ({TEMPLATE}/TEST.md 4.2절)
```

* `{domain}`은 `docs/features/`의 Domain 이름과 동일하게 사용한다.
* `src/deploy/`, `src/script/`에는 배포·운영 Script만 둔다. Application 동작에 필요한 코드나 Build 설정은 두지 않는다.
  * `src/deploy/`: 배포 설계(TASK-00000011)에서 작성하는 패키지 Build(`build-package.ps1`), 전달, Release, Rollback, 상태 확인 Script와 공통 설정 파일(`deploy.conf`). 배포 대상 Host와 경로는 `--env`로 지정한 env 파일에 따라 결정된다. (`{TEMPLATE}/docs/deploy.md` 6.1절)
  * `src/script/operation/`: 운영 설계(TASK-00000012)에서 작성하는 기동·중지, Log 조회, Backup·복구, Health 점검, 정리 Script
  * 두 폴더의 Script는 같은 설정 파일과 변수 이름(`docs/deploy/variables.md`)을 사용하고, `{TEMPLATE}/docs/deploy.md` 11.2절의 Script 요구 사항(즉시 중단, 사전 확인, `--dry-run`, 확인 지점, 기록, Secret 보호, `--help`)을 따른다.
  * 개발 TASK에서 Script를 수정해야 하면(예: 새 서비스 추가로 Compose 변경) 해당 TASK에서 함께 수정하고, `docs/deploy/`, `docs/operation/`의 Runbook도 같이 갱신한다.
* 파일·Class·Method 이름은 `docs/features/`와 `GLOSSARY.md`의 용어를 그대로 사용한다.
* Framework 관례상 다른 구조가 필요하면 Framework 관례를 따르고 `repository-architecture.md`에 대응 관계를 기록한다.

---

## 6. 계층 간 연결 규칙

계층 사이에서 주고받는 요소는 **정의하는 계층**과 **사용·구현하는 계층**이 다르다. 다음 흐름이 끊기지 않도록 관리한다.

### 6.1 Port

```text
ABR: Outbound Port Interface 정의 + src/tests/fakes/에 Fake 구현
  ↓
IA:  Gateway가 Port 구현 + Port 계약 테스트 (Fake와 Gateway 모두 통과)
  ↓
FD:  Composition Root에서 Port ↔ Gateway 연결 + 실제 환경에서 계약 테스트 통과
```

* Port 시그니처는 ABR이 소유한다. IA / FD 편의로 변경하지 않는다.
* Port를 추가·변경하면 `docs/features/dependencies.md`의 Port 목록과 일치하는지 확인한다.

### 6.2 오류 코드

```text
EBR: Domain Error 정의 (규칙 위반)
ABR: Application Error 정의 (권한 없음, 대상 없음, 중복 등)
  ↓
IA:  Error Mapping (Domain / Application Error ↔ 외부 오류 형식, 외부 오류 → Application Error)
```

* 오류 코드 이름은 `docs/features/`의 Failure 항목과 동일하게 사용한다.

### 6.3 데이터 형식

```text
외부 요청 ─(IA: DTO → Input Model)→ ABR ─(EBR 객체)→ ABR ─(Output Model)→ IA: Presenter → 외부 응답
ABR ─(Port: EBR 타입)→ IA: Gateway ─(Persistence Model / 외부 형식)→ FD
```

* 각 계층은 자신의 데이터 형식을 가진다. DTO, Persistence Model을 안쪽 계층으로 전달하지 않는다.

### 6.4 현재 시각, 식별자

* EBR은 현재 시각·식별자를 Method 인자로 받는다.
* ABR은 `Clock`, `IdGenerator` Port로 얻어 EBR에 전달한다.
* FD는 실제 구현을 Composition Root에서 연결한다.

---

## 7. 공통 구현 원칙

* 설계 문서의 Feature ID 단위로 구현하고, 코드·테스트·보고서에서 같은 Feature ID를 사용한다.
* Logging, Configuration, 공통 오류 응답 등 공통 기반 기능은 Architecture 단계에서 정의된 것(`docs/architecture/common-foundation.md`)을 사용하고, 계층별로 새로 만들지 않는다. 안쪽 계층(ABR)은 추상화(Interface)로만 사용한다.
* 공통 기반 기능 자체는 공통 기능 TASK(AGENTS.md Major 10~19)에서 **Domain TASK보다 먼저** 개발한다. 공통 기능 TASK도 이 문서와 같은 계층 지침서(`{TEMPLATE}/docs/dev-{layer}.md`)를 따른다.
* 민감정보(비밀번호, Token, 개인정보, Secret)를 코드, Log, 오류 메시지, 문서에 남기지 않는다.
* 관련 없는 파일과 로직은 변경하지 않는다.

---

## 8. 테스트

모든 개발 TASK는 `{TEMPLATE}/TEST.md`를 따른다.

| 계층 | Suite Tag | 주 테스트 위치 | {TEMPLATE}/TEST.md |
|---|---|---|---|
| EBR | `ebr` | Stack 관례 위치 | 5.1절 |
| ABR | `abr` | Stack 관례 위치 (+ `src/tests/fakes/`) | 5.2절 |
| IA | `ia` | Stack 관례 위치 + `src/tests/contract/` | 5.3절 |
| FD | `fd` | `src/tests/integration/`, `src/tests/e2e/` | 5.4, 5.5, 6.3절 |

* 테스트 이름에 Feature ID를 포함한다. (예: `[ABR-DEVICE-001] Serial Number 중복이면 저장하지 않는다`)
* 계층별 세부 테스트 기준은 각 계층 지침서의 "테스트"를 따른다.

---

## 9. 공통 작업 절차

```text
1. 설계 정리     : 구현 대상 Feature와 이전 계층 report.md를 읽고 구현 항목을 정리한다.
2. Baseline 확인 : test:regression을 실행하여 현재 상태를 기록한다.
3. 구현         : 계층 지침서의 "작업 절차"에 따라 구현한다.
4. 테스트       : 계층 지침서의 "테스트" 기준으로 테스트를 작성하고 통과시킨다.
5. 의존성 확인   : 금지 의존성이 없는지 확인한다.
6. 회귀 확인     : test:{layer}, test:regression을 실행하여 전체 통과를 확인한다.
                  (FD는 test:integration, 필요 시 test:full)
7. 보고         : 10절 형식으로 report.md를 작성한다.
```

여러 Domain을 개발할 때는 `docs/features/dependencies.md`의 선후 관계에 따라, 다른 Domain에 의존하지 않는 Domain부터 진행한다.

---

## 10. report.md 형식

TASK 폴더(`TASKS/{TASK 이름}/`)의 `report.md`에 다음 내용을 기록한다.

```markdown
# {TASK ID} 작업 보고

## 구현 내용
- 구현한 Feature ID 목록
- 주요 파일 위치

## 다음 단계로 넘기는 것
(계층 지침서의 "다음 단계로 넘기는 것" 항목)

## 설계와 달라진 점
- 내용, 이유, 영향받는 Feature

## Test Result
({TEMPLATE}/TEST.md 11절 형식)

## 미결 사항
- open-request.md 항목 요약
```

---

## 11. 공통 금지 사항

* 의존성 방향(FD → IA → ABR → EBR)을 위반하지 않는다.
* 설계 문서에 근거가 없는 기능, 규칙, 기술을 임의로 추가하지 않는다.
* 바깥 계층에서 안쪽 계층의 문제를 우회하여 해결하지 않는다.
* 테스트를 통과시키기 위해 기대 결과를 바꾸거나, `src/`에 테스트 전용 분기를 넣지 않는다.
* 민감정보를 코드, Log, 문서에 남기지 않는다.

---

## 12. 공통 완료 조건

계층별 완료 조건과 함께 다음을 모두 만족해야 한다.

* [ ] 대상 Feature가 모두 구현되어 있고, 코드·테스트·보고서에 Feature ID가 일관되게 사용되어 있다.
* [ ] 금지 의존성이 없다.
* [ ] `test:{layer}`와 `test:regression`이 전체 통과한다. (FD는 `test:integration`)
* [ ] 설계와 달라진 점과 미결 사항이 기록되어 있다.
* [ ] `report.md`가 10절 형식으로 작성되어 있다.
