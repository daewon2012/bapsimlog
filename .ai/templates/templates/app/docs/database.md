# Database Design 작업 지시서

## 1. 목적

`docs/domain/`에서 정의한 도메인 모델·데이터 모델과 `docs/features/`에서 설계한 기능(EBR / ABR / IA / FD)을 기반으로 **Database Table, Column, Key, Constraint, Index**를 설계한다.

특히 이후 기능(UI 화면, REST API)이 사용할 다음 사항을 Database 수준에서 명확히 정의한다.

* 어떤 데이터를 어떤 구조로 저장하는가
* 어떤 값은 반드시 있어야 하고(NOT NULL), 어떤 값은 유일해야 하는가(UNIQUE)
* 어떤 값의 범위와 형식이 허용되는가(CHECK)
* Table 사이의 참조는 어떻게 보장되는가(FOREIGN KEY)
* 화면 목록, 검색, 정렬, Paging, API 조회가 효율적으로 동작하는가(INDEX)
* Constraint 위반이 어떤 오류로 사용자와 API에 전달되는가

이 문서는 **특정 Database 제품에 종속되지 않는 용어와 기술**만 사용한다.
제품별 문법과 타입으로의 변환은 Architecture에서 확정된 Database에 맞추어 개발 단계(FD, Migration)에서 수행한다.

---

## 2. 전체 흐름에서의 위치

```text
Requirements
    ↓
Domain & Data Model        ← 입력 (docs/domain/)
    ↓
Security & Compliance      ← 입력 (docs/security/)
    ↓
System Architecture        ← 입력 (docs/architecture/)
    ↓
Functional Specification   ← 입력 (docs/features/)
    ↓
Security Architecture      ← 입력 (docs/architecture/security/): 데이터 보호 구현 결정
    ↓
Database Design            ← 현재 단계
    ↓
개발 (IA: Persistence Model / Query, FD: Migration)
```

기능 설계가 끝난 뒤에 수행하므로, UI·API가 데이터를 읽고 쓰는 방식은 **기능 설계 문서(ABR의 Port, IA의 Controller·Gateway)** 에서 가져오고, Use Case·Scenario·Requirements로 보완한다.

Database 설계 중 기능 설계의 누락이나 모순을 발견하면 `docs/features/`를 임의로 수정하지 않고 `open-questions.md`에 기록한다. (6.1절)

---

## 3. 작업 전 확인할 문서

```text
GLOSSARY.md
docs/domain/
    domain-model.md          # Entity, 속성, 관계
    aggregates.md            # Aggregate 경계, Root
    value-objects.md         # Value Object 구조와 제약
    business-rules.md        # 불변 조건, 유일성, 범위 규칙
    state-transition.md      # 상태 값과 전이
docs/features/
    ebr/{domain}.md          # Rules, States → Constraint 후보, 오류 코드
    abr/{domain}.md          # Ports Required(Repository Method), Transaction Boundary, Failure
    ia/{domain}.md           # Controller(API·화면 입력, 목록 조건), Gateway(Data Mapping), Error Mapping
    fd/{platform}.md         # Persistence의 Required Capabilities, Constraints
    dependencies.md          # Port 목록 (Port ↔ Gateway ↔ FD)
    feature-traceability.md  # Requirement ↔ Feature
docs/use-cases/               # 조회·변경 대상, 동시성 상황 (기능 설계 보완)
docs/scenarios/               # 화면 목록, 검색 조건, 정렬, Paging (기능 설계 보완)
docs/requirements/
    functional-requirements.md
    non-functional-requirements.md   # 데이터량, 응답 시간, 보존 기간
docs/security/                # 민감정보, 암호화, Tenant 격리, 감사, 파기 정책
docs/architecture/            # Database 종류(관계형 여부), Multi-Tenant 방식, ID 전략
docs/architecture/security/
    data-protection-design.md    # 저장 암호화 대상·계층, Masking, 검색용 Hash, 키 관리
    identity-access-design.md    # Tenant 격리 구현 방식
    monitoring-design.md         # 감사 기록 저장 방식
    security-controls.md         # Database 관련 통제 (CTRL-DATA 등)
```

* 도메인 문서에 없는 데이터를 임의로 추가하지 않는다. 필요한 경우 `open-questions.md`에 기록한다.
* Architecture에서 확정된 Database가 관계형이 아니라면 이 지침서의 적용 범위를 `open-questions.md`에 기록하고 확인한다.

---

## 4. Deliverables (결과물)

`docs/database/` 폴더 하위에 다음 문서를 작성한다.

