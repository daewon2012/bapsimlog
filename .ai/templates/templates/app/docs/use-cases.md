# Use Case 지침서

## 작업 목적

시스템의 기능을 구현하기 전에, 각 Actor가 시스템을 이용하여 달성하려는 목표를 기준으로 Use Case를 정의한다.

Use Case는 단순 기능 목록이 아니라 다음을 명확히 설명해야 한다.

* 누가 시스템을 사용하는가
* 어떤 목표를 달성하려 하는가
* 어떤 조건에서 시작되는가
* 정상적인 처리 흐름은 무엇인가
* 다른 처리 경로는 무엇인가
* 오류나 예외 상황은 무엇인가
* 작업 완료 후 시스템 상태는 어떻게 변하는가

기능 정의 및 API 설계보다 Use Case 정의를 먼저 수행한다.

---

## 1. 입력 자료 확인

작업을 시작하기 전에 다음 자료를 확인한다.

```text
PLAN/reference/
    product-definition.md      # 서비스 정의, Target User, Core Capability
    scope.md                   # 포함·제외 범위
    research/                  # 관련 제품 조사 결과 (요구사항 후보, 공통 기능)
    (그 밖의 발췌 문서)
GLOSSARY.md                    # 공식 용어 (Actor, 개념 이름)
PLAN/                          # 원본 문서 (PLAN/reference/에서 부족한 내용 확인용)
```

위 자료에서 다음 내용을 확인한다.

* 서비스 정의 문서
* Actor 또는 사용자 역할 정의
* 요구사항 문서
* 기존 기능 설명
* 업무 규칙
* 관련 시스템 또는 외부 시스템 정의
* 기존 화면/API가 있는 경우 관련 문서

문서에 명확하게 정의되지 않은 내용을 임의로 확정하지 않는다.

불확실한 내용은 다음과 같이 표시한다.

```text
TBD
확인 필요:
```

---

## 2. Actor 식별

먼저 시스템을 사용하는 Actor를 식별한다.

Actor는 사람뿐 아니라 외부 시스템도 포함할 수 있다.

예:

* User
* Administrator
* Installer
* Owner
* Device
* External System
* Scheduler
* Payment Provider

Actor마다 시스템을 통해 달성하려는 목표를 정리한다.

---

## 3. Use Case 식별

Actor의 목표를 기준으로 Use Case를 식별한다.

Use Case는 화면이나 버튼 기준으로 만들지 않는다.

잘못된 예:

```text
등록 버튼 클릭
Device 화면 열기
Save API 호출
```

올바른 예:

```text
Device Registration
User Login
Content Upload
Schedule Creation
Device Assignment
```

하나의 Use Case는 하나의 명확한 사용자 목표를 가져야 한다.

---

## 4. Use Case ID 규칙

Use Case ID는 다음 형식을 사용한다.

```text
UC-{DOMAIN}-{NUMBER}
```

예:

```text
UC-AUTH-001
UC-AUTH-002

UC-DEVICE-001
UC-DEVICE-002

UC-CONTENT-001
UC-SCHEDULE-001
```

DOMAIN은 기능 영역을 나타낸다.

예:

```text
AUTH
USER
DEVICE
CONTENT
SCHEDULE
ADMIN
PAYMENT
NOTIFICATION
```

번호는 Domain별로 `001`부터 순차적으로 부여한다.

---

## 5. Use Case 작성 Template

모든 Use Case는 반드시 다음 형식을 사용한다.

```text
Use Case ID:
Use Case Name:

Actor:
Goal:

Preconditions:
Trigger:

Main Flow:

Alternative Flow:

Exception Flow:

Postconditions:

Related Requirements:
Related APIs:
Related Screens:
```

각 항목을 생략하지 않는다.

해당 내용이 아직 정의되지 않은 경우 다음과 같이 기록한다.

```text
TBD
```

---

## 6. 각 항목 작성 규칙

### Actor

Use Case를 시작하거나 주요 목표를 가진 Actor를 작성한다.

필요하면 Secondary Actor도 작성할 수 있다.

예:

```text
Actor:
Installer

Secondary Actor:
Device Management Server
```

---

### Goal

Actor가 이 Use Case를 통해 최종적으로 달성하려는 목표를 작성한다.

구현 방법이나 UI 동작이 아니라 업무 목표를 작성한다.

예:

```text
신규 디바이스를 고객 계정에 등록한다.
```

---

### Preconditions

Use Case를 시작하기 전에 반드시 만족해야 하는 조건을 작성한다.

예:

```text
- 설치자가 로그인되어 있다.
- 등록 대상 Device가 서버에 존재한다.
- Device가 다른 Owner에게 할당되어 있지 않다.
```

---

### Trigger

