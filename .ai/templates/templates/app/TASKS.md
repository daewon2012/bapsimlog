> **프로젝트 작업 목록** — 이 파일은 프로젝트 루트의 `TASKS.md`다. 프로젝트 수행 시 이 파일만 사용하고 `{TEMPLATE}/TASKS.md`(템플릿 원본)는 사용하지 않는다.
> - TASK 수행 결과(계획, report.md, open-request.md, 기타 파일) → `TASKS/{TASK 이름}/`
> - 프로젝트에서 생성하는 문서 → `docs/` / 소스 코드 → `src/` (모두 프로젝트 루트 기준)
> - `{TEMPLATE}` = `.ai/templates/templates/<선택한 Template>` (작업 지침서 위치, 읽기 전용)

## 초기 문서 분석 및 제품 정의
이름 : TASK-00000000
상태 : TODO
목표 : 
    - PLAN/에 저장된 모든 문서(Require.md, Resource.md 등)를 분석하여 {TEMPLATE}/docs/product.md에 따라 제품 목적, 범위, 주요 기능, 제약사항을 정의한다.
    - Use Case, Scenario, 요구사항 작성에 필요한 Actor, 기능 목록, 제약사항을 발췌·정리하여 PLAN/reference/에 저장한다.
    - PLAN 문서의 민감정보(비밀번호, 계정 ID, 실제 IP·Host 주소, Token, Key 등)는 PLAN/reference/, docs/, GLOSSARY.md 등 어떤 결과 문서에도 옮기지 않는다.
      - 환경 정보는 OS, CPU Architecture, 도구 버전, Network 구분(내부망/외부망) 같은 비민감 항목만 발췌한다.
      - 접속이 필요한 대상은 역할 이름(예: 테스트 Host, 운영 Host)으로만 기록한다.
완료 조건 :
    1. PLAN/reference/에 product-definition.md, scope.md가 작성되어 있다.
    2. PLAN/reference/에 Use Case, Scenario, 요구사항 작성에 사용될 문서가 작성되어 있다.
      - 필요한 부분만 발췌 정리한 문서이다.
    3. 주요 용어가 GLOSSARY.md에 추가되어 있다. (기존 내용 유지)
    4. 결과 문서에 민감정보(비밀번호, 계정 ID, 실제 IP·Host 주소 등)가 포함되어 있지 않다.
의존 : None

## 관련 제품 조사
이름 : TASK-00000001
상태 : TODO
목표 : 
    - 제품 정의 결과(PLAN/reference/)와 PLAN/에 저장된 모든 문서(Require.md, Resource.md 등)를 분석하여 {TEMPLATE}/docs/research.md에 따라 관련 제품이나 스펙 등 개발에 필요한 내용을 조사한다.
    - Use Case, Scenario, 요구사항 작성에 필요한 Actor, 기능 목록, 제약사항을 발췌·정리하여 PLAN/reference/에 저장한다.
    - PLAN 문서의 민감정보(비밀번호, 계정 ID, 실제 IP·Host 주소, Token, Key 등)는 조사 결과 문서에 옮기지 않으며, 외부 검색어나 외부 서비스에도 입력하지 않는다.
완료 조건 :
    1. PLAN/reference/research/에 Use Case, Scenario, 요구사항 작성에 사용될 product-research.md, competitor-matrix.md, feature-analysis.md, market-findings.md, sources.md가 작성되어 있다.
    2. market-findings.md에 제품 정의 보완 제안과 요구사항 후보가 구분되어 정리되어 있다.
    3. 결과 문서에 민감정보(비밀번호, 계정 ID, 실제 IP·Host 주소 등)가 포함되어 있지 않다.
의존 : [TASK-00000000]

## use case 정의
이름 : TASK-00000002
상태 : TODO
목표 : 
    - PLAN/reference/를 먼저 참조하고 미흡한 부분은 PLAN/을 참조해서 {TEMPLATE}/docs/use-cases.md에 따라 Actor를 식별하고 Use Case를 정의한다.
    - 각 Use Case에 Goal, Precondition, Main/Alternative/Exception Flow, Postcondition을 작성한다.