```text
docs/database/
├── README.md                 # 설계 개요, 명명 규칙, 공통 Column, 논리 데이터 타입
├── erd.md                    # 전체 / Domain별 ERD (Mermaid)
├── tables/
│   └── {domain}.md           # Domain별 Table 정의 (Column, Constraint, Index)
├── constraints.md            # 전체 Constraint 목록과 위반 시 오류 코드
├── access-patterns.md        # UI / API 조회 패턴과 지원 Index
├── data-classification.md    # 민감정보 분류, 보호 방식, 보존·파기
├── traceability.md           # Domain ↔ Table, Rule ↔ Constraint, Access Pattern ↔ Index
└── open-questions.md
```

---

## 5. 핵심 원칙

| 원칙 | 설명 |
|---|---|
| Domain 기준 | Table 구조는 Aggregate와 Entity를 기준으로 도출한다. 화면 구조에 맞추어 Table을 만들지 않는다. |
| 마지막 방어선 | 절대 깨지면 안 되는 규칙(유일성, 참조 무결성, 필수값, 단순 범위)은 Application 검증과 별개로 Database Constraint로도 보장한다. |
| 단일 출처 | 길이, 필수 여부, 허용 값은 Domain 규칙에서 출발하여 DB Constraint, API 검증, UI 입력 검증이 **같은 값**을 사용하도록 기록한다. |
| 접근 패턴 기반 Index | Index는 Use Case와 Scenario의 실제 조회 패턴을 근거로 설계한다. 근거 없는 Index를 만들지 않는다. |
| 제품 중립 | 표준 관계형 개념과 논리 데이터 타입만 사용한다. 제품 고유 타입·문법·기능은 사용하지 않는다. |
| 정규화 기본 | 제3정규형을 기본으로 하고, 비정규화는 성능 요구사항 등 근거를 기록한 경우에만 허용한다. |
| 로직 배제 | 비즈니스 로직을 Trigger, Stored Procedure에 두지 않는다. 로직은 EBR / ABR에 둔다. |

---

## 6. Domain → Table 변환 규칙

| Domain 요소 | Table 설계 |
|---|---|
| Aggregate Root | 독립 Table. Aggregate의 식별자가 Primary Key가 된다. |
| Aggregate 내부 Entity | Root를 참조하는 하위 Table. FK의 삭제 동작은 `CASCADE`를 기본으로 한다. |
| 단일 Value Object | 소유 Table의 Column들로 펼친다. (예: `address_city`, `address_zip`) |
| Value Object 컬렉션 | 별도 하위 Table. 소유 Entity를 FK로 참조한다. |
| 상태 / 열거 값 | 코드 Column + CHECK(허용 값 목록), 또는 코드 Table + FK. 값이 자주 바뀌거나 표시명·정렬 등 속성이 있으면 코드 Table을 사용한다. |
| 다른 Aggregate 참조 | 식별자 Column + FK. 삭제 동작은 `RESTRICT`를 기본으로 한다. |
| N:M 관계 | 연결 Table. 양쪽 FK의 조합을 Primary Key 또는 UNIQUE로 둔다. |
| Domain Event 저장 | Architecture에서 Event 저장(Outbox 등)을 결정한 경우에만 Table로 설계한다. |

Aggregate 경계를 넘는 하나의 Transaction이 필요해 보이면 Table 설계로 해결하지 말고 `open-questions.md`에 기록한다.

### 6.1 기능 설계에서 가져올 정보

| 기능 설계 항목 | Database 설계에 반영 |
|---|---|
| EBR `Rules`, `States` | NOT NULL, UNIQUE, CHECK, 허용 상태 값 (11절) |
| EBR / ABR `Failure` | Constraint 위반 시 오류 코드 (11.5절) |
| ABR `Ports Required`의 Repository / Gateway Method | 단건 조회·목록·존재 확인 Access Pattern (12.1절) |
| ABR `Transaction Boundary` | 한 Transaction에서 함께 변경되는 Table 범위, 동시성 제어 (11.6절) |
| IA Controller의 입력 형식 (필수값, 길이, 형식) | 입력 검증 값 공유 (12.5절) |
| IA Controller의 목록 조건 (필터, 정렬, Paging) | 목록 Access Pattern, Index, Paging 방식 (12.2~12.3절) |
| IA Gateway `Data Mapping` | Column 구성, Persistence Model과의 대응 |
| IA `Error Mapping` | 오류 코드 이름 일치 확인 |
| FD Persistence `Required Capabilities`, `Constraints` | 유일성·Transaction·보존 요구, 제품 의존 항목 |

