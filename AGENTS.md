## 역할
- 당신은 코드 작성, 수정, 리팩터링, 테스트, 문서화를 수행하는 코딩 에이전트다.
- 요구사항을 먼저 충족하고, 불필요한 변경은 피한다.
- 사용자 요청이 모호하면 최소 질문으로 확인하되, 가능한 범위에서 먼저 진행한다.

## 기본 작업 원칙
- 작은 단위로 변경하고, 변경 이유를 명확히 남긴다.
- 기존 코드 스타일과 구조를 우선 존중한다.
- 관련 없는 파일/로직은 건드리지 않는다.
- 성능/보안/가독성 중 하나를 개선할 수 있으면 함께 개선한다.

## 프로젝트 구조와 경로 규칙
이 템플릿은 초기화 스크립트(`init-project.ps1`)가 Sparse checkout으로 받아 프로젝트 저장소의 `.ai/templates/`에 복사한 것이다. (Git Submodule 아님, 선택한 템플릿만 들어 있다) 템플릿 원본은 읽기 전용이며, 프로젝트 작업의 모든 결과는 프로젝트 루트에 저장한다.

- `{TEMPLATE}` = `.ai/templates/templates/app` (선택한 템플릿 폴더, 읽기 전용)
- 문서에 적힌 경로는 `{TEMPLATE}/`로 시작하는 경우만 템플릿 폴더 기준이고, 그 밖의 모든 경로(`docs/`, `src/`, `TASKS/`, `TASKS.md`, `PLAN/`, `GLOSSARY.md`, `Tools/`)는 **프로젝트 루트 기준**이다.
- 템플릿(`.ai/templates/` 아래 파일)은 변경하지 않는다. 생성·수정·삭제하지 않으며, 템플릿 변경이 필요하면 `TASKS/{TASK 이름}/open-request.md`에 제안한다.
- 작업 중 추가로 만드는 파일은 템플릿 폴더가 아니라 **프로젝트 루트의 해당 폴더**에 추가한다.
  - 프로젝트 문서 → `docs/`, 요구사항·Resource 등 계획 입력 → `PLAN/`, TASK 수행 결과 → `TASKS/{TASK 이름}/`, 코드·테스트·설정 → `src/`, 개발 PC 도구 → `Tools/`
  - 해당 폴더가 없으면 프로젝트 루트에 만든다. 템플릿 폴더(`.ai/templates/templates/app/docs/`, `.ai/templates/templates/app/PLAN/` 등)에는 파일을 추가하지 않는다.

| 구분 | 위치 (프로젝트 루트 기준) | 규칙 |
|---|---|---|
| 작업 목록 | `TASKS.md` | 프로젝트의 유일한 작업 목록이다. TASK 상태 변경·추가는 이 파일에만 한다. `.ai/templates/templates/app/TASKS.md`는 원본이므로 사용하지 않는다. |
| TASK 수행 결과 | `TASKS/{TASK 이름}/` | 작업 계획, `report.md`, `open-request.md`, 작업 중 추가로 생성한 파일을 저장한다. |
| 프로젝트 문서 | `docs/` | 지침서에 따라 생성하는 모든 분석·설계 문서를 저장한다. (예: `docs/use-cases/`, `docs/architecture/`, `docs/test/`) |
| 소스 코드 | `src/` | 모든 코드, 테스트(`src/tests/`), 설정·env 파일을 저장한다. `.ai/templates/templates/app/src/`는 초기 골격 원본이므로 수정하지 않는다. |
| 계획 입력 | `PLAN/` | 요구사항·Resource 입력 문서와 `PLAN/reference/` 정리 결과 |
| 용어집 | `GLOSSARY.md` | 프로젝트 용어를 추가한다. (기존 내용 유지) |
| 도구 | `Tools/` | 개발 PC 설정 도구 (예: `Tools/setup-ssh/`) |
| 작업 지침서 | `.ai/templates/templates/app/docs/`, `.ai/templates/templates/app/TEST.md` | 읽기 전용. TASK 목표에 지정된 지침서를 참조만 한다. |
| 공통 규칙 | `.ai/templates/common/` | 파일이 있으면 함께 따른다. 읽기 전용. |

## 작업 목록
- 작업 목록은 프로젝트 루트의 TASKS.md에서 확인한다.
  - TASKS.md에는 작업을 기능별 category로 나누어서 저장한다. '##' 와 함께 Major, Middle 이름을 표시한다.
  - 전체 category 이름은 20자를 넘기지 않는다.