완료 조건 :
    1. docs/use-cases/에 기능 문서가 작성되어 있다.
의존 : [TASK-00000001]

## scenario 정의
이름 : TASK-00000003
상태 : TODO
목표 : 
    - PLAN/reference/를 먼저 참조하고 미흡한 부분은 PLAN/, Use Case를 기반으로 {TEMPLATE}/docs/scenario.md에 따라 사용자·시스템의 비즈니스 흐름을 시나리오 단위로 정의한다.
    - Common / Platform별 / Error 시나리오로 분류하여 정상 흐름, 플랫폼별 UX 차이, 예외 처리를 작성한다.
완료 조건 :
    1. docs/scenarios/에 Scenario 문서가 저장되어 있다.
의존 : [TASK-00000002]

## 요구사항 정의
이름 : TASK-00000004
상태 : TODO
목표 : 
    - PLAN/reference/를 먼저 참조하고 미흡한 부분은 PLAN/, Use Case와 Scenario를 기반으로 {TEMPLATE}/docs/requirement.md에 따라 Functional / Non-Functional Requirements를 정의한다.
    - 각 요구사항에 Acceptance Criteria와 Use Case·Scenario 추적성을 작성하여 이후 설계·테스트의 기준 문서로 만든다.
완료 조건 :
    1. docs/requirements/에 Requirements 문서가 저장되어 있다.
의존 : [TASK-00000003]

## 도메인 분석 및 모델링
이름 : TASK-00000005
상태 : TODO
목표 : 
    - 요구사항, Use Case, Scenario를 기반으로 {TEMPLATE}/docs/domain.md에 따라 비즈니스 핵심(기능·데이터)을 분석하고 도메인 모델을 정의한다.
    - Subdomain(Core / Supporting / Generic), Bounded Context, Entity·Value Object, Business Rule(BR ID, 오류 코드), 상태 전이, Domain Event, Aggregate를 정의한다.
완료 조건 :
    1. docs/domain/에 Domain 문서가 저장되어 있다.
의존 : [TASK-00000004]

## 보안 정책 설계
이름 : TASK-00000006
상태 : TODO
목표 : 
    - 도메인, Use Case, Scenario, 요구사항 정의를 기반으로 {TEMPLATE}/docs/security.md에 따라 Security 및 Compliance 정책을 정의한다.
    - 인증, 인가, 데이터 보호, 네트워크 보안, Secret 관리, 감사 추적, 규제 준수 정책을 Architecture 설계 이전에 확정한다.
완료 조건 :
    1. docs/security/ 에 문서가 저장되어 있다.
의존 : [TASK-00000005]

## 시스템 아키텍처 설계
이름 : TASK-00000007
상태 : TODO
목표 : 
    - Use Case, Scenario, 요구사항, 도메인 모델, 보안 정책을 기반으로 {TEMPLATE}/docs/architecture.md에 따라 시스템 Architecture를 설계한다.
    - Application / System / Repository / Deployment Architecture와 Technology Stack을 정의하고 주요 기술 결정을 ADR로 확정한다.
완료 조건 :
    1. docs/architecture/ 설계 문서가 생성되어 있다.
의존 : [TASK-00000006]

## 기능 설계
이름 : TASK-00000008
상태 : TODO
목표 : 
    - 도메인 모델, Architecture, 보안 정책을 종합하여 {TEMPLATE}/docs/features.md에 따라 기능을 정의한다.
    - Clean Architecture 방식으로 EBR, ABR, IA, FD를 구분해서 설계한다.
완료 조건 :
    1. docs/features/ 에 관련 문서가 저장되어 있다.
의존 : [TASK-00000005, TASK-00000006, TASK-00000007]

## 보안 아키텍처 설계
이름 : TASK-00000009
상태 : TODO
목표 : 
    - 기능 설계, 보안 정책을 기반으로 {TEMPLATE}/docs/architecture-security.md에 따라 보안 Architecture를 설계한다.
    - 보안 정책을 통제(CTRL)로 구현하는 방식, 구현 위치(Application / 계층), 검증 방법을 정의한다.
완료 조건 :
    1. docs/architecture/security/ 설계 문서가 생성되어 있다.