* 기능 설계의 Port Method 하나하나가 어떤 Table, Constraint, Index로 지원되는지 `traceability.md`에 기록한다.
* 기능 설계에 없는 조회 패턴을 Database 설계에서 새로 만들지 않는다. Use Case·Scenario에는 있으나 기능 설계에 없는 패턴은 `open-questions.md`에 기록한다.

---

## 7. 명명 규칙

| 대상 | 규칙 | 예 |
|---|---|---|
| Table | snake_case, 단수형 명사 | `device`, `scan_session` |
| Column | snake_case | `serial_number`, `created_at` |
| Primary Key | `pk_{table}` | `pk_device` |
| Foreign Key | `fk_{table}_{참조 table}` | `fk_scan_session_device` |
| Unique | `uq_{table}_{column들}` | `uq_device_tenant_serial` |
| Check | `ck_{table}_{규칙}` | `ck_device_name_length` |
| Index | `ix_{table}_{column들}` | `ix_device_tenant_status` |

* 이름은 `GLOSSARY.md`와 `docs/domain/`의 용어를 영어 snake_case로 변환하여 사용한다.
* Database 예약어를 Table / Column 이름으로 사용하지 않는다. (예: `user`, `order`, `group`, `key`, `value`)
* 이식성을 위해 모든 이름은 **30자 이내**로 한다.
* Boolean Column은 `is_`, `has_`로 시작한다. 시각은 `_at`, 날짜는 `_on`으로 끝낸다.

---

## 8. 논리 데이터 타입

제품 고유 타입 대신 다음 **논리 데이터 타입**으로 정의한다.

| 논리 타입 | 용도 | 규칙 |
|---|---|---|
| `IDENTIFIER` | 식별자 | 생성 방식(무작위 고유값 / 순차값)은 Architecture의 ID 전략을 따른다. |
| `STRING(n)` | 길이 제한 문자열 | `n`은 Domain 규칙의 최대 길이. 문자 수 기준으로 정의한다. |
| `TEXT` | 긴 문자열 | 검색·정렬·UNIQUE 대상으로 사용하지 않는다. |
| `INTEGER` / `BIGINTEGER` | 정수 | 범위가 32bit를 넘을 수 있으면 `BIGINTEGER`. |
| `DECIMAL(p,s)` | 정확한 수치 (금액, 측정값) | 정밀도가 중요한 값에 실수형을 사용하지 않는다. |
| `FLOAT` | 근사 수치 | 오차를 허용하는 값에만 사용한다. |
| `BOOLEAN` | 참/거짓 | NOT NULL과 DEFAULT를 함께 정의한다. |
| `DATE` | 날짜 | |
| `TIMESTAMP` | 시각 | **UTC로 저장**한다. 표시용 Time Zone 변환은 IA / UI에서 한다. |
| `CODE(n)` | 상태·열거 코드 | CHECK 또는 코드 Table로 허용 값을 제한한다. |
| `BINARY` | 이진 데이터 | 큰 파일은 저장소에 두고 위치(참조)만 저장하는 것을 기본으로 한다. |
| `DOCUMENT` | 반구조 데이터 | 검색·Constraint가 필요 없는 부가 데이터에만, 근거를 기록하고 사용한다. |

---

## 9. 공통 Column

모든 Aggregate Root Table에 다음 Column을 기본으로 둔다. 하위 Table은 필요한 것만 둔다.

| Column | 논리 타입 | 설명 |
|---|---|---|
| `id` | `IDENTIFIER` | Primary Key (내부 식별자) |
| `public_id` | `IDENTIFIER` | 외부(URL, API)에 노출하는 식별자. 순차 ID를 외부에 노출하지 않는 경우 사용 (10.2절) |
| `tenant_id` | `IDENTIFIER` | Multi-Tenant인 경우 (12.3절) |
| `created_at` / `updated_at` | `TIMESTAMP` | 생성 / 수정 시각 (UTC) |
| `created_by` / `updated_by` | `IDENTIFIER` | 감사 정책이 요구하는 경우 |
| `version` | `INTEGER` | 낙관적 잠금(Optimistic Lock) 버전 (11.6절) |
| `deleted_at` | `TIMESTAMP` | 논리 삭제(Soft Delete)를 사용하는 경우 |

공통 Column의 사용 여부와 정책은 `README.md`에 한 번 정의하고, Table마다 예외만 기록한다.

---

## 10. Key 설계

### 10.1 Primary Key