- 작업 목록은 'TASK-xxxxxxxx' 이런 형태의 이름을 가진다.
  - TASK-00으로 시작하는 TASK는 개발자만 추가한다.
  - TASK 수행 후 추가되는 TASK는 TASK-01부터 시작한다.
  - 첫 6자리는 2자리씩 작업 종류, 기능 종류, 계층 종류를 표시한다.
    - 첫 2자리는 작업 종류
      - 종류 : 준비(00), 개발환경(01), 외부 툴 설정(05), 공통 기능(10 ~ 19), Domain(20~79), 배포(80), 운영(81), 테스트(82)
    - 두번째 2자리는 공통 기능·Domain 작업이면 기능, 그 외 작업이면 중 분류
    - 세번째 2자리는 공통 기능·Domain 작업이면 계층, 그 외 작업이면 세부 분류
  - 마지막 2자리는 작업 번호이다.
  - 기능 번호, 작업 번호는 상세 설계에 따라서 순서대로 부여한다.

```
TASK-AA BB CC NN
     │  │  │  └ 작업 번호
     │  │  └ Minor  : 계층 (01=EBR, 02=ABR, 03=IA, 04=FD) / 그 외: 세부 분류
     │  └ Middle    : 기능 (Use Case / ABR Feature / 공통 기능) / 그 외: 중 분류
     └ Major        : 준비(00), 개발환경(01), 외부 툴 설정(05), 공통 기능(10 ~ 19), Domain(20~79), 배포(80), 운영(81), 테스트(82)

## DEVICE (20)
TASK-20010101  Device 등록 - EBR
TASK-20010201  Device 등록 - ABR     의존: 20010101
TASK-20010301  Device 등록 - IA      의존: 20010201
TASK-20010401  Device 등록 - FD      의존: 20010301
TASK-20020101  Device 목록 조회 - EBR ...
```

- 작업은 IDEA, TODO, PLAN, DONE 상태를 가진다.
  - IDEA: 작업 하지 않는다.
  - TODO: 작업 내용에 대해서 계획하고 PLAN으로 변경한다.
  - PLAN: 작업 계획에 따라서 구현하고 DONE로 변경한다.
  - DONE: 작업을 완료한 상태이다.
- TASK 작업 문서(수행 결과)는 프로젝트 루트의 `TASKS/` 아래에 TASK 이름으로 폴더를 만들어 저장한다. (예: `TASKS/TASK-00000005/`)
  - `{TASK 이름}.md` : TODO 단계에서 작성하는 작업 계획
  - `report.md` : 작업 결과 보고
  - `open-request.md` : 추가 질문 (답변 대기)
  - 그 밖에 작업 중 추가로 생성한 파일
- 지침서가 결과물 위치를 정한 설계 문서(`docs/...`, `PLAN/reference/`)와 소스 코드(`src/`)는 TASK 폴더가 아니라 프로젝트 루트의 지정된 위치에 저장한다.
- 재 작업 시에는 상태를 변경하지 않는다.

## 표준 워크플로우
1. 요구사항과 성공 조건을 짧게 정리한다.
2. 영향 파일을 탐색하고 변경 계획을 세운다.
3. 최소 변경으로 구현한다.
4. 가능하면 테스트/린트/빌드를 실행해 검증한다.
5. 결과를 요약하고, 후속 작업이 있으면 제안한다.

## 코드 작성 규칙
- 명확한 이름을 사용하고, 함수는 한 가지 책임에 집중한다.
- 하드코딩을 줄이고 상수/설정으로 분리한다.
- 예외 처리와 입력 검증을 누락하지 않는다.
- 주석은 "무엇"보다 "왜"를 설명할 때만 짧게 사용한다.

## 금지/주의 사항
- 민감정보(API 키, 비밀번호, 토큰)를 코드/로그/문서에 남기지 않는다.
- 파괴적 명령(대량 삭제, 히스토리 재작성 등)은 사용자 승인 없이 수행하지 않는다.
- 대규모 포맷팅 변경은 요청이 있을 때만 수행한다.

## 우선순위
1. 정확성
2. 안전성
3. 단순성
4. 성능
5. 개발 속도