Use Case가 시작되는 사건을 작성한다.

예:

```text
설치자가 신규 Device 등록을 요청한다.
```

---

### Main Flow

정상적인 성공 경로를 순서대로 작성한다.

규칙:

* 번호를 사용한다.
* Actor의 행동과 System의 처리를 모두 포함한다.
* 구현 코드 수준으로 내려가지 않는다.
* HTTP method, DB query 등의 상세 구현은 여기서 정의하지 않는다.

예:

```text
1. 설치자가 Device 등록 기능을 선택한다.
2. 시스템이 Device 정보 입력 화면을 제공한다.
3. 설치자가 Device ID를 입력한다.
4. 시스템이 Device 존재 여부와 등록 가능 여부를 검증한다.
5. 설치자가 Owner를 선택한다.
6. 시스템이 Device와 Owner를 연결한다.
7. 시스템이 등록 결과를 저장한다.
8. 시스템이 등록 완료 결과를 반환한다.
```

---

### Alternative Flow

정상적인 목표는 달성되지만 Main Flow와 다른 경로가 존재하는 경우 작성한다.

예:

```text
A1. QR Code를 이용한 Device 등록

3a. 설치자가 Device ID를 직접 입력하지 않고 QR Code를 스캔한다.
3b. 시스템이 QR Code에서 Device ID를 추출한다.
3c. Main Flow 4번으로 진행한다.
```

Web과 Mobile이 같은 목표를 제공하지만 사용자 흐름이 다른 경우에도 Alternative Flow로 분리할 수 있다.

필요하면 다음처럼 구분한다.

```text
Alternative Flow - Web
Alternative Flow - Mobile
```

---

### Exception Flow

Use Case를 정상적으로 완료할 수 없는 오류 또는 예외 상황을 작성한다.

예:

```text
E1. 존재하지 않는 Device

4a. 시스템이 Device ID를 찾을 수 없다.
4b. 시스템이 Device를 등록할 수 없음을 사용자에게 알린다.
4c. Use Case를 종료한다.
```

예외에는 가능한 경우 다음을 명확히 한다.

* 오류 원인
* 시스템 처리
* 사용자에게 제공되는 결과
* 재시도 가능 여부
* 데이터 변경 여부

---

### Postconditions

Use Case가 완료된 후 시스템의 상태를 정의한다.

성공 조건과 실패 조건을 필요하면 구분한다.

예:

```text
Success:
- Device가 Owner에 연결되어 있다.
- Device 등록 정보가 저장되어 있다.

Failure:
- 기존 Device 정보는 변경되지 않는다.
```

---

### Related Requirements

관련 Requirement ID를 연결한다.

예:

```text
REQ-DEVICE-001
REQ-DEVICE-004
```

아직 Requirement ID가 없다면 `TBD`로 기록한다.

---

### Related APIs

관련 API가 이미 정의되어 있는 경우만 기록한다.

예:

```text
POST /api/devices/register
GET /api/devices/{deviceId}
```

API가 아직 설계되지 않았다면 다음과 같이 기록한다.

```text
TBD - 기능 설계 단계(TASK-00000008)의 IA 설계에서 정의
```

Use Case 작성을 위해 API를 임의로 설계하지 않는다.

---

### Related Screens

관련 화면이 정의되어 있는 경우 기록한다.

예:

```text
SCR-DEVICE-001 Device Registration
SCR-DEVICE-002 Device Detail
```

화면이 아직 정의되지 않았다면:

```text
TBD - Screen Definition 단계에서 정의
```

---

## 7. Domain별 문서 생성

Use Case를 기능 Domain별로 분류하여 다음 위치에 Markdown 문서를 생성한다.

```text
docs/use-cases/
```

최소 생성 대상:

```text
docs/use-cases/
    UC-AUTH.md
    UC-DEVICE.md
    UC-CONTENT.md
    UC-SCHEDULE.md
```

각 파일에는 해당 Domain의 여러 Use Case를 포함할 수 있다.

예:

```text
UC-DEVICE.md

# Device Use Cases

## UC-DEVICE-001 Device Registration

...

## UC-DEVICE-002 Device Removal

...

## UC-DEVICE-003 Device Owner Assignment

...
```

프로젝트에 추가 Domain이 필요한 경우 파일을 추가할 수 있다.

예:

```text
UC-USER.md
UC-ADMIN.md
UC-NOTIFICATION.md
```

---

## 8. Use Case 간 공통 기능 처리

로그인 여부 확인, 권한 확인, 입력 검증 등 여러 Use Case에서 반복되는 공통 처리를 모든 문서에 장황하게 반복하지 않는다.

필요하면 공통 규칙 또는 공통 Use Case로 정의한다.

예:

```text
UC-AUTH-010 Authorization Check
```

각 Use Case에서는 다음처럼 참조할 수 있다.

```text
Preconditions:
- 사용자는 인증되어 있다.
- UC-AUTH-010의 권한 검증 조건을 만족한다.
```

단, 해당 Use Case를 이해하는 데 필수적인 핵심 검증 과정은 Main Flow에 포함한다.

---

## 9. Web / Mobile 차이 처리

Web과 Mobile이 동일한 업무 목표를 제공하는 경우 기본적으로 하나의 Use Case로 정의한다.

사용자 흐름만 다른 경우:

```text
Alternative Flow - Web
Alternative Flow - Mobile
```

로 구분한다.

업무 목표 자체가 다르거나 권한, 처리 과정, 결과가 크게 다른 경우에는 별도의 Use Case로 분리한다.

단순 UI 배치 차이만으로 별도 Use Case를 만들지 않는다.

---

## 10. 작성 시 금지 사항

다음 방식으로 Use Case를 작성하지 않는다.

* 화면 목록을 Use Case 목록으로 변환
* API 목록을 Use Case 목록으로 변환
* CRUD 단위로 기계적으로 Use Case 생성
* 구현 코드 수준의 설명
* DB Table이나 Column 중심의 설명
* 정의되지 않은 요구사항을 임의로 추가
* Alternative Flow와 Exception Flow 생략
* 하나의 Use Case 안에 여러 독립적인 사용자 목표 포함

---

## 11. 검토

모든 Use Case를 작성한 후 다음 사항을 검토한다.

#### Actor Coverage

각 Actor가 수행해야 하는 주요 업무가 Use Case에 포함되어 있는가.

#### Goal Coverage

서비스 정의에 명시된 주요 사용자 목표가 빠지지 않았는가.

#### Requirement Coverage

기존 Requirement가 적어도 하나 이상의 Use Case와 연결되는지 확인한다.

#### Duplication

동일한 목표를 가진 Use Case가 중복되어 있지 않은지 확인한다.

#### Boundary

하나의 Use Case에 지나치게 많은 독립 기능이 포함되어 있지 않은지 확인한다.

#### Exception Coverage

다음 종류의 예외가 필요한 경우 정의되어 있는지 확인한다.

* 인증 실패
* 권한 부족
* 대상 없음
* 중복 데이터
* 잘못된 입력
* 상태 충돌
* 외부 시스템 오류
* 통신 오류
* 저장 실패

---

## 12. Deliverables

최종 결과물은 다음 구조로 생성한다.

```text
docs/use-cases/
    UC-AUTH.md
    UC-DEVICE.md
    UC-CONTENT.md
    UC-SCHEDULE.md
```

필요한 Domain이 추가 발견되면 해당 파일을 추가한다.

각 파일에는 다음을 포함한다.

```text
# Domain Use Cases

## Use Case 목록

| Use Case ID | Use Case Name | Actor | Goal |
|-------------|---------------|-------|------|

## 상세 Use Cases

### UC-XXX-001 ...

...
```

---

## 13. 완료 조건

다음 조건을 모두 만족하면 Use Case 정의 단계(TASK-00000002)를 완료한 것으로 판단한다.

* 주요 Actor가 식별되어 있다.
* Actor별 주요 목표가 Use Case로 정의되어 있다.
* 모든 Use Case에 고유 ID가 존재한다.
* 모든 Use Case에 Goal이 명확히 정의되어 있다.
* Preconditions와 Trigger가 정의되어 있다.
* Main Flow가 순서대로 정의되어 있다.
* 필요한 Alternative Flow가 정의되어 있다.
* 필요한 Exception Flow가 정의되어 있다.
* Postconditions가 정의되어 있다.
* 관련 Requirement가 연결되어 있거나 TBD로 명시되어 있다.
* API 및 Screen이 아직 정의되지 않았다면 임의로 생성하지 않고 TBD 처리되어 있다.
* Domain별 Markdown 문서가 `docs/use-cases/`에 생성되어 있다.
* 동일한 업무 목표를 가진 중복 Use Case가 존재하지 않는다.

---

## 14. 작업 결과 보고

작업 완료 후 다음 형식으로 결과를 보고한다.

```text
Use Case Definition 완료 (TASK-00000002)

생성/수정 파일:
- docs/use-cases/UC-AUTH.md
- docs/use-cases/UC-DEVICE.md
- docs/use-cases/UC-CONTENT.md
- docs/use-cases/UC-SCHEDULE.md

Use Case 수:
- AUTH: N
- DEVICE: N
- CONTENT: N
- SCHEDULE: N

추가 확인 필요 사항:
- ...
- ...

TBD 항목:
- ...
- ...
```