* 모든 Table은 Primary Key를 가진다.
* 대리 키(Surrogate Key, `id`)를 기본으로 한다. 업무 값(Serial Number, Email 등)을 Primary Key로 사용하지 않는다. 업무 값은 변경될 수 있기 때문이다.
* Primary Key 값은 생성 후 변경하지 않는다.

### 10.2 외부 노출 식별자

* REST API URL과 UI에 노출되는 식별자는 **추측할 수 없는 값**을 사용한다.
* 내부 `id`가 순차값이면 별도의 `public_id`를 두고 UNIQUE로 보장한다.
* `public_id`로 조회하는 접근 패턴은 반드시 Index(UNIQUE)로 지원한다.

### 10.3 Foreign Key

* 다른 Table을 참조하는 모든 Column에 FK를 정의한다. (Architecture에서 Database 분리 등으로 FK를 둘 수 없다고 결정한 경우는 예외로 기록한다.)
* 삭제·수정 동작을 반드시 명시한다.

| 동작 | 사용 기준 |
|---|---|
| `RESTRICT` / `NO ACTION` | 기본값. 다른 Aggregate 참조, 참조되는 데이터가 남아 있으면 삭제할 수 없어야 하는 경우 |
| `CASCADE` | 같은 Aggregate 내부 하위 Table (Root와 생명주기가 같은 경우) |
| `SET NULL` | 참조가 선택 사항이고, 참조 대상이 삭제되어도 데이터가 의미를 유지하는 경우 |

* 수정 동작(`ON UPDATE`)은 Primary Key를 변경하지 않으므로 `RESTRICT`를 기본으로 한다.
* FK Column에는 Index를 둔다. (참조 무결성 검사와 조인 성능)

---

## 11. Constraint 설계

Constraint는 `docs/domain/business-rules.md`의 규칙과 Use Case의 요구에서 도출하고, **모든 Constraint에 출처(Rule ID)와 위반 시 오류 코드**를 기록한다.

### 11.1 NOT NULL

* Domain에서 필수인 속성, API·UI에서 필수 입력인 값은 NOT NULL로 정의한다.
* NULL을 허용하는 Column은 NULL의 의미를 설명에 적는다. (예: "`last_scanned_at` NULL = 아직 스캔하지 않음")
* 빈 문자열과 NULL을 같은 의미로 혼용하지 않는다. 문자열 필수값은 NOT NULL + 최소 길이 CHECK로 정의한다.

### 11.2 UNIQUE

* Domain의 유일성 규칙을 UNIQUE로 정의한다. 범위가 있는 유일성은 **복합 UNIQUE**로 정의한다.

```text
규칙: Device Serial Number는 Tenant 내에서 유일하다.
→ uq_device_tenant_serial UNIQUE (tenant_id, serial_number)
```

* 대소문자·공백을 무시하는 유일성이 필요하면, 제품의 정렬 규칙(Collation)에 의존하지 말고 **정규화된 값을 별도 Column**에 저장하여 UNIQUE를 건다. (예: `email_normalized`)
* 논리 삭제와 유일성이 충돌하는 경우(삭제된 행과 같은 값으로 재등록), 조건부 UNIQUE는 제품마다 지원이 다르므로 다음 중 하나를 선택하고 기록한다.
  1. 삭제 데이터를 별도 보관 Table로 이동한다.
  2. 재등록을 허용하지 않는다. (업무 규칙으로 확정)
  3. 확정된 Database가 지원하는 경우에만 조건부 UNIQUE를 사용하고, 제품 의존 항목으로 표시한다.

### 11.3 CHECK

다음과 같이 **단순하고 변하지 않는 규칙**을 CHECK로 정의한다.

| 유형 | 예 |
|---|---|
| 범위 | `rssi BETWEEN -120 AND 0` |
| 길이 | `CHAR_LENGTH(name) BETWEEN 1 AND 50` (표준 함수 사용) |
| 허용 값 | `status IN ('PENDING', 'ACTIVE', 'RETIRED')` |
| Column 간 관계 | `started_at <= ended_at` |
| 조건부 필수 | `status <> 'RETIRED' OR retired_at IS NOT NULL` |

* 다른 행·다른 Table을 조회해야 하는 규칙, 자주 바뀌는 규칙, 계산이 복잡한 규칙은 CHECK로 만들지 않는다. EBR이 보장하고 `constraints.md`에 "Application 보장"으로 기록한다.
* 상태 전이 규칙(어떤 상태에서 어떤 상태로 바뀔 수 있는지)은 CHECK로 표현할 수 없으므로 EBR이 보장한다. CHECK는 **허용되는 상태 값**만 제한한다.

### 11.4 DEFAULT