의존 : [TASK-00000006, TASK-00000007, TASK-00000008]

## 데이터베이스 설계
이름 : TASK-00000010
상태 : TODO
목표 : 
    - 도메인·데이터 모델, Architecture, 보안 아키텍처, 기능 설계를 기반으로 {TEMPLATE}/docs/database.md에 따라 Database Table, Constraint, Index를 설계한다.
    - ERD와 Domain별 Table 정의를 작성하고, 보안 아키텍처의 데이터 보호 구현 결정(암호화, Masking, 접근 제어)을 반영한다.
완료 조건 :
    1. docs/database/ 에 문서가 저장되어 있다.
의존 : [TASK-00000005, TASK-00000007, TASK-00000008, TASK-00000009]

## 배포 설계
이름 : TASK-00000011
상태 : TODO
목표 : 
    - Architecture, 기능 설계, 보안 아키텍처(Zone, Secret 주입, 배포 경로 통제)를 기반으로 {TEMPLATE}/docs/deploy.md에 따라 배포 절차와 환경을 설계하고 Deploy script를 작성한다.
    - 개발 PC에서 src/deploy/build-package.ps1로 Docker 이미지를 포함한 패키지를 빌드한 뒤 ssh Protocol로 Host에 복사하여 배포하는 방식을 따른다.
    - DB Migration은 포함하지 않는다. (운영 설계 TASK-00000012의 Schema 변경 Runbook에서 다룬다)
    - 실제 Host에 배포하지 않는다. Runbook과 Script 작성, Script 문법 검사·--dry-run 확인까지 수행하고, 실제 실행 검증은 TASK-00000015가 생성하는 배포 TASK에서 수행한다.
완료 조건 :
    1. docs/deploy/에 최초 준비·정기 배포·되돌리기 Runbook을 포함한 설계 문서가 생성되어 있다.
    2. Deploy 할 때 사용할 script가 생성되어 있고 문법 검사, --help, --dry-run이 동작한다.
의존 : [TASK-00000008, TASK-00000009]

## 운영 설계
이름 : TASK-00000012
상태 : TODO
목표 : 
    - Architecture, 배포 설계, 보안 감시·대응 설계(docs/architecture/security/monitoring-design.md)를 기반으로 {TEMPLATE}/docs/operation.md에 따라 서비스 기동·중지, 모니터링, 로그, Backup·복구, 운영 DB Schema 변경(Migration) 적용, 장애 대응, 정기 점검 등 운영 방식을 설계한다.
    - 서비스는 Docker compose로 시작하는 것을 기준으로 한다.
    - 실제 Host에서 운영 작업을 하지 않는다. Runbook과 Script 작성, Script 문법 검사·--dry-run 확인까지 수행하고, 실제 실행 검증(기동·중지, Backup·복구 훈련 등)은 TASK-00000015가 생성하는 운영 TASK에서 수행한다.
완료 조건 :
    1. docs/operation/에 운영 Runbook을 포함한 설계 문서가 생성되어 있다.
    2. 운영 script가 생성되어 있고 문법 검사, --help, --dry-run이 동작한다.
의존 : [TASK-00000010, TASK-00000011]

## 테스트 설계
이름 : TASK-00000013
상태 : TODO
목표 : 
    - 기능 설계, 보안 아키텍처, 배포 설계, 운영 설계, Architecture를 참조하고 {TEMPLATE}/TEST.md에 따라 Test 계획 및 방식, 테스트 코드 구조를 설계한다.
    - Test code는 세부 개발 TASK에서 생성된 코드에 맞추어 생성한다.
    - 테스트 계획만 세운다. TASK-00000015가 생성하는 TASK에서 수행한다.
완료 조건 :
    1. docs/test/에 {TEMPLATE}/TEST.md 2.1절의 테스트 설계 문서가 생성되어 있다.
의존 : [TASK-00000008, TASK-00000011, TASK-00000012]