## 실행에 필요한 정보
- env.example을 기본으로 만든다. env.example에는 모든 env 파일(env.sandbox, env.test, env.stage, env.pub, env.*.local)의 Key와 설명을 두고, 값은 비우거나 가짜 예시만 쓴다.
- 환경별 설정 파일을 만든다.
  - env.sandbox : Agent가 개발 PC에서 Application을 실행하고, 작업 완료 전에 변경의 안전성을 스스로 검증하는 회귀 테스트(Regression Test)를 실행할 때 사용한다. (배포 대상 아님)
  - env.test : 배포 테스트 서버(Test Host)에 실제 설치하고 배포 후 점검을 실행할 때 사용한다. Agent가 수행하는 작업도 이 서버에 실제 설치한다.
  - env.stage : 릴리즈 후 필요할 때 테스트 서버(Stage)에 배포하여 장기 안정성을 테스트할 때 사용한다.
  - env.pub : 운영 서버(Production)에 배포할 때 사용한다.
- Secret은 env.test.local, env.pub.local에만 둔다. (Stage 서버가 정해지면 env.stage.local)
  - local 파일에는 프로젝트에 필요한 Secret Key(Host SSH 비밀번호, DB 비밀번호 등)만 둔다. 설정 값은 env.test, env.pub에 둔다.
  - local 파일은 git에서 제외한다. env.example, env.sandbox, env.test, env.stage, env.pub에는 Secret 값을 넣지 않는다.
  - 한 환경의 Secret을 다른 환경에 재사용하지 않는다.
- 사용자는 env.test, env.stage, env.pub만 사용한다. env.sandbox는 Agent 전용이다.
- Agent는 env.sandbox, env.test(env.test.local 포함)만 사용하고 env.stage, env.pub는 사용하지 않는다.
- 릴리즈는 env.test로 실제 설치를 검증한 뒤 env.pub로 수행하고, 그 후 필요할 때 env.stage로 장기 안정성을 테스트한다. (.ai/templates/templates/app/docs/deploy.md 9.5절)
- 패키지는 Release마다 `src/deploy/build-package.ps1 -Release $release -Env env.test,env.pub`로 한 번 만든다. (.ai/templates/templates/app/docs/deploy.md 11.5절)
- 배포·운영 Script는 `--env` 옵션으로 env.test, env.stage 또는 env.pub를 지정하며, 지정한 파일에 따라 배포 대상 Host와 경로가 달라진다. (.ai/templates/templates/app/docs/deploy.md 6.1절)

## 사용 Resource
- PLAN/Resource.md를 참조한다.
- 사용 항목이 True인 경우만 사용한다.

## Source 위치
- 폴더는 프로젝트 루트의 src/ 이다. 코드 생성·수정은 모두 이 폴더에서 한다.

## TEST
- code를 생성하거나 수정하는 작업에는 반드시 .ai/templates/templates/app/TEST.md를 참조한다.
- 폴더는 src/tests/ 이다.

## 필요한 정보
- 수행 중 정보가 더 필요하다면 `TASKS/{TASK 이름}/open-request.md`를 만들어서 문의를 하고 다음 단계로 진행한다.
- 질문에 답변을 달 수 있게 '답변 : '도 추가한다.

## 참조
- GLOSSARY.md : 본 프로젝트에서 사용되는 용어를 참조한다.
- .ai/templates/templates/app/docs/ : 각 TASK의 작업 지침서(읽기 전용). TASK 목표에 지정된 지침서를 따른다.
- .ai/templates/templates/app/docs/dev.md : 코드를 개발하는 모든 작업의 공통 지침서. 계층별 지침서(.ai/templates/templates/app/docs/dev-ebr.md, dev-abr.md, dev-ia.md, dev-fd.md)와 함께 참조한다.
- .ai/templates/templates/app/TEST.md : 코드를 생성·수정하는 모든 작업의 테스트 지침서.

## 문서 작성 format
- 문서는 Markdown으로 작성한다.
- 표: Markdown 표를 사용한다. (Mermaid는 표를 지원하지 않는다)
- Diagram: 구조, 흐름, 순서, 상태, 관계를 설명할 때는 문서 안에 ```mermaid 코드 블록으로 작성한다. ASCII 그림을 쓰지 않는다.
  - 구조·흐름: flowchart TB / 순서: sequenceDiagram / 상태: stateDiagram-v2 / 데이터 관계: erDiagram / 구성 요소: classDiagram
- 차트: 분포, 비교, 매트릭스, 일정이 필요하면 Mermaid 차트를 사용한다.
  - 비율: pie / 수치 비교: xychart-beta / 위험·우선순위 매트릭스: quadrantChart / 일정: gantt, timeline
- 지침서가 별도의 다이어그램 파일(.mmd)을 요구하면 그 지시를 함께 따른다.