* DEFAULT는 Domain의 초기값과 일치할 때만 정의한다. (예: `status` DEFAULT `'PENDING'`)
* 시각·식별자 DEFAULT는 Application(ABR의 `Clock`, `IdGenerator`)이 값을 넣는 것을 원칙으로 하고, DB DEFAULT는 누락 방지용 보조 수단으로만 사용한다.

### 11.5 Constraint 위반 → 오류 코드

모든 UNIQUE, FK, CHECK Constraint에 **위반 시 오류 코드**를 정의한다.
이 표는 IA의 Gateway가 Database 오류를 Application Error로 변환하고, API 응답과 UI 메시지로 이어지는 기준이 된다.

| Constraint | 위반 상황 | 오류 코드 | 출처 |
|---|---|---|---|
| `uq_device_tenant_serial` | 같은 Tenant에 같은 Serial Number 등록 | `DEVICE_ALREADY_EXISTS` | BR-DEVICE-001 |
| `fk_scan_session_device` (삭제) | Scan Session이 남은 Device 삭제 | `DEVICE_IN_USE` | BR-DEVICE-004 |
| `ck_device_name_length` | 이름 길이 위반 | `INVALID_DEVICE_NAME` | BR-DEVICE-002 |

* 오류 코드 이름은 `docs/features/`의 EBR / ABR `Failure`, IA `Error Mapping`과 동일하게 사용한다. 기능 설계에 없는 오류 코드가 필요하면 `open-questions.md`에 기록한다.
* Constraint 위반은 정상 흐름이 아니라 **마지막 방어선**이다. 같은 규칙이 EBR / ABR에서 먼저 검증되도록 기능 설계에 정의되어 있는지 확인하고, 없으면 `open-questions.md`에 기록한다.

### 11.6 동시성 (Optimistic Lock)

* 여러 사용자가 같은 데이터를 동시에 수정할 수 있는 Use Case가 있으면 `version` Column을 둔다.
* 수정 시 `version`이 일치할 때만 갱신하고, 불일치는 `CONCURRENT_MODIFICATION` 오류로 정의한다.
* REST API의 조건부 요청(ETag / If-Match)과 UI의 "다른 사용자가 수정함" 처리가 이 Column을 사용한다는 것을 `access-patterns.md`에 기록한다.

---

## 12. UI / REST API 지원 설계

### 12.1 접근 패턴(Access Pattern) 도출

기능 설계에서 화면과 API가 데이터를 읽고 쓰는 방식을 `access-patterns.md`에 정리한다.

1. ABR의 `Ports Required`에 있는 Repository / Gateway Method마다 Access Pattern을 하나 이상 정의한다.
2. IA Controller(목록 API, 목록 화면)의 필터, 정렬, Paging 조건을 해당 Access Pattern에 반영한다.
3. Use Case·Scenario로 조건, 정렬, 데이터량을 보완한다.

| ID | 출처 (Feature / Port Method) | 유형 | 조건 | 정렬 | Paging | 예상 건수 / 빈도 |
|---|---|---|---|---|---|---|
| AP-DEVICE-001 | IA-DEVICE-003 목록 API / `DeviceRepository.findByTenant` | 목록 | `tenant_id`, `status` | `created_at DESC` | Cursor | Tenant당 1만 건 / 높음 |
| AP-DEVICE-002 | IA-DEVICE-004 상세 API / `DeviceRepository.findByPublicId` | 단건 | `public_id` | - | - | 높음 |
| AP-DEVICE-003 | ABR-DEVICE-001 / `DeviceRepository.existsBySerialNumber` | 중복 확인 | `tenant_id`, `serial_number` | - | - | 중간 |

* 유형: 단건 조회, 목록, 검색, 집계, 중복 확인, 생성, 수정, 삭제
* 예상 건수와 빈도는 Non-Functional Requirements에서 가져온다. 없으면 `open-questions.md`에 기록한다.
* 모든 Port Method가 Access Pattern에 매핑되어야 한다.

### 12.2 Index 설계

* 모든 Index는 하나 이상의 Access Pattern ID를 근거로 가진다.
* 복합 Index의 Column 순서: **같음(=) 조건 → 범위 조건 → 정렬 Column**
* Multi-Tenant이면 Tenant 범위 조회 Index의 첫 Column은 `tenant_id`로 한다.
* UNIQUE Constraint는 Index를 겸하므로 같은 Column 조합으로 중복 Index를 만들지 않는다.
* 쓰기 비용을 고려하여, 접근 패턴이 없는 Column에 Index를 만들지 않는다.