## 개발 환경 설계
이름 : TASK-00000014
상태 : TODO
목표 : 
    - 기능 설계, 배포 설계, 운영 설계, 테스트 설계, Architecture를 참조해서 {TEMPLATE}/docs/dev-setup.md에 따라 개발 환경 요소를 정의하고 점검·설치 계획을 세운다.
    - 계획만 수행한다. 현재 PC 점검, 설치, 설정은 TASK-00000015가 생성하는 개발 환경 TASK에서 수행한다.
완료 조건 :
    1. docs/dev-env/에 관련 문서가 생성되어 있다.
    2. 점검 계획(check-plan.md), 환경 구축 TASK 후보(setup-tasks.md), 검증 기준(verification.md)이 작성되어 있다.
의존 : [TASK-00000008, TASK-00000010, TASK-00000011, TASK-00000012, TASK-00000013]

## TASK 생성
이름 : TASK-00000015
상태 : TODO
목표 : 
    - 기능, 보안 아키텍처, 배포, 운영 설계, 테스트 설계, 개발 환경 설계, 데이터베이스 설계 문서를 분석하여 코드 생성과 툴 설치·설정을 위한 구현 TASK를 기능 응집도 기준의 작은 단위로 생성한다.
    - TASK ID는 AGENTS.md의 TASK ID 체계(작업 종류, 기능, 계층, 작업 번호)에 따라 부여한다.
    - TASKS.md에 생성 시 AGENTS.md 규칙에 따라 '##'으로 시작하는 Category 문구를 추가한다.
      - 문구는 기능(EBR, ABR, IA, FD 까지 구분), 배포, 운영, 테스트 등 각 기능을 대표하는 단어를 사용한다.
    - 공통 기능 개발하는 TASK
      - docs/architecture/common-foundation.md를 기준으로 생성한다.
      - TASK ID는 Major 10~19를 사용하고, Domain과 같이 Middle=기능, Minor=계층으로 부여한다.
      - 아래 "기능(EBR, ABR, IA, FD) 개발하는 TASK" 규칙({TEMPLATE}/docs/dev.md, 계층별 지침서, {TEMPLATE}/TEST.md, 보안 통제)을 함께 적용한다.
      - Domain TASK보다 먼저 수행되도록 의존을 설정한다.
    - 기능(EBR, ABR, IA, FD) 개발하는 TASK
      - {TEMPLATE}/docs/dev.md를 참조하는 지시를 추가한다.
      - 세부 개발 참조 문서도 각 세부 기능에 맞게 추가한다. 
        - EBR : {TEMPLATE}/docs/dev-ebr.md, ABR : {TEMPLATE}/docs/dev-abr.md, IA : {TEMPLATE}/docs/dev-ia.md, FD : {TEMPLATE}/docs/dev-fd.md
      - test 코드 생성 시 'Test 코드 생성 및 테스트 시 {TEMPLATE}/TEST.md를 참조한다'를 추가한다.
      - docs/architecture/security/security-controls.md에서 해당 Feature·계층에 해당하는 보안 통제(CTRL)를 TASK 목표에 넣고, 그 검증 방법을 완료 조건에 추가한다.
    - 개발 환경 TASK
      - docs/dev-env/setup-tasks.md의 후보를 기준으로 생성하고, 첫 TASK는 docs/dev-env/check-plan.md에 따른 현재 상태 점검으로 한다.
      - 완료 조건에 docs/dev-env/verification.md의 해당 검증 기준을 추가한다.
    - 배포·운영·테스트 TASK 공통
      - 각 설계 단계(TASK-00000011, 12, 13)에서 작성한 계획·Runbook·TASK 후보를 기준으로 생성하고, 설계 문서에 없는 작업을 임의로 추가하지 않는다.
      - TASK 목표에 기준이 되는 설계 문서(docs/deploy/, docs/operation/, docs/test/의 해당 파일)를 명시한다.
      - 실행 중 Runbook·Script·설계와 다른 점이 발견되면 해당 TASK에서 Runbook·Script·설계 문서를 함께 수정하는 것을 완료 조건에 넣는다.
    - 테스트 TASK (Major 82)
      - docs/test/의 tooling.md, suites.md, reporter.md, test-environment.md를 기준으로 테스트 기반 구축 TASK를 생성한다. (Suite 구성·실행 명령, Reporter, Fake·Fixture, 테스트 환경)
        - Test Framework 등 도구 설치는 개발 환경 TASK(Major 01)에서 수행하고, 테스트 기반 구축 TASK는 그 이후에 수행한다.
        - 테스트 기반 구축 TASK는 기능 개발 TASK보다 먼저 수행되도록 의존을 설정한다.
        - 완료 조건: test:smoke 실행과 Reporter의 상세 결과·전체 통계 출력, src/tests/README.md 작성
      - docs/test/platform-hardware.md의 Platform·실제 장비 테스트 계획마다 TASK를 생성한다. (해당 Platform의 FD TASK 이후)
      - docs/test/security-tests.md 중 기능 TASK에 속하지 않는 통합 보안 검증(예: 노출 Port 점검, Cross-Tenant E2E)은 별도 TASK로 생성한다.
      - E2E 테스트 TASK는 관련 Use Case의 기능 TASK가 모두 끝난 뒤 수행되도록 의존을 설정한다.
    - 배포 TASK (Major 80)
      - docs/deploy/의 Runbook을 기준으로 생성한다. Agent는 env.test의 Test Host에 실제로 수행하고, env.pub 릴리즈와 env.stage 장기 안정성 테스트는 사용자가 수행한다.
        - 최초 준비: first-time-setup.md를 실제 배포 대상 Host에서 수행한다.
        - 첫 배포: release-runbook.md로 첫 버전을 실제 배포하고 verification.md 전 항목을 통과한다.
        - 되돌리기 검증: rollback-runbook.md를 실제로 수행하여 직전 버전으로 되돌아가는지 확인한다.
        - Client 배포: client-distribution.md가 해당되면 Client Application 배포 절차를 수행한다.
      - 첫 배포 TASK는 배포할 Application의 공통 기능·FD TASK와 테스트 기반 구축 TASK 이후로 의존을 설정한다.
      - 완료 조건: docs/deploy/verification.md 통과, docs/deploy/checklist.md 확인, 실행 결과 기록
    - 운영 TASK (Major 81)
      - docs/operation/의 Runbook을 기준으로 생성한다.
        - 기동·중지 검증: runbook-start-stop.md의 상태 확인, 기동, 중지, 재시작, Host 재부팅 후 복구
        - Schema 변경 적용 검증: runbook-schema-migration.md를 첫 Migration 적용에 사용하여 검증 (첫 배포 이전)
        - Backup·복구 훈련: backup-restore.md의 Backup 실행과 복구 훈련
        - 감시·Log 설정: monitoring.md, logging.md의 감시 항목·경보·Log 보관 설정과 확인
        - 정기 점검 체계: maintenance.md, checklist.md의 정기 작업(자동 Backup, 정리 작업 등) 등록과 확인
        - 보안 운영 검증: security-operations.md의 Secret·인증서 교체 절차 리허설
      - 운영 TASK는 첫 배포 TASK 이후로 의존을 설정한다. (Schema 변경 적용 검증은 첫 배포 이전)
      - 완료 조건: Runbook 각 단계의 실행 결과 기록, 복구 훈련 결과 기록(Backup·복구 훈련 TASK)
    - 산출물 위치 : 소스 코드는 src/ 한 곳에 작성하고, 작업 문서는 AGENTS.md 규칙에 따라 TASKS/{TASK 이름}/ 폴더에 저장한다. (계획, report.md, open-request.md)
    - TASK 생성 시 결과물 조건에 '작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/{TASK 이름}/에 저장한다.' 추가한다.
    - 완료 조건에 각 TASK에 맞게 생성된 Test를 통과 한다는 조건을 추가한다.
완료 조건 :
    1. 기능·개발 환경·테스트·배포·운영 TASK가 모두 생성되고 의존이 설정되어 있다.
    2. 개발 환경 → 테스트 기반 → 기능 개발 → (Schema 변경 적용) → 첫 배포 → 운영 검증 순서가 의존 관계로 보장되어 있다.
의존 : [TASK-00000008, TASK-00000009, TASK-00000010, TASK-00000011, TASK-00000012, TASK-00000013, TASK-00000014]