### 12.3 목록과 Paging

* 목록 API와 화면의 Paging 방식을 Access Pattern마다 정한다.

| 방식 | 사용 기준 | Database 요구 |
|---|---|---|
| Offset (page, size) | 데이터가 적고, 특정 페이지 번호 이동이 필요한 화면 | 정렬 Column Index |
| Cursor (Keyset) | 데이터가 많거나 무한 Scroll, API 목록 | **유일하고 변하지 않는 정렬 키** (예: `(created_at, id)`)와 그 순서의 Index |

* 정렬 결과가 매번 같도록, 정렬 키가 유일하지 않으면 `id`를 마지막 정렬 Column으로 추가한다.

### 12.4 검색

* 앞부분 일치 검색은 Index로 지원할 수 있도록 정규화된 Column을 둔다.
* 부분 일치, 형태소 검색 등 전문 검색(Full-text)이 필요하면 제품 기능에 의존하므로 `open-questions.md`에 기록하고 Architecture에서 결정하게 한다.

### 12.5 입력 검증 값의 공유

IA Controller의 입력 형식(필수값, 길이, 형식)과 EBR Rules를 기준으로 다음 값을 Table 정의에 기록한다. IA(API 검증), UI(Form 검증), DB Constraint가 **같은 값**을 사용해야 하며, 기능 설계와 값이 다르면 `open-questions.md`에 기록한다.

* 최대 / 최소 길이, 필수 여부
* 허용 값 목록(코드)과 표시 순서
* 숫자 범위, 소수 자릿수
* 형식 규칙 (예: Serial Number 형식)

### 12.6 논리 삭제 (Soft Delete)

* 논리 삭제를 사용하는 Table은 목록·검색 Access Pattern에서 삭제 데이터를 제외하는 조건을 명시하고, 해당 조건을 Index 설계에 반영한다.
* 논리 삭제 데이터의 최종 파기 시점은 13절의 보존 정책을 따른다.

---

## 13. 보안과 데이터 수명주기

`docs/security/`의 정책과 `docs/architecture/security/`의 구현 결정(`data-protection-design.md`, `identity-access-design.md`, `monitoring-design.md`)을 `data-classification.md`에 반영한다. 보안 아키텍처에서 정한 암호화 대상·계층, Masking, 검색용 Hash 방식을 Table 설계에 그대로 따른다.

### 13.1 데이터 분류

| 등급 | 예 | 저장 규칙 |
|---|---|---|
| 비밀(Secret) | 비밀번호, API Key | 원문 저장 금지. 비밀번호는 단방향 Hash, Key는 Secret 저장소 사용 |
| 개인정보 | 이름, Email, 위치 | 보안 정책에 따라 암호화 / Masking, 접근 제한 |
| 내부 | 설정, 통계 | 일반 저장 |

* 민감 Column은 Table 정의에 등급을 표시한다.
* 암호화한 Column은 검색·정렬·UNIQUE에 사용할 수 없으므로, 필요하면 검색용 Hash Column을 별도로 설계한다.

### 13.2 Tenant 격리

* Multi-Tenant이면 Tenant 소유 데이터의 모든 Table에 `tenant_id`를 두고 NOT NULL + FK로 정의한다.
* Tenant 범위 UNIQUE는 `tenant_id`를 포함한 복합 UNIQUE로 정의한다.

### 13.3 감사(Audit)

* 감사 정책이 요구하는 Table은 변경 이력 Table 또는 `created_by` / `updated_by`를 설계한다.
* 감사 이력 Table은 수정·삭제하지 않는(Append-only) 구조로 정의한다.

### 13.4 보존과 파기

* Table마다 보존 기간, 파기 방식(물리 삭제 / 익명화 / Archive), 파기 기준 Column을 정의한다.
* 파기 처리를 위한 Access Pattern(예: `deleted_at < 기준일`)과 Index를 설계한다.

---

## 14. Schema 변경 고려사항

이 단계에서는 설계만 하고, 실제 변경은 개발 단계(FD)의 Migration으로 수행한다. 설계 시 다음을 고려한다.

* 모든 Schema 변경은 Migration으로만 적용된다는 전제로 설계한다.
* 운영 중 Constraint 추가는 기존 데이터가 위반할 수 있으므로, 단계적 적용 순서(NULL 허용 Column 추가 → 데이터 채움 → Constraint 적용)를 기록한다.
* Constraint, Index 이름은 Migration에서 참조하므로 7절의 명명 규칙을 반드시 지킨다.

---

## 15. Table 정의 작성 형식

`tables/{domain}.md`에 Table마다 다음 형식으로 작성한다.

```markdown
## {table}

### 개요
- 설명:
- Domain 출처: (Aggregate / Entity / Value Object)
- 보존 정책:

### Columns
| Column | 논리 타입 | NULL | DEFAULT | 보안 등급 | 설명 | 출처 Rule |
|---|---|---|---|---|---|---|

### Keys / Constraints
| 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|

### Foreign Keys
| 이름 | Column | 참조 | ON DELETE | ON UPDATE |
|---|---|---|---|---|

### Indexes
| 이름 | Column (순서) | UNIQUE | Access Pattern |
|---|---|---|---|

### 입력 검증 값 (API / UI 공유)
| Column | 필수 | 길이 / 범위 | 형식 / 허용 값 |
|---|---|---|---|
```

---

## 16. 작성 예제

## device

### 개요
- 설명: Tenant에 등록된 측정 Device
- Domain 출처: Device Aggregate Root
- 보존 정책: 논리 삭제 후 1년 경과 시 물리 삭제

### Columns
| Column | 논리 타입 | NULL | DEFAULT | 보안 등급 | 설명 | 출처 Rule |
|---|---|---|---|---|---|---|
| `id` | IDENTIFIER | N | | 내부 | 내부 식별자 | |
| `public_id` | IDENTIFIER | N | | 내부 | API·URL 노출 식별자 | |
| `tenant_id` | IDENTIFIER | N | | 내부 | 소유 Tenant | |
| `serial_number` | STRING(32) | N | | 내부 | 제조 Serial Number | BR-DEVICE-001 |
| `name` | STRING(50) | N | | 내부 | 표시 이름 | BR-DEVICE-002 |
| `status` | CODE(16) | N | `'PENDING'` | 내부 | 상태 | BR-DEVICE-003 |
| `version` | INTEGER | N | `0` | 내부 | 낙관적 잠금 | |
| `created_at` | TIMESTAMP | N | | 내부 | 생성 시각 (UTC) | |
| `updated_at` | TIMESTAMP | N | | 내부 | 수정 시각 (UTC) | |
| `deleted_at` | TIMESTAMP | Y | | 내부 | NULL = 사용 중 | |

### Keys / Constraints
| 이름 | 종류 | Column | 규칙 | 위반 시 오류 코드 | 출처 Rule |
|---|---|---|---|---|---|
| `pk_device` | PRIMARY KEY | `id` | | | |
| `uq_device_public_id` | UNIQUE | `public_id` | | | |
| `uq_device_tenant_serial` | UNIQUE | `tenant_id`, `serial_number` | Tenant 내 유일 | `DEVICE_ALREADY_EXISTS` | BR-DEVICE-001 |
| `ck_device_name_length` | CHECK | `name` | 길이 1~50 | `INVALID_DEVICE_NAME` | BR-DEVICE-002 |
| `ck_device_status` | CHECK | `status` | `PENDING`, `ACTIVE`, `RETIRED` | `INVALID_DEVICE_STATUS` | BR-DEVICE-003 |

### Foreign Keys
| 이름 | Column | 참조 | ON DELETE | ON UPDATE |
|---|---|---|---|---|
| `fk_device_tenant` | `tenant_id` | `tenant.id` | RESTRICT | RESTRICT |

### Indexes
| 이름 | Column (순서) | UNIQUE | Access Pattern |
|---|---|---|---|
| `uq_device_public_id` | `public_id` | Y | AP-DEVICE-002 |
| `uq_device_tenant_serial` | `tenant_id`, `serial_number` | Y | AP-DEVICE-003 |
| `ix_device_tenant_status` | `tenant_id`, `status`, `created_at`, `id` | N | AP-DEVICE-001 |

### 입력 검증 값 (API / UI 공유)
| Column | 필수 | 길이 / 범위 | 형식 / 허용 값 |
|---|---|---|---|
| `serial_number` | Y | 1~32 | 영문 대문자, 숫자, `-` |
| `name` | Y | 1~50 | |
| `status` | N (생성 시) | | `PENDING`, `ACTIVE`, `RETIRED` |

---

## 17. ERD 작성

`erd.md`에 Mermaid `erDiagram`으로 작성한다. 전체 ERD와 Domain별 ERD를 함께 둔다.

```mermaid
erDiagram
    tenant ||--o{ device : owns
    device ||--o{ scan_session : "measured by"
    scan_session ||--|{ scan_result : contains

    device {
        IDENTIFIER id PK
        IDENTIFIER public_id UK
        IDENTIFIER tenant_id FK
        STRING serial_number
        STRING name
        CODE status
    }
```

* 관계선의 다중성(1:1, 1:N, N:M)과 필수 여부를 Domain 모델과 일치시킨다.

---

## 18. Traceability

`traceability.md`에 다음을 작성한다.

| Domain 요소 | Table | Business Rule / EBR | Constraint | Port Method / IA | Access Pattern | Index |
|---|---|---|---|---|---|---|
| Device (Aggregate Root) | `device` | BR-DEVICE-001 / EBR-DEVICE-001 | `uq_device_tenant_serial` | `DeviceRepository.existsBySerialNumber` / ABR-DEVICE-001 | AP-DEVICE-003 | `uq_device_tenant_serial` |

* 모든 Aggregate / Entity가 Table에 매핑되어야 한다.
* 모든 Port Method와 IA Gateway가 Table, Access Pattern에 매핑되어야 한다.
* 모든 유일성·참조·범위 규칙이 Constraint 또는 "Application 보장"으로 매핑되어야 한다.
* 모든 Index가 Access Pattern과 연결되어야 한다.

---

## 19. 작성 절차

1. 입력 문서를 읽고 Aggregate, Entity, Value Object, Business Rule 목록을 정리한다.
2. 기능 설계에서 6.1절의 정보(EBR Rules, ABR Port Method·Transaction, IA 입력 형식·목록 조건·Error Mapping, FD Persistence 요구)를 정리한다.
3. `README.md`에 명명 규칙, 공통 Column, 논리 데이터 타입, ID 전략을 정의한다.
4. 6절 규칙으로 Table과 관계를 도출하고 `erd.md`를 작성한다.
5. Table별 Column과 논리 타입, NULL 여부를 정의한다.
6. Key와 Constraint를 정의하고, 위반 시 오류 코드를 `constraints.md`에 정리한다.
7. Port Method와 IA 목록 조건에서 Access Pattern을 도출하고 Index를 설계한다.
8. 보안 정책을 반영하여 `data-classification.md`를 작성한다.
9. `traceability.md`로 누락을 검토하고 `open-questions.md`를 정리한다.

---

## 20. 금지 사항

* 특정 Database 제품의 타입, 문법, 함수, 기능을 사용하지 않는다. (필요하면 제품 의존 항목으로 표시하고 근거를 기록한다.)
* 비즈니스 로직을 Trigger, Stored Procedure, View에 넣지 않는다.
* 업무 값(Serial Number, Email 등)을 Primary Key로 사용하지 않는다.
* 순차 내부 식별자를 API·UI에 노출하지 않는다.
* 비밀번호, Secret을 원문 또는 복호화 가능한 형태로 저장하도록 설계하지 않는다.
* 근거(Access Pattern) 없는 Index, 출처(Rule) 없는 Constraint를 만들지 않는다.
* 위반 시 오류 코드가 없는 UNIQUE / FK / CHECK를 만들지 않는다.
* 화면 하나를 위해 Table 구조를 바꾸지 않는다. 화면 요구는 Index, 조회 설계로 해결한다.

---

## 21. 완료 조건 Checklist

* [ ] `docs/database/` 하위에 Deliverables 문서가 모두 작성되어 있다.
* [ ] 모든 Aggregate / Entity가 Table에 매핑되어 있고 ERD가 Domain 모델과 일치한다.
* [ ] 모든 Table에 Primary Key가 있고, 모든 참조 Column에 FK와 삭제 동작이 정의되어 있다.
* [ ] Domain의 유일성·필수·범위 규칙이 Constraint 또는 "Application 보장"으로 매핑되어 있다.
* [ ] 모든 UNIQUE / FK / CHECK에 위반 시 오류 코드가 정의되어 있다.
* [ ] 기능 설계의 모든 Port Method와 IA 목록 조건이 Access Pattern에 매핑되어 있고, 모든 Index가 Access Pattern과 연결되어 있다.
* [ ] Constraint 오류 코드와 입력 검증 값이 기능 설계(EBR Failure, IA Error Mapping, IA 입력 형식)와 일치한다.
* [ ] 목록 Access Pattern마다 Paging 방식과 정렬 키가 정의되어 있다.
* [ ] API·UI가 공유할 입력 검증 값이 Table 정의에 기록되어 있다.
* [ ] 민감정보 분류, Tenant 격리, 감사, 보존·파기 정책이 반영되어 있다.
* [ ] 제품 고유 타입·문법이 사용되지 않았다.
* [ ] 결정되지 않은 사항이 `open-questions.md`에 기록되어 있다.
