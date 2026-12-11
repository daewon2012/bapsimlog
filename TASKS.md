> **프로젝트 작업 목록** — 이 파일은 프로젝트 루트의 `TASKS.md`다. 프로젝트 수행 시 이 파일만 사용하고 `.ai/templates/templates/app/TASKS.md`(템플릿 원본)는 사용하지 않는다.
> - TASK 수행 결과(계획, report.md, open-request.md, 기타 파일) → `TASKS/{TASK 이름}/`
> - 프로젝트에서 생성하는 문서 → `docs/` / 소스 코드 → `src/` (모두 프로젝트 루트 기준)
> - `{TEMPLATE}` = `.ai/templates/templates/app` (작업 지침서 위치, 읽기 전용)

## 초기 문서 분석 및 제품 정의
이름 : TASK-00000000
상태 : DONE
목표 : 
    - PLAN/에 저장된 모든 문서(Require.md, Resource.md 등)를 분석하여 .ai/templates/templates/app/docs/product.md에 따라 제품 목적, 범위, 주요 기능, 제약사항을 정의한다.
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
상태 : DONE
목표 : 
    - 제품 정의 결과(PLAN/reference/)와 PLAN/에 저장된 모든 문서(Require.md, Resource.md 등)를 분석하여 .ai/templates/templates/app/docs/research.md에 따라 관련 제품이나 스펙 등 개발에 필요한 내용을 조사한다.
    - Use Case, Scenario, 요구사항 작성에 필요한 Actor, 기능 목록, 제약사항을 발췌·정리하여 PLAN/reference/에 저장한다.
    - PLAN 문서의 민감정보(비밀번호, 계정 ID, 실제 IP·Host 주소, Token, Key 등)는 조사 결과 문서에 옮기지 않으며, 외부 검색어나 외부 서비스에도 입력하지 않는다.
완료 조건 :
    1. PLAN/reference/research/에 Use Case, Scenario, 요구사항 작성에 사용될 product-research.md, competitor-matrix.md, feature-analysis.md, market-findings.md, sources.md가 작성되어 있다.
    2. market-findings.md에 제품 정의 보완 제안과 요구사항 후보가 구분되어 정리되어 있다.
    3. 결과 문서에 민감정보(비밀번호, 계정 ID, 실제 IP·Host 주소 등)가 포함되어 있지 않다.
의존 : [TASK-00000000]

## use case 정의
이름 : TASK-00000002
상태 : DONE
목표 : 
    - PLAN/reference/를 먼저 참조하고 미흡한 부분은 PLAN/을 참조해서 .ai/templates/templates/app/docs/use-cases.md에 따라 Actor를 식별하고 Use Case를 정의한다.
    - 각 Use Case에 Goal, Precondition, Main/Alternative/Exception Flow, Postcondition을 작성한다.
완료 조건 :
    1. docs/use-cases/에 기능 문서가 작성되어 있다.
의존 : [TASK-00000001]

## scenario 정의
이름 : TASK-00000003
상태 : DONE
목표 : 
    - PLAN/reference/를 먼저 참조하고 미흡한 부분은 PLAN/, Use Case를 기반으로 .ai/templates/templates/app/docs/scenario.md에 따라 사용자·시스템의 비즈니스 흐름을 시나리오 단위로 정의한다.
    - Common / Platform별 / Error 시나리오로 분류하여 정상 흐름, 플랫폼별 UX 차이, 예외 처리를 작성한다.
완료 조건 :
    1. docs/scenarios/에 Scenario 문서가 저장되어 있다.
의존 : [TASK-00000002]

## 요구사항 정의
이름 : TASK-00000004
상태 : DONE
목표 : 
    - PLAN/reference/를 먼저 참조하고 미흡한 부분은 PLAN/, Use Case와 Scenario를 기반으로 .ai/templates/templates/app/docs/requirement.md에 따라 Functional / Non-Functional Requirements를 정의한다.
    - 각 요구사항에 Acceptance Criteria와 Use Case·Scenario 추적성을 작성하여 이후 설계·테스트의 기준 문서로 만든다.
완료 조건 :
    1. docs/requirements/에 Requirements 문서가 저장되어 있다.
의존 : [TASK-00000003]

## 도메인 분석 및 모델링
이름 : TASK-00000005
상태 : DONE
목표 : 
    - 요구사항, Use Case, Scenario를 기반으로 .ai/templates/templates/app/docs/domain.md에 따라 비즈니스 핵심(기능·데이터)을 분석하고 도메인 모델을 정의한다.
    - Subdomain(Core / Supporting / Generic), Bounded Context, Entity·Value Object, Business Rule(BR ID, 오류 코드), 상태 전이, Domain Event, Aggregate를 정의한다.
완료 조건 :
    1. docs/domain/에 Domain 문서가 저장되어 있다.
의존 : [TASK-00000004]

## 보안 정책 설계
이름 : TASK-00000006
상태 : DONE
목표 : 
    - 도메인, Use Case, Scenario, 요구사항 정의를 기반으로 .ai/templates/templates/app/docs/security.md에 따라 Security 및 Compliance 정책을 정의한다.
    - 인증, 인가, 데이터 보호, 네트워크 보안, Secret 관리, 감사 추적, 규제 준수 정책을 Architecture 설계 이전에 확정한다.
완료 조건 :
    1. docs/security/ 에 문서가 저장되어 있다.
의존 : [TASK-00000005]

## 시스템 아키텍처 설계
이름 : TASK-00000007
상태 : DONE
목표 : 
    - Use Case, Scenario, 요구사항, 도메인 모델, 보안 정책을 기반으로 .ai/templates/templates/app/docs/architecture.md에 따라 시스템 Architecture를 설계한다.
    - Application / System / Repository / Deployment Architecture와 Technology Stack을 정의하고 주요 기술 결정을 ADR로 확정한다.
완료 조건 :
    1. docs/architecture/ 설계 문서가 생성되어 있다.
의존 : [TASK-00000006]

## 기능 설계
이름 : TASK-00000008
상태 : DONE
목표 : 
    - 도메인 모델, Architecture, 보안 정책을 종합하여 .ai/templates/templates/app/docs/features.md에 따라 기능을 정의한다.
    - Clean Architecture 방식으로 EBR, ABR, IA, FD를 구분해서 설계한다.
완료 조건 :
    1. docs/features/ 에 관련 문서가 저장되어 있다.
의존 : [TASK-00000005, TASK-00000006, TASK-00000007]

## 보안 아키텍처 설계
이름 : TASK-00000009
상태 : DONE
목표 : 
    - 기능 설계, 보안 정책을 기반으로 .ai/templates/templates/app/docs/architecture-security.md에 따라 보안 Architecture를 설계한다.
    - 보안 정책을 통제(CTRL)로 구현하는 방식, 구현 위치(Application / 계층), 검증 방법을 정의한다.
완료 조건 :
    1. docs/architecture/security/ 설계 문서가 생성되어 있다.
의존 : [TASK-00000006, TASK-00000007, TASK-00000008]

## 데이터베이스 설계
이름 : TASK-00000010
상태 : DONE
목표 : 
    - 도메인·데이터 모델, Architecture, 보안 아키텍처, 기능 설계를 기반으로 .ai/templates/templates/app/docs/database.md에 따라 Database Table, Constraint, Index를 설계한다.
    - ERD와 Domain별 Table 정의를 작성하고, 보안 아키텍처의 데이터 보호 구현 결정(암호화, Masking, 접근 제어)을 반영한다.
완료 조건 :
    1. docs/database/ 에 문서가 저장되어 있다.
의존 : [TASK-00000005, TASK-00000007, TASK-00000008, TASK-00000009]

## 배포 설계
이름 : TASK-00000011
상태 : DONE
목표 : 
    - Architecture, 기능 설계, 보안 아키텍처(Zone, Secret 주입, 배포 경로 통제)를 기반으로 .ai/templates/templates/app/docs/deploy.md에 따라 배포 절차와 환경을 설계하고 Deploy script를 작성한다.
    - 개발 PC에서 src/deploy/build-package.ps1로 Docker 이미지를 포함한 패키지를 빌드한 뒤 ssh Protocol로 Host에 복사하여 배포하는 방식을 따른다.
    - DB Migration은 포함하지 않는다. (운영 설계 TASK-00000012의 Schema 변경 Runbook에서 다룬다)
    - 실제 Host에 배포하지 않는다. Runbook과 Script 작성, Script 문법 검사·--dry-run 확인까지 수행하고, 실제 실행 검증은 TASK-00000015가 생성하는 배포 TASK에서 수행한다.
완료 조건 :
    1. docs/deploy/에 최초 준비·정기 배포·되돌리기 Runbook을 포함한 설계 문서가 생성되어 있다.
    2. Deploy 할 때 사용할 script가 생성되어 있고 문법 검사, --help, --dry-run이 동작한다.
의존 : [TASK-00000008, TASK-00000009]

## 운영 설계
이름 : TASK-00000012
상태 : DONE
목표 : 
    - Architecture, 배포 설계, 보안 감시·대응 설계(docs/architecture/security/monitoring-design.md)를 기반으로 .ai/templates/templates/app/docs/operation.md에 따라 서비스 기동·중지, 모니터링, 로그, Backup·복구, 운영 DB Schema 변경(Migration) 적용, 장애 대응, 정기 점검 등 운영 방식을 설계한다.
    - 서비스는 Docker compose로 시작하는 것을 기준으로 한다.
    - 실제 Host에서 운영 작업을 하지 않는다. Runbook과 Script 작성, Script 문법 검사·--dry-run 확인까지 수행하고, 실제 실행 검증(기동·중지, Backup·복구 훈련 등)은 TASK-00000015가 생성하는 운영 TASK에서 수행한다.
완료 조건 :
    1. docs/operation/에 운영 Runbook을 포함한 설계 문서가 생성되어 있다.
    2. 운영 script가 생성되어 있고 문법 검사, --help, --dry-run이 동작한다.
의존 : [TASK-00000010, TASK-00000011]

## 테스트 설계
이름 : TASK-00000013
상태 : DONE
목표 : 
    - 기능 설계, 보안 아키텍처, 배포 설계, 운영 설계, Architecture를 참조하고 .ai/templates/templates/app/TEST.md에 따라 Test 계획 및 방식, 테스트 코드 구조를 설계한다.
    - Test code는 세부 개발 TASK에서 생성된 코드에 맞추어 생성한다.
    - 테스트 계획만 세운다. TASK-00000015가 생성하는 TASK에서 수행한다.
완료 조건 :
    1. docs/test/에 .ai/templates/templates/app/TEST.md 2.1절의 테스트 설계 문서가 생성되어 있다.
의존 : [TASK-00000008, TASK-00000011, TASK-00000012]

## 개발 환경 설계
이름 : TASK-00000014
상태 : DONE
목표 : 
    - 기능 설계, 배포 설계, 운영 설계, 테스트 설계, Architecture를 참조해서 .ai/templates/templates/app/docs/dev-setup.md에 따라 개발 환경 요소를 정의하고 점검·설치 계획을 세운다.
    - 계획만 수행한다. 현재 PC 점검, 설치, 설정은 TASK-00000015가 생성하는 개발 환경 TASK에서 수행한다.
완료 조건 :
    1. docs/dev-env/에 관련 문서가 생성되어 있다.
    2. 점검 계획(check-plan.md), 환경 구축 TASK 후보(setup-tasks.md), 검증 기준(verification.md)이 작성되어 있다.
의존 : [TASK-00000008, TASK-00000010, TASK-00000011, TASK-00000012, TASK-00000013]

## TASK 생성
이름 : TASK-00000015
상태 : DONE
목표 : 
    - 기능, 보안 아키텍처, 배포, 운영 설계, 테스트 설계, 개발 환경 설계, 데이터베이스 설계 문서를 분석하여 코드 생성과 툴 설치·설정을 위한 구현 TASK를 기능 응집도 기준의 작은 단위로 생성한다.
    - TASK ID는 AGENTS.md의 TASK ID 체계(작업 종류, 기능, 계층, 작업 번호)에 따라 부여한다.
    - TASKS.md에 생성 시 AGENTS.md 규칙에 따라 '##'으로 시작하는 Category 문구를 추가한다.
      - 문구는 기능(EBR, ABR, IA, FD 까지 구분), 배포, 운영, 테스트 등 각 기능을 대표하는 단어를 사용한다.
    - 공통 기능 개발하는 TASK
      - docs/architecture/common-foundation.md를 기준으로 생성한다.
      - TASK ID는 Major 10~19를 사용하고, Domain과 같이 Middle=기능, Minor=계층으로 부여한다.
      - 아래 "기능(EBR, ABR, IA, FD) 개발하는 TASK" 규칙(.ai/templates/templates/app/docs/dev.md, 계층별 지침서, .ai/templates/templates/app/TEST.md, 보안 통제)을 함께 적용한다.
      - Domain TASK보다 먼저 수행되도록 의존을 설정한다.
    - 기능(EBR, ABR, IA, FD) 개발하는 TASK
      - .ai/templates/templates/app/docs/dev.md를 참조하는 지시를 추가한다.
      - 세부 개발 참조 문서도 각 세부 기능에 맞게 추가한다. 
        - EBR : .ai/templates/templates/app/docs/dev-ebr.md, ABR : .ai/templates/templates/app/docs/dev-abr.md, IA : .ai/templates/templates/app/docs/dev-ia.md, FD : .ai/templates/templates/app/docs/dev-fd.md
      - test 코드 생성 시 'Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다'를 추가한다.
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

## 개발환경 (01)

### 현재 상태 점검
이름 : TASK-01010101
상태 : TODO
목표 : 
    - docs/dev-env/check-plan.md C-01 ~ C-40을 읽기 전용 명령으로 점검하고 `TASKS/TASK-01010101/current-state.md`에 결과(정상/없음/버전 불일치/확인 불가+이유)와 이후 TASK별 "설치 필요/확인만"을 기록한다. 설치·설정 변경은 하지 않는다.
    - 기준 문서 : docs/dev-env/setup-tasks.md 1절, docs/dev-env/verification.md, docs/dev-env/check-plan.md
    - OQ-DEVENV-001(Docker·Compose 버전 기록), OQ-DEVENV-006(arm64 여부), OQ-TEST-009(Docker OSType linux, C-13) 점검 결과를 기록한다.
    - 버전은 docs/dev-env/toolchain.md·platform-sdks.md·deploy-tools.md의 값을 쓴다. 다른 버전이 필요하면 문서를 먼저 고치고 사유를 report.md에 남긴다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. docs/dev-env/check-plan.md C-01 ~ C-40의 판정 기준으로 모든 항목을 판정하고 결과를 current-state.md와 report.md에 기록한다.
    2. 모든 점검 항목의 상태가 기록되어 있고 민감정보가 없다.
    3. 설치·설정 결과가 설계와 다르면 docs/dev-env/의 해당 문서를 수정한다.
    4. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-01010101/에 저장한다.
의존 : [TASK-00000015]

### Git·Git Bash 설정
이름 : TASK-01020101
상태 : TODO
목표 : 
    - Git for Windows 2.56.1(필요 시) 설치, Repository 단위 `core.autocrlf=false`, `core.longpaths=true`, Git Bash 도구 확인. `user.name`·`user.email` 전역 설정은 사용자가 한다 (setup-tasks.md 4절).
    - 기준 문서 : docs/dev-env/setup-tasks.md 1절, docs/dev-env/verification.md, docs/dev-env/check-plan.md
    - 설치 전 `TASKS/TASK-01010101/current-state.md`를 확인해 `정상` 항목은 확인 명령만 다시 실행하고 넘어간다.
    - 설치·PATH(사용자 환경 변수)·OS 기능 변경은 사용자 단위 설치만 Agent가 하며, 설치마다 실행 전 사용자 확인을 받는다. 관리자 권한·OS 기능·재부팅이 필요한 단계는 사용자에게 요청하고 결과를 기다린다 (WA-81, Q-101).
    - 버전은 docs/dev-env/toolchain.md·platform-sdks.md·deploy-tools.md의 값을 쓴다. 다른 버전이 필요하면 문서를 먼저 고치고 사유를 report.md에 남긴다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. docs/dev-env/verification.md V-DEV-02 검증을 통과하고 결과(명령·종료 코드·버전)를 report.md에 기록한다.
    2. 설치·설정 결과가 설계와 다르면 docs/dev-env/의 해당 문서를 수정한다.
    3. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-01020101/에 저장한다.
의존 : [TASK-01010101]

### PowerShell 7.6 LTS
이름 : TASK-01020102
상태 : TODO
목표 : 
    - PowerShell 7.6.11 설치(필요 시).
    - 기준 문서 : docs/dev-env/setup-tasks.md 1절, docs/dev-env/verification.md, docs/dev-env/check-plan.md
    - 설치 전 `TASKS/TASK-01010101/current-state.md`를 확인해 `정상` 항목은 확인 명령만 다시 실행하고 넘어간다.
    - 설치·PATH(사용자 환경 변수)·OS 기능 변경은 사용자 단위 설치만 Agent가 하며, 설치마다 실행 전 사용자 확인을 받는다. 관리자 권한·OS 기능·재부팅이 필요한 단계는 사용자에게 요청하고 결과를 기다린다 (WA-81, Q-101).
    - 버전은 docs/dev-env/toolchain.md·platform-sdks.md·deploy-tools.md의 값을 쓴다. 다른 버전이 필요하면 문서를 먼저 고치고 사유를 report.md에 남긴다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. docs/dev-env/verification.md V-DEV-01 검증을 통과하고 결과(명령·종료 코드·버전)를 report.md에 기록한다.
    2. 설치·설정 결과가 설계와 다르면 docs/dev-env/의 해당 문서를 수정한다.
    3. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-01020102/에 저장한다.
의존 : [TASK-01010101]

### uv·Python 3.14.11
이름 : TASK-01020201
상태 : TODO
목표 : 
    - uv 0.13.14 설치, `uv python install 3.14.11`.
    - 기준 문서 : docs/dev-env/setup-tasks.md 1절, docs/dev-env/verification.md, docs/dev-env/check-plan.md
    - 설치 전 `TASKS/TASK-01010101/current-state.md`를 확인해 `정상` 항목은 확인 명령만 다시 실행하고 넘어간다.
    - 설치·PATH(사용자 환경 변수)·OS 기능 변경은 사용자 단위 설치만 Agent가 하며, 설치마다 실행 전 사용자 확인을 받는다. 관리자 권한·OS 기능·재부팅이 필요한 단계는 사용자에게 요청하고 결과를 기다린다 (WA-81, Q-101).
    - 버전은 docs/dev-env/toolchain.md·platform-sdks.md·deploy-tools.md의 값을 쓴다. 다른 버전이 필요하면 문서를 먼저 고치고 사유를 report.md에 남긴다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. docs/dev-env/verification.md V-DEV-03 검증을 통과하고 결과(명령·종료 코드·버전)를 report.md에 기록한다.
    2. 설치·설정 결과가 설계와 다르면 docs/dev-env/의 해당 문서를 수정한다.
    3. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-01020201/에 저장한다.
의존 : [TASK-01010101]

### Repository 기본 구조·Editor 설정
이름 : TASK-01030101
상태 : TODO
목표 : 
    - `.editorconfig`, `.gitattributes`, `.gitignore` 보강(configuration.md 4절), `.vscode/extensions.json`·`settings.json`, `*.sh` 줄바꿈·실행 비트 정리, `src/script/dev/dev.ps1`·`dev.sh` 표준 명령 진입점 골격(toolchain.md 6절).
    - 기준 문서 : docs/dev-env/setup-tasks.md 1절, docs/dev-env/verification.md, docs/dev-env/check-plan.md
    - 설치 전 `TASKS/TASK-01010101/current-state.md`를 확인해 `정상` 항목은 확인 명령만 다시 실행하고 넘어간다.
    - 설치·PATH(사용자 환경 변수)·OS 기능 변경은 사용자 단위 설치만 Agent가 하며, 설치마다 실행 전 사용자 확인을 받는다. 관리자 권한·OS 기능·재부팅이 필요한 단계는 사용자에게 요청하고 결과를 기다린다 (WA-81, Q-101).
    - 버전은 docs/dev-env/toolchain.md·platform-sdks.md·deploy-tools.md의 값을 쓴다. 다른 버전이 필요하면 문서를 먼저 고치고 사유를 report.md에 남긴다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. docs/dev-env/verification.md V-DEV-42, V-DEV-43 검증을 통과하고 결과(명령·종료 코드·버전)를 report.md에 기록한다.
    2. `dev.ps1 -Help`가 종료 코드 0으로 끝난다.
    3. 설치·설정 결과가 설계와 다르면 docs/dev-env/의 해당 문서를 수정한다.
    4. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-01030101/에 저장한다.
의존 : [TASK-01020101, TASK-01020102]

### backend 의존성 선언·uv.lock 확정
이름 : TASK-01030201
상태 : TODO
목표 : 
    - `src/backend/pyproject.toml`(technology-stack.md 1절 Runtime 의존성 + dev group : toolchain.md 2절), `.python-version`, `uv lock`, 최소 Package `bapsimlog/__init__.py`, 샘플 테스트 1개, import-linter 샘플 Contract. 충돌 시 Patch·Minor 조정 후 technology-stack.md 갱신.
    - 기준 문서 : docs/dev-env/setup-tasks.md 1절, docs/dev-env/verification.md, docs/dev-env/check-plan.md
    - 설치 전 `TASKS/TASK-01010101/current-state.md`를 확인해 `정상` 항목은 확인 명령만 다시 실행하고 넘어간다.
    - 설치·PATH(사용자 환경 변수)·OS 기능 변경은 사용자 단위 설치만 Agent가 하며, 설치마다 실행 전 사용자 확인을 받는다. 관리자 권한·OS 기능·재부팅이 필요한 단계는 사용자에게 요청하고 결과를 기다린다 (WA-81, Q-101).
    - 버전은 docs/dev-env/toolchain.md·platform-sdks.md·deploy-tools.md의 값을 쓴다. 다른 버전이 필요하면 문서를 먼저 고치고 사유를 report.md에 남긴다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. docs/dev-env/verification.md V-DEV-10, 20, 21, 22, 23, 34 검증을 통과하고 결과(명령·종료 코드·버전)를 report.md에 기록한다.
    2. 설치·설정 결과가 설계와 다르면 docs/dev-env/의 해당 문서를 수정한다.
    3. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-01030201/에 저장한다.
의존 : [TASK-01020201, TASK-01030101]

### mobile Flutter 골격·pubspec.lock 확정
이름 : TASK-01030301
상태 : TODO
목표 : 
    - `flutter create --org <역도메인 임시 값> --project-name bapsimlog --platforms android,ios src/mobile`, `pubspec.yaml`(technology-stack.md 2절 정확한 버전), `flutter pub get` → `pubspec.lock`, Android compileSdk·targetSdk 36, AGP 8.9.1 / Gradle 8.12 / Kotlin 2.1.0, `analysis_options.yaml`, 샘플 Widget 테스트·`integration_test/smoke_test.dart` 1개.
    - 기준 문서 : docs/dev-env/setup-tasks.md 1절, docs/dev-env/verification.md, docs/dev-env/check-plan.md
    - OQ-DEVENV-002(minSdk 21 시작, Plugin 요구 시 상향·NFR-COMP 문서·WA-03 비고 갱신), OQ-DEVENV-003(AGP 경고·실패 시 8.7.3), OQ-DEVENV-004(역도메인 임시 값 — WA-56 Domain 확정 시 applicationId·Bundle ID 변경, Store 등록 전 확정 필요)를 처리하고 결과를 report.md에 기록한다.
    - 설치 전 `TASKS/TASK-01010101/current-state.md`를 확인해 `정상` 항목은 확인 명령만 다시 실행하고 넘어간다.
    - 설치·PATH(사용자 환경 변수)·OS 기능 변경은 사용자 단위 설치만 Agent가 하며, 설치마다 실행 전 사용자 확인을 받는다. 관리자 권한·OS 기능·재부팅이 필요한 단계는 사용자에게 요청하고 결과를 기다린다 (WA-81, Q-101).
    - 버전은 docs/dev-env/toolchain.md·platform-sdks.md·deploy-tools.md의 값을 쓴다. 다른 버전이 필요하면 문서를 먼저 고치고 사유를 report.md에 남긴다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. docs/dev-env/verification.md V-DEV-24, 25, 26, 36 검증을 통과하고 결과(명령·종료 코드·버전)를 report.md에 기록한다.
    2. 설치·설정 결과가 설계와 다르면 docs/dev-env/의 해당 문서를 수정한다.
    3. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-01030301/에 저장한다.
의존 : [TASK-01030101, TASK-05020101]

### 설정 파일 점검·env Key 검사 Script
이름 : TASK-01040101
상태 : TODO
목표 : 
    - `Tools/dev-env/check-env-keys.ps1` 작성(configuration.md 5절), `src/env.example`·`src/env.sandbox`에 `DEV_*` Key 추가, Agent 범위 env 검사. 사용자에게 `-IncludeUserEnv` 실행을 요청한다 (V-DEV-41은 사용자 결과 회신).
    - 기준 문서 : docs/dev-env/setup-tasks.md 1절, docs/dev-env/verification.md, docs/dev-env/check-plan.md
    - 설치 전 `TASKS/TASK-01010101/current-state.md`를 확인해 `정상` 항목은 확인 명령만 다시 실행하고 넘어간다.
    - 설치·PATH(사용자 환경 변수)·OS 기능 변경은 사용자 단위 설치만 Agent가 하며, 설치마다 실행 전 사용자 확인을 받는다. 관리자 권한·OS 기능·재부팅이 필요한 단계는 사용자에게 요청하고 결과를 기다린다 (WA-81, Q-101).
    - 버전은 docs/dev-env/toolchain.md·platform-sdks.md·deploy-tools.md의 값을 쓴다. 다른 버전이 필요하면 문서를 먼저 고치고 사유를 report.md에 남긴다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. docs/dev-env/verification.md V-DEV-40, (사용자) V-DEV-41 검증을 통과하고 결과(명령·종료 코드·버전)를 report.md에 기록한다.
    2. 설치·설정 결과가 설계와 다르면 docs/dev-env/의 해당 문서를 수정한다.
    3. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-01040101/에 저장한다.
의존 : [TASK-01030101]

### 테스트 도구 확인
이름 : TASK-01050101
상태 : TODO
목표 : 
    - dev group 도구(pytest-timeout 2.4.0, pip-audit 2.10.1 포함) 실행 확인, testcontainers 샘플 1개, mobile 샘플 테스트 실행 확인. Suite·Reporter 코드는 만들지 않는다 (82-01-01 TASK-82010101).
    - 기준 문서 : docs/dev-env/setup-tasks.md 1절, docs/dev-env/verification.md, docs/dev-env/check-plan.md
    - 설치 전 `TASKS/TASK-01010101/current-state.md`를 확인해 `정상` 항목은 확인 명령만 다시 실행하고 넘어간다.
    - 설치·PATH(사용자 환경 변수)·OS 기능 변경은 사용자 단위 설치만 Agent가 하며, 설치마다 실행 전 사용자 확인을 받는다. 관리자 권한·OS 기능·재부팅이 필요한 단계는 사용자에게 요청하고 결과를 기다린다 (WA-81, Q-101).
    - 버전은 docs/dev-env/toolchain.md·platform-sdks.md·deploy-tools.md의 값을 쓴다. 다른 버전이 필요하면 문서를 먼저 고치고 사유를 report.md에 남긴다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. docs/dev-env/verification.md V-DEV-10, 34, 35, 36 검증을 통과하고 결과(명령·종료 코드·버전)를 report.md에 기록한다.
    2. 설치·설정 결과가 설계와 다르면 docs/dev-env/의 해당 문서를 수정한다.
    3. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-01050101/에 저장한다.
의존 : [TASK-01030201, TASK-01030301, TASK-05010101]

### 정적·보안 검사 도구·Commit Hook
이름 : TASK-01050201
상태 : TODO
목표 : 
    - ShellCheck 0.12.0, PSScriptAnalyzer 1.25.0, Trivy 0.77.0, osv-scanner 2.7.1, gitleaks 8.30.1 설치(`%LOCALAPPDATA%\bapsimlog-tools\bin`, Checksum 확인), `.gitleaks.toml`, `.githooks/pre-commit`, `core.hooksPath`, 기존 배포·운영 Script ShellCheck·PSScriptAnalyzer 실행 결과 기록.
    - 기준 문서 : docs/dev-env/setup-tasks.md 1절, docs/dev-env/verification.md, docs/dev-env/check-plan.md
    - OQ-DEVENV-007(출시 2주 이내 도구 — 오류 시 직전 Minor), OQ-DEPLOY-003·OQ-SECARCH-004(도구 확정, WA-73) 상태를 해당 문서에서 Closed로 갱신한다.
    - 설치 전 `TASKS/TASK-01010101/current-state.md`를 확인해 `정상` 항목은 확인 명령만 다시 실행하고 넘어간다.
    - 설치·PATH(사용자 환경 변수)·OS 기능 변경은 사용자 단위 설치만 Agent가 하며, 설치마다 실행 전 사용자 확인을 받는다. 관리자 권한·OS 기능·재부팅이 필요한 단계는 사용자에게 요청하고 결과를 기다린다 (WA-81, Q-101).
    - 버전은 docs/dev-env/toolchain.md·platform-sdks.md·deploy-tools.md의 값을 쓴다. 다른 버전이 필요하면 문서를 먼저 고치고 사유를 report.md에 남긴다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. docs/dev-env/verification.md V-DEV-09, 28, 37, 38 검증을 통과하고 결과(명령·종료 코드·버전)를 report.md에 기록한다.
    2. 설치·설정 결과가 설계와 다르면 docs/dev-env/의 해당 문서를 수정한다.
    3. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-01050201/에 저장한다.
의존 : [TASK-01020101, TASK-01020102]

### 환경 준비 완료 검증
이름 : TASK-01090101
상태 : TODO
목표 : 
    - `Tools/dev-env/check-dev-env.ps1` 작성·실행, 결과 `TASKS/TASK-01090101/dev-env-check.md`, verification.md 3절 판정, 사용자 대기 항목(05030201, 05040101, 05050101) 정리.
    - 기준 문서 : docs/dev-env/setup-tasks.md 1절, docs/dev-env/verification.md, docs/dev-env/check-plan.md
    - 설치 전 `TASKS/TASK-01010101/current-state.md`를 확인해 `정상` 항목은 확인 명령만 다시 실행하고 넘어간다.
    - 설치·PATH(사용자 환경 변수)·OS 기능 변경은 사용자 단위 설치만 Agent가 하며, 설치마다 실행 전 사용자 확인을 받는다. 관리자 권한·OS 기능·재부팅이 필요한 단계는 사용자에게 요청하고 결과를 기다린다 (WA-81, Q-101).
    - 버전은 docs/dev-env/toolchain.md·platform-sdks.md·deploy-tools.md의 값을 쓴다. 다른 버전이 필요하면 문서를 먼저 고치고 사유를 report.md에 남긴다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. docs/dev-env/verification.md verification.md 3절 "개발 시작 가능"·"Android" 판정 검증을 통과하고 결과(명령·종료 코드·버전)를 report.md에 기록한다.
    2. verification.md 3절 "개발 시작 가능"·"Android" 판정이 PASS다 (사용자 TASK 05030201·05040101·05050101은 SKIP 허용).
    3. 설치·설정 결과가 설계와 다르면 docs/dev-env/의 해당 문서를 수정한다.
    4. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-01090101/에 저장한다.
의존 : [TASK-01020101, TASK-01020102, TASK-01020201, TASK-01030101, TASK-01030201, TASK-01030301, TASK-01040101, TASK-01050101, TASK-01050201, TASK-05010101, TASK-05010201, TASK-05020101, TASK-05020201, TASK-05030101]

## 외부 툴 설정 (05)

### Docker Desktop 점검·외부 Image Digest 고정
이름 : TASK-05010101
상태 : TODO
목표 : 
    - Docker Engine 29.x·Linux Container·WSL2 확인(설치·설정 변경은 사용자 승인), `caddy:2.11.9-alpine`·`postgres:18.7-trixie`·`axllent/mailpit:v1.35.0`·`python:3.14.11-slim-trixie` `linux/amd64` Digest 확인 → `deploy.conf` `EDGE_IMAGE_DIGEST`·`DB_IMAGE_DIGEST` 기입, technology-stack.md 개발 PC 버전 갱신.
    - 기준 문서 : docs/dev-env/setup-tasks.md 1절, docs/dev-env/verification.md, docs/dev-env/check-plan.md
    - OQ-DEPLOY-004(외부 Image Digest), OQ-DEVENV-001(문서 버전 기록 갱신)을 처리한다.
    - 설치 전 `TASKS/TASK-01010101/current-state.md`를 확인해 `정상` 항목은 확인 명령만 다시 실행하고 넘어간다.
    - 설치·PATH(사용자 환경 변수)·OS 기능 변경은 사용자 단위 설치만 Agent가 하며, 설치마다 실행 전 사용자 확인을 받는다. 관리자 권한·OS 기능·재부팅이 필요한 단계는 사용자에게 요청하고 결과를 기다린다 (WA-81, Q-101).
    - 버전은 docs/dev-env/toolchain.md·platform-sdks.md·deploy-tools.md의 값을 쓴다. 다른 버전이 필요하면 문서를 먼저 고치고 사유를 report.md에 남긴다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. docs/dev-env/verification.md V-DEV-04, 46 검증을 통과하고 결과(명령·종료 코드·버전)를 report.md에 기록한다.
    2. 설치·설정 결과가 설계와 다르면 docs/dev-env/의 해당 문서를 수정한다.
    3. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-05010101/에 저장한다.
의존 : [TASK-01010101]

### dev Local Server
이름 : TASK-05010201
상태 : TODO
목표 : 
    - `src/deploy/compose.dev.yaml`(db, mailpit — Compose v1 호환 문법), `src/script/dev/services.ps1`(up/down/reset/status/seed), `src/.dev/` Git 제외, DB Role 초기화(배포 `db` 초기화 Script 재사용).
    - 기준 문서 : docs/dev-env/setup-tasks.md 1절, docs/dev-env/verification.md, docs/dev-env/check-plan.md
    - OQ-DEVENV-005(dev 비밀번호 `src/.dev/dev.secrets.env`, Git 제외)를 따른다.
    - 설치 전 `TASKS/TASK-01010101/current-state.md`를 확인해 `정상` 항목은 확인 명령만 다시 실행하고 넘어간다.
    - 설치·PATH(사용자 환경 변수)·OS 기능 변경은 사용자 단위 설치만 Agent가 하며, 설치마다 실행 전 사용자 확인을 받는다. 관리자 권한·OS 기능·재부팅이 필요한 단계는 사용자에게 요청하고 결과를 기다린다 (WA-81, Q-101).
    - 버전은 docs/dev-env/toolchain.md·platform-sdks.md·deploy-tools.md의 값을 쓴다. 다른 버전이 필요하면 문서를 먼저 고치고 사유를 report.md에 남긴다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. docs/dev-env/verification.md V-DEV-30, 32, 33 (V-DEV-31은 backend 골격 이후) 검증을 통과하고 결과(명령·종료 코드·버전)를 report.md에 기록한다.
    2. 설치·설정 결과가 설계와 다르면 docs/dev-env/의 해당 문서를 수정한다.
    3. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-05010201/에 저장한다.
의존 : [TASK-01030101, TASK-01040101, TASK-05010101]

### JDK 17·Android SDK·Flutter 3.32.0
이름 : TASK-05020101
상태 : TODO
목표 : 
    - Temurin 17, Android cmdline-tools·platform 36·build-tools 36.0.0·platform-tools·emulator, Flutter 3.32.0 Zip 설치, 사용자 환경 변수(`JAVA_HOME`, `ANDROID_HOME`, PATH), `flutter config --no-analytics`. Android SDK License 동의는 사용자가 한다.
    - 기준 문서 : docs/dev-env/setup-tasks.md 1절, docs/dev-env/verification.md, docs/dev-env/check-plan.md
    - 설치 전 `TASKS/TASK-01010101/current-state.md`를 확인해 `정상` 항목은 확인 명령만 다시 실행하고 넘어간다.
    - 설치·PATH(사용자 환경 변수)·OS 기능 변경은 사용자 단위 설치만 Agent가 하며, 설치마다 실행 전 사용자 확인을 받는다. 관리자 권한·OS 기능·재부팅이 필요한 단계는 사용자에게 요청하고 결과를 기다린다 (WA-81, Q-101).
    - 버전은 docs/dev-env/toolchain.md·platform-sdks.md·deploy-tools.md의 값을 쓴다. 다른 버전이 필요하면 문서를 먼저 고치고 사유를 report.md에 남긴다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. docs/dev-env/verification.md V-DEV-05, 06, 07 검증을 통과하고 결과(명령·종료 코드·버전)를 report.md에 기록한다.
    2. 설치·설정 결과가 설계와 다르면 docs/dev-env/의 해당 문서를 수정한다.
    3. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-05020101/에 저장한다.
의존 : [TASK-01010101]

### Android Emulator
이름 : TASK-05020201
상태 : TODO
목표 : 
    - System Image API 36·30 (x86_64), AVD `bapsimlog-api36`·`bapsimlog-api30`, 골격 App 실행. WHPX 활성화는 사용자가 관리자 권한으로 한다 (WA-81).
    - 기준 문서 : docs/dev-env/setup-tasks.md 1절, docs/dev-env/verification.md, docs/dev-env/check-plan.md
    - 설치 전 `TASKS/TASK-01010101/current-state.md`를 확인해 `정상` 항목은 확인 명령만 다시 실행하고 넘어간다.
    - 설치·PATH(사용자 환경 변수)·OS 기능 변경은 사용자 단위 설치만 Agent가 하며, 설치마다 실행 전 사용자 확인을 받는다. 관리자 권한·OS 기능·재부팅이 필요한 단계는 사용자에게 요청하고 결과를 기다린다 (WA-81, Q-101).
    - 버전은 docs/dev-env/toolchain.md·platform-sdks.md·deploy-tools.md의 값을 쓴다. 다른 버전이 필요하면 문서를 먼저 고치고 사유를 report.md에 남긴다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. docs/dev-env/verification.md V-DEV-08, 27 검증을 통과하고 결과(명령·종료 코드·버전)를 report.md에 기록한다.
    2. 설치·설정 결과가 설계와 다르면 docs/dev-env/의 해당 문서를 수정한다.
    3. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-05020201/에 저장한다.
의존 : [TASK-05020101, TASK-01030301]

### 배포 도구 확인
이름 : TASK-05030101
상태 : TODO
목표 : 
    - OpenSSH·Git Bash 도구·age 1.4.0 확인·설치, `build-package.ps1 -DryRun` 사전 확인, 임시 Image amd64 Build, Trivy Scan 실행, 모든 배포·운영 Script `--help`.
    - 기준 문서 : docs/dev-env/setup-tasks.md 1절, docs/dev-env/verification.md, docs/dev-env/check-plan.md
    - 설치 전 `TASKS/TASK-01010101/current-state.md`를 확인해 `정상` 항목은 확인 명령만 다시 실행하고 넘어간다.
    - 설치·PATH(사용자 환경 변수)·OS 기능 변경은 사용자 단위 설치만 Agent가 하며, 설치마다 실행 전 사용자 확인을 받는다. 관리자 권한·OS 기능·재부팅이 필요한 단계는 사용자에게 요청하고 결과를 기다린다 (WA-81, Q-101).
    - 버전은 docs/dev-env/toolchain.md·platform-sdks.md·deploy-tools.md의 값을 쓴다. 다른 버전이 필요하면 문서를 먼저 고치고 사유를 report.md에 남긴다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. docs/dev-env/verification.md V-DEV-11, 45, 46, 47, 49 검증을 통과하고 결과(명령·종료 코드·버전)를 report.md에 기록한다.
    2. 설치·설정 결과가 설계와 다르면 docs/dev-env/의 해당 문서를 수정한다.
    3. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-05030101/에 저장한다.
의존 : [TASK-01020201, TASK-01050201, TASK-05010101]

### Test Host SSH 별칭 등록
이름 : TASK-05030201
상태 : TODO
목표 : 
    - **[사용자 수행]** 사용자가 `Tools/setup-ssh/make-ssh.ps1`로 Test Host Key 로그인을 설정하고(WA-72, OQ-DEPLOY-008 Key 인증 전용) `src/env.test` `DEPLOY_HOST`에 SSH 별칭을 기입한다. Agent는 `preflight.sh --env env.test` 확인만 한다. Stage·Pub 별칭은 사용자가 필요할 때 한다. 주소·계정은 Agent에게 전달하지 않는다.
    - 기준 문서 : docs/dev-env/setup-tasks.md 1절, docs/dev-env/verification.md, docs/dev-env/check-plan.md
    - 설치 전 `TASKS/TASK-01010101/current-state.md`를 확인해 `정상` 항목은 확인 명령만 다시 실행하고 넘어간다.
    - 설치·PATH(사용자 환경 변수)·OS 기능 변경은 사용자 단위 설치만 Agent가 하며, 설치마다 실행 전 사용자 확인을 받는다. 관리자 권한·OS 기능·재부팅이 필요한 단계는 사용자에게 요청하고 결과를 기다린다 (WA-81, Q-101).
    - 버전은 docs/dev-env/toolchain.md·platform-sdks.md·deploy-tools.md의 값을 쓴다. 다른 버전이 필요하면 문서를 먼저 고치고 사유를 report.md에 남긴다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. docs/dev-env/verification.md V-DEV-48 검증을 통과하고 결과(명령·종료 코드·버전)를 report.md에 기록한다.
    2. 설치·설정 결과가 설계와 다르면 docs/dev-env/의 해당 문서를 수정한다.
    3. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-05030201/에 저장한다.
의존 : [TASK-05030101]

### iOS Build 환경 (사용자 Mac)
이름 : TASK-05040101
상태 : TODO
목표 : 
    - **[사용자 수행]** 사용자가 Mac에 macOS ≥ 15.6, Xcode 26.x, Flutter 3.32.0, CocoaPods 1.16.2를 준비하고 저장소 Clone 후 골격 iOS Simulator Build를 확인한다 (WA-65). Flutter 3.32.0 + Xcode 26 호환을 먼저 시험하고 실패하면 Flutter 상향을 ADR 변경으로 처리한다 (WA-80, Q-100). Agent는 절차 문서만 작성한다.
    - 기준 문서 : docs/dev-env/setup-tasks.md 1절, docs/dev-env/verification.md, docs/dev-env/check-plan.md
    - 설치 전 `TASKS/TASK-01010101/current-state.md`를 확인해 `정상` 항목은 확인 명령만 다시 실행하고 넘어간다.
    - 설치·PATH(사용자 환경 변수)·OS 기능 변경은 사용자 단위 설치만 Agent가 하며, 설치마다 실행 전 사용자 확인을 받는다. 관리자 권한·OS 기능·재부팅이 필요한 단계는 사용자에게 요청하고 결과를 기다린다 (WA-81, Q-101).
    - 버전은 docs/dev-env/toolchain.md·platform-sdks.md·deploy-tools.md의 값을 쓴다. 다른 버전이 필요하면 문서를 먼저 고치고 사유를 report.md에 남긴다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. docs/dev-env/verification.md V-DEV-50, 51, 52 검증을 통과하고 결과(명령·종료 코드·버전)를 report.md에 기록한다.
    2. 설치·설정 결과가 설계와 다르면 docs/dev-env/의 해당 문서를 수정한다.
    3. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-05040101/에 저장한다.
의존 : [TASK-01030301]

### 외부 Console·계정 준비
이름 : TASK-05050101
상태 : TODO
목표 : 
    - **[사용자 수행]** 사용자가 setup-tasks.md 4절 체크리스트를 수행한다 : Apple Developer·App Store Connect, Google Play Console(내부 테스트 트랙), Google Cloud OAuth Client(Android SHA-1·iOS·Web), Sign in with Apple(Services ID·Key), Kakao Developers(Native App Key·키 해시·Admin Key), AI Provider Test Key(WA-59), SMTP 발송 계정(Test, WA-60), Android Upload Key, Backup age Key(공개 Key → `src/config/backup-recipient.test.pub`). 공개 값은 env.test, Secret은 env.test.local에 사용자가 넣는다. Agent는 Key 존재 여부만 확인한다.
    - 기준 문서 : docs/dev-env/setup-tasks.md 1절, docs/dev-env/verification.md, docs/dev-env/check-plan.md
    - OQ-DEVENV-004·OQ-DEPLOY-009(WA-56 Domain·Bundle ID 확정 전 Store 등록 금지)를 확인한다.
    - 설치 전 `TASKS/TASK-01010101/current-state.md`를 확인해 `정상` 항목은 확인 명령만 다시 실행하고 넘어간다.
    - 설치·PATH(사용자 환경 변수)·OS 기능 변경은 사용자 단위 설치만 Agent가 하며, 설치마다 실행 전 사용자 확인을 받는다. 관리자 권한·OS 기능·재부팅이 필요한 단계는 사용자에게 요청하고 결과를 기다린다 (WA-81, Q-101).
    - 버전은 docs/dev-env/toolchain.md·platform-sdks.md·deploy-tools.md의 값을 쓴다. 다른 버전이 필요하면 문서를 먼저 고치고 사유를 report.md에 남긴다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. docs/dev-env/verification.md V-DEV-53, V-DEV-40 검증을 통과하고 결과(명령·종료 코드·버전)를 report.md에 기록한다.
    2. 설치·설정 결과가 설계와 다르면 docs/dev-env/의 해당 문서를 수정한다.
    3. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-05050101/에 저장한다.
의존 : [TASK-01030301]

## 10-01 설정 FD

### Configuration (CF-01) - FD (backend)
이름 : TASK-10010401
상태 : TODO
목표 : 
    - 공통 기반 기능 10-01 Configuration (CF-01)의 FD(backend)를 구현한다 : pydantic-settings Loader(`infrastructure/config`), 필수 값·형식 Fail Fast(값 미출력), Composition Root 골격(`bapsimlog/main`), `src/env.example`·`src/env.sandbox`에 common-foundation.md 1절·dependencies.md 4.2절 Key와 설명 추가 (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-APP-020, CTRL-SECRET-005, CTRL-NET-006, CTRL-DATA-010, CTRL-SUPPLY-008
    - OQ-TEST-010 : 외부 발송 차단 Flag·`AI_FAKE_LATENCY_MS` Key 이름을 확정하고 docs/test/test-environment.md 2.2절을 맞춘다.
    - OQ-DEPLOY-011 : `SNS_APPLE_PRIVATE_KEY_B64`(Base64 환경 변수) Decode를 Loader에 구현한다.
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-APP-020 : Unit (위반 조합별 기동 실패)
    4. 보안 통제 검증 CTRL-SECRET-005 : Unit (Settings `repr`에 값 없음) + 운영 Script 테스트 (`--dry-run` 출력 검색) (TEST-SEC-041)
    5. 보안 통제 검증 CTRL-NET-006 : Unit (Settings 검증 : pub + off → 실패) + 빌드 검사 (CTRL-CLIENT-004와 함께)
    6. 보안 통제 검증 CTRL-DATA-010 : Unit (Flag 켜면 Mail·AI·Unlink Gateway 호출 0건) + 운영 점검
    7. 보안 통제 검증 CTRL-SUPPLY-008 : 운영 Script 테스트 (변경 후 기록에 Key·전후 값) (TEST-SEC-040)
    8. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    9. 이 TASK에서 생성한 Test를 모두 통과한다.
    10. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10010401/에 저장한다.
의존 : [TASK-82010201, TASK-82010301]

### Configuration (CF-01) - FD (mobile)
이름 : TASK-10010402
상태 : TODO
목표 : 
    - 공통 기반 기능 10-01 Configuration (CF-01)의 FD(mobile)를 구현한다 : `--dart-define` 값(API 기본 주소, 환경 이름, SNS 공개 Client ID) 읽기, Flavor(내부 테스트 평문 허용 여부) 구성, Secret 미포함 (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-SECRET-004
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. Widget 테스트와 `integration_test`(`device` Suite) 시나리오를 작성하고 mobile `fd` Tag 테스트가 통과한다. iOS 실행 확인은 사용자 Mac(WA-65, PLT-03)에서 하므로 이 TASK는 Android Emulator·Widget 테스트로 완료한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-SECRET-004 : 빌드 검사 (TEST-SEC-030)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10010402/에 저장한다.
의존 : [TASK-82010201, TASK-82010301]

## 10-02 Logging ABR

### Logging (CF-02) - ABR (backend)
이름 : TASK-10020201
상태 : TODO
목표 : 
    - 공통 기반 기능 10-02 Logging (CF-02)의 ABR(backend)를 구현한다 : `AppLogger` Port(이벤트 이름 + 허용 Field만 받는 Method) (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-LOG-004
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-LOG-004 : Unit (Processor) + E2E (대표 Scenario 후 Log 검색 0건) (TEST-SEC-041, 023)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10020201/에 저장한다.
의존 : [TASK-10010401]

### Logging (CF-02) - ABR (mobile)
이름 : TASK-10020202
상태 : TODO
목표 : 
    - 공통 기반 기능 10-02 Logging (CF-02)의 ABR(mobile)를 구현한다 : mobile `AppLogger` Port (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-CLIENT-009
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-CLIENT-009 : 정적 검사 (Lint) + Unit (`AppLogger` 허용 Field)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10020202/에 저장한다.
의존 : [TASK-10010402]

## 10-02 Logging FD

### Logging (CF-02) - FD (backend)
이름 : TASK-10020401
상태 : TODO
목표 : 
    - 공통 기반 기능 10-02 Logging (CF-02)의 FD(backend)를 구현한다 : structlog JSON 한 줄 Log, 공통 Field, 금지 Key Masking Processor, Level 기준 (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-LOG-004
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-LOG-004 : Unit (Processor) + E2E (대표 Scenario 후 Log 검색 0건) (TEST-SEC-041, 023)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10020401/에 저장한다.
의존 : [TASK-10020201]

### Logging (CF-02) - FD (mobile)
이름 : TASK-10020402
상태 : TODO
목표 : 
    - 공통 기반 기능 10-02 Logging (CF-02)의 FD(mobile)를 구현한다 : Debug Build Console 전용 Logger, Release Build Log 출력 없음 (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-CLIENT-009
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. Widget 테스트와 `integration_test`(`device` Suite) 시나리오를 작성하고 mobile `fd` Tag 테스트가 통과한다. iOS 실행 확인은 사용자 Mac(WA-65, PLT-03)에서 하므로 이 TASK는 Android Emulator·Widget 테스트로 완료한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-CLIENT-009 : 정적 검사 (Lint) + Unit (`AppLogger` 허용 Field)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10020402/에 저장한다.
의존 : [TASK-10020202]

## 10-03 오류처리 EBR

### Error Handling·Validation (CF-03, CF-05) - EBR (backend)
이름 : TASK-10030101
상태 : TODO
목표 : 
    - 공통 기반 기능 10-03 Error Handling·Validation (CF-03, CF-05)의 EBR(backend)를 구현한다 : `DomainError` 기반 Class와 EBR 불변 조건 오류 형식 (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10030101/에 저장한다.
의존 : [TASK-10010401]

## 10-03 오류처리 ABR

### Error Handling·Validation (CF-03, CF-05) - ABR (backend)
이름 : TASK-10030201
상태 : TODO
목표 : 
    - 공통 기반 기능 10-03 Error Handling·Validation (CF-03, CF-05)의 ABR(backend)를 구현한다 : `ApplicationError` 코드 체계(분류·HTTP 대응은 api-catalog.md 4절 확정표) (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - OQ-FEAT-005 : common-foundation.md 3.1절 오류 코드 예시와 docs/domain/business-rules.md 8절을 api-catalog.md 4절 확정 코드(`CONSENT_RENEWAL_REQUIRED`, `CORRECTION_PREVIEW_REQUIRED`, `WEB_VERIFICATION_INVALID` 포함)로 맞춘다.
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. OQ-FEAT-005 문서 동기화 결과(바꾼 코드 목록)가 report.md에 있고 api-catalog.md 4절과 코드 상수가 일치하는 Contract 테스트가 통과한다.
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10030201/에 저장한다.
의존 : [TASK-10030101]

## 10-03 오류처리 IA

### Error Handling·Validation (CF-03, CF-05) - IA (backend)
이름 : TASK-10030301
상태 : TODO
목표 : 
    - 공통 기반 기능 10-03 Error Handling·Validation (CF-03, CF-05)의 IA(backend)를 구현한다 : Error Mapper → RFC 9457 Problem Details(`code`, `errorId`, `fieldErrors`, `retryAfterSeconds`, `details`), Pydantic DTO 기반(`extra="forbid"`) (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-APP-001, CTRL-APP-009
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-APP-001 : Contract (경계값·위반 값·알 수 없는 Field·허용 외 Content-Type → 400/422, 저장 0건) (TEST-SEC-042, 053)
    4. 보안 통제 검증 CTRL-APP-009 : Contract (강제 예외 → 500 Body에 내부 정보 없음, errorId로 Log 연결) (TEST-SEC-047)
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10030301/에 저장한다.
의존 : [TASK-10030201]

### Error Handling·Validation (CF-03, CF-05) - IA (mobile)
이름 : TASK-10030302
상태 : TODO
목표 : 
    - 공통 기반 기능 10-03 Error Handling·Validation (CF-03, CF-05)의 IA(mobile)를 구현한다 : API 오류 코드 → mobile `ApplicationError` 변환, 입력 사전 검증 (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. API Client·DTO 변환·오류 코드 Mapping 테스트(Fake HTTP)를 작성하고 mobile `ia` Tag 테스트가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10030302/에 저장한다.
의존 : [TASK-10030301, TASK-10010402]

## 10-03 오류처리 FD

### Error Handling·Validation (CF-03, CF-05) - FD (backend)
이름 : TASK-10030401
상태 : TODO
목표 : 
    - 공통 기반 기능 10-03 Error Handling·Validation (CF-03, CF-05)의 FD(backend)를 구현한다 : FastAPI 전역 Exception Handler, 422 → 공통 오류 형식 변환, `debug=False`, `INTERNAL_ERROR` 내부 정보 미노출, errorId Log 연결 (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-APP-007, CTRL-APP-009
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-APP-007 : Contract (다른 Origin Preflight에 허용 Header 없음) (TEST-SEC-055)
    4. 보안 통제 검증 CTRL-APP-009 : Contract (강제 예외 → 500 Body에 내부 정보 없음, errorId로 Log 연결) (TEST-SEC-047)
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10030401/에 저장한다.
의존 : [TASK-10030301, TASK-10020401]

### Error Handling·Validation (CF-03, CF-05) - FD (mobile)
이름 : TASK-10030402
상태 : TODO
목표 : 
    - 공통 기반 기능 10-03 Error Handling·Validation (CF-03, CF-05)의 FD(mobile)를 구현한다 : 공통 오류 표시 Widget·Snackbar, 재시도 안내 (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. Widget 테스트와 `integration_test`(`device` Suite) 시나리오를 작성하고 mobile `fd` Tag 테스트가 통과한다. iOS 실행 확인은 사용자 Mac(WA-65, PLT-03)에서 하므로 이 TASK는 Android Emulator·Widget 테스트로 완료한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10030402/에 저장한다.
의존 : [TASK-10030302]

## 10-04 인증기반 ABR

### 인증 / 인가 기반 (CF-04) - ABR (backend)
이름 : TASK-10040201
상태 : TODO
목표 : 
    - 공통 기반 기능 10-04 인증 / 인가 기반 (CF-04)의 ABR(backend)를 구현한다 : `RequesterContext(account_id, session_id, account_status)`, `SessionAuthenticator` Port (구현은 21-06) (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTHZ-001
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTHZ-001 : Unit (ABR : Context 없으면 호출 불가) + Contract (Body에 accountId → 422) (TEST-SEC-027)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10040201/에 저장한다.
의존 : [TASK-10030201]

### 인증 / 인가 기반 (CF-04) - ABR (mobile)
이름 : TASK-10040202
상태 : TODO
목표 : 
    - 공통 기반 기능 10-04 인증 / 인가 기반 (CF-04)의 ABR(mobile)를 구현한다 : `SessionStorePort` (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10040202/에 저장한다.
의존 : [TASK-10030302]

## 10-04 인증기반 IA

### 인증 / 인가 기반 (CF-04) - IA (backend)
이름 : TASK-10040301
상태 : TODO
목표 : 
    - 공통 기반 기능 10-04 인증 / 인가 기반 (CF-04)의 IA(backend)를 구현한다 : Bearer 추출 인증 의존성, 인증 전 허용 Router 닫힌 목록(api-catalog.md 2절) (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-001, CTRL-AUTH-007, CTRL-AUTH-021, CTRL-AUTHZ-001
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-001 : Contract (등록된 모든 Route를 열거해 허용 목록과 대조, 목록 밖 무인증 요청 401) (TEST-SEC-001, 002, 024)
    4. 보안 통제 검증 CTRL-AUTH-007 : Contract (Query Credential 거부, 응답 Header) + Integration (Log 검색) (TEST-SEC-023)
    5. 보안 통제 검증 CTRL-AUTH-021 : Contract (Route 목록에 운영 기능 없음) (TEST-SEC-029) + 설계 검토
    6. 보안 통제 검증 CTRL-AUTHZ-001 : Unit (ABR : Context 없으면 호출 불가) + Contract (Body에 accountId → 422) (TEST-SEC-027)
    7. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    8. 이 TASK에서 생성한 Test를 모두 통과한다.
    9. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10040301/에 저장한다.
의존 : [TASK-10040201, TASK-10030301]

## 10-04 인증기반 FD

### 인증 / 인가 기반 (CF-04) - FD (backend)
이름 : TASK-10040401
상태 : TODO
목표 : 
    - 공통 기반 기능 10-04 인증 / 인가 기반 (CF-04)의 FD(backend)를 구현한다 : App Factory가 모든 `/api/v1` Router에 인증 의존성 기본 적용(Default Deny) (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-001
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-001 : Contract (등록된 모든 Route를 열거해 허용 목록과 대조, 목록 밖 무인증 요청 401) (TEST-SEC-001, 002, 024)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10040401/에 저장한다.
의존 : [TASK-10040301, TASK-10030401]

### 인증 / 인가 기반 (CF-04) - FD (mobile)
이름 : TASK-10040402
상태 : TODO
목표 : 
    - 공통 기반 기능 10-04 인증 / 인가 기반 (CF-04)의 FD(mobile)를 구현한다 : flutter_secure_storage 구현, Dio Interceptor(401 `SESSION_EXPIRED` 시 갱신 요청 단일화·원요청 1회 재전송·실패 시 기기 정보 삭제) (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-CLIENT-001, CTRL-CLIENT-002, CTRL-CLIENT-003
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. Widget 테스트와 `integration_test`(`device` Suite) 시나리오를 작성하고 mobile `fd` Tag 테스트가 통과한다. iOS 실행 확인은 사용자 Mac(WA-65, PLT-03)에서 하므로 이 TASK는 Android Emulator·Widget 테스트로 완료한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-CLIENT-001 : Unit (첫 실행 로직, Fake Storage) + 수동 기기 (일반 파일 검색, 재설치, Backup 제외) (TEST-SEC-063)
    4. 보안 통제 검증 CTRL-CLIENT-002 : Unit (mobile ABR : 정리 Port 호출) + 수동 기기 (TEST-SEC-064)
    5. 보안 통제 검증 CTRL-CLIENT-003 : Unit (동시 3요청 → 갱신 1회, 재전송 1회)
    6. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    7. 이 TASK에서 생성한 Test를 모두 통과한다.
    8. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10040402/에 저장한다.
의존 : [TASK-10040202, TASK-10040301]

## 10-05 Tx·시각 ABR

### Transaction·Clock / ID (CF-06, CF-07) - ABR (backend)
이름 : TASK-10050201
상태 : TODO
목표 : 
    - 공통 기반 기능 10-05 Transaction·Clock / ID (CF-06, CF-07)의 ABR(backend)를 구현한다 : `UnitOfWork`, `Clock`, `IdGenerator` Port (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10050201/에 저장한다.
의존 : [TASK-10030201]

### Transaction·Clock / ID (CF-07) - ABR (mobile)
이름 : TASK-10050202
상태 : TODO
목표 : 
    - 공통 기반 기능 10-05 Transaction·Clock / ID (CF-07)의 ABR(mobile)를 구현한다 : mobile `Clock` Port (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10050202/에 저장한다.
의존 : [TASK-10010402]

## 10-05 Tx·시각 IA

### Transaction·Clock / ID (CF-06, CF-07) - IA (backend)
이름 : TASK-10050301
상태 : TODO
목표 : 
    - 공통 기반 기능 10-05 Transaction·Clock / ID (CF-06, CF-07)의 IA(backend)를 구현한다 : Repository Gateway 기반(Parameter Binding만, 문자열 SQL 금지) (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-APP-004
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-APP-004 : 정적 검사 (Ruff `S` 규칙 : S608·S602·S603 등, ShellCheck·PSScriptAnalyzer) + Integration (SQL Injection Payload 저장 시 문자열 그대로) (TEST-SEC-043)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10050301/에 저장한다.
의존 : [TASK-10050201]

## 10-05 Tx·시각 FD

### Transaction·Clock / ID (CF-06, CF-07) - FD (backend)
이름 : TASK-10050401
상태 : TODO
목표 : 
    - 공통 기반 기능 10-05 Transaction·Clock / ID (CF-06, CF-07)의 FD(backend)를 구현한다 : SQLAlchemy AsyncSession UoW, `SystemClock`(UTC), `Uuid7Generator`, Alembic 환경과 Revision `0001_schemas_and_grants_base`(migration-plan.md 2절), `python -m bapsimlog.main.migrate upgrade|heads|current|downgrade`, `db` 초기화 Script(Role `migration_owner`·`app_rw`·`ops_readonly` 생성) (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-022
    - OQ-OPS-004·OQ-DEPLOY-005 : Role 생성 Script를 `db` 초기화(`docker-entrypoint-initdb.d`)로 구현하고 계정 이름은 WA-74(`migration_owner`, `app_rw`, `ops_readonly`)를 쓴다. Compose Mount·`PACKAGE_FILES` 변경이 필요하면 배포 문서를 함께 고친다.
    - OQ-OPS-005(일부) : `migrate` 명령 형식은 docs/operation/runbook-schema-migration.md를 따른다.
    - OQ-DB-008 : docs/architecture/data-architecture.md 1.1절 `platform` Schema의 "Idempotency 기록"을 삭제한다 (OQ-FEAT-006 결정).
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-022 : Integration (Test Host : Credential 없는 접속 거부, Application 계정 DDL 실패) (TEST-SEC-032)
    4. Migration 테스트(migration-plan.md 3절 : 빈 Database upgrade → downgrade → upgrade)가 통과한다.
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10050401/에 저장한다.
의존 : [TASK-10050301, TASK-10010401]

### Transaction·Clock / ID (CF-07) - FD (mobile)
이름 : TASK-10050402
상태 : TODO
목표 : 
    - 공통 기반 기능 10-05 Transaction·Clock / ID (CF-07)의 FD(mobile)를 구현한다 : `SystemClock`과 기기 IANA 시간대 이름 제공 Adapter (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
    - OQ-FEAT-004 : 기기 IANA 시간대 이름 획득 방법(시간대 Plugin 또는 Platform Channel)을 정하고 technology-stack.md·pubspec.yaml을 갱신한다.
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. Widget 테스트와 `integration_test`(`device` Suite) 시나리오를 작성하고 mobile `fd` Tag 테스트가 통과한다. iOS 실행 확인은 사용자 Mac(WA-65, PLT-03)에서 하므로 이 TASK는 Android Emulator·Widget 테스트로 완료한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10050402/에 저장한다.
의존 : [TASK-10050202]

## 10-06 관측 ABR

### Observability·Health (CF-08) - ABR (backend)
이름 : TASK-10060201
상태 : TODO
목표 : 
    - 공통 기반 기능 10-06 Observability·Health (CF-08)의 ABR(backend)를 구현한다 : `ExternalCallRecorder` Port (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10060201/에 저장한다.
의존 : [TASK-10020201]

## 10-06 관측 FD

### Observability·Health (CF-08) - FD (backend)
이름 : TASK-10060401
상태 : TODO
목표 : 
    - 공통 기반 기능 10-06 Observability·Health (CF-08)의 FD(backend)를 구현한다 : Correlation ID Middleware(`X-Request-Id`), 요청 Log 1줄, 외부 호출 기록 구현, `GET /health`, `python -m bapsimlog.main.health --detail --format kv`(Key : database, exhausted_jobs, pending_delayed_jobs, needs_operator_tasks, orphan_rows)·`--worker`(Heartbeat 파일 180초), 관리 명령 진입점 `python -m bapsimlog.main.admin` 골격(하위 명령 등록 구조), sandbox 외 `docs_url`·`openapi_url` 비활성 (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-APP-018, CTRL-NET-007, CTRL-NET-009
    - OQ-DEPLOY-012·OQ-OPS-005·OQ-OPS-006(OQ-DB-009 결정 : Heartbeat는 Database Table 없이 Container 파일) : health·admin 명령 이름과 출력 형식은 docs/operation/(monitoring.md, service-catalog.md)을 따른다.
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-APP-018 : Contract (응답 Field 1개) (TEST-SEC-057)
    4. 보안 통제 검증 CTRL-NET-007 : E2E (sandbox Compose : `/docs`·임의 경로 404) (TEST-SEC-037)
    5. 보안 통제 검증 CTRL-NET-009 : E2E (위조 `X-Forwarded-For`가 Rate Limit Key에 쓰이지 않음)
    6. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    7. 이 TASK에서 생성한 Test를 모두 통과한다.
    8. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10060401/에 저장한다.
의존 : [TASK-10060201, TASK-10020401, TASK-10040401, TASK-10050401]

### Observability (CF-08) - FD (mobile)
이름 : TASK-10060402
상태 : TODO
목표 : 
    - 공통 기반 기능 10-06 Observability (CF-08)의 FD(mobile)를 구현한다 : 요청마다 `X-Request-Id` 생성(Dio Interceptor) (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. Widget 테스트와 `integration_test`(`device` Suite) 시나리오를 작성하고 mobile `fd` Tag 테스트가 통과한다. iOS 실행 확인은 사용자 Mac(WA-65, PLT-03)에서 하므로 이 TASK는 Android Emulator·Widget 테스트로 완료한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10060402/에 저장한다.
의존 : [TASK-10040402]

## 10-07 Audit ABR

### Audit (CF-09) - ABR (backend)
이름 : TASK-10070201
상태 : TODO
목표 : 
    - 공통 기반 기능 10-07 Audit (CF-09)의 ABR(backend)를 구현한다 : `AuditRecorder` Port와 Audit 이벤트 목록(dependencies.md 4.3절) (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-LOG-001, CTRL-LOG-003
    - OQ-DB-001 : monitoring-design.md·security-controls.md(CTRL-LOG-002)·common-foundation.md의 `platform.audit`를 `platform.audit_record`로 맞춘다.
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-LOG-001 : Integration (이벤트별 필수 Field 있는 기록 생성) (TEST-SEC-066)
    4. 보안 통제 검증 CTRL-LOG-003 : Unit (Port 서명) + Integration (Log·Audit 금지 항목 검색 0건) (TEST-SEC-041)
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10070201/에 저장한다.
의존 : [TASK-10050201]

## 10-07 Audit IA

### Audit (CF-09) - IA (backend)
이름 : TASK-10070301
상태 : TODO
목표 : 
    - 공통 기반 기능 10-07 Audit (CF-09)의 IA(backend)를 구현한다 : Audit Gateway(`platform.audit_record` INSERT) (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-LOG-001
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-LOG-001 : Integration (이벤트별 필수 Field 있는 기록 생성) (TEST-SEC-066)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10070301/에 저장한다.
의존 : [TASK-10070201]

## 10-07 Audit FD

### Audit (CF-09) - FD (backend)
이름 : TASK-10070401
상태 : TODO
목표 : 
    - 공통 기반 기능 10-07 Audit (CF-09)의 FD(backend)를 구현한다 : Revision `0002_platform_tables`(`background_job`, `audit_record`, `rate_limit_counter`, `platform.purge_expired_audit()`), Audit 1년 정리 주기 작업 등록, 관리 명령 `audit-query`·`security-report --window-minutes N`·`data-access` (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-LOG-002, CTRL-DATA-004
    - OQ-OPS-005(일부) : 관리 명령 출력 형식은 docs/operation/security-operations.md 6절·monitoring.md 3절을 따른다.
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-LOG-002 : Integration (Application 계정 UPDATE·DELETE 실패, 정리 함수가 1년 미만 행 유지) (TEST-SEC-067)
    4. 보안 통제 검증 CTRL-DATA-004 : Integration (FixedClock : 기간 경과 행·파일 삭제) (TEST-SEC-060)
    5. Migration 테스트(0002 upgrade·downgrade)와 관리 명령 출력 형식 테스트가 통과한다.
    6. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    7. 이 TASK에서 생성한 Test를 모두 통과한다.
    8. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10070401/에 저장한다.
의존 : [TASK-10070301, TASK-10050401, TASK-10060401]

## 10-08 국제화 FD

### 국제화 (CF-10) - FD (backend)
이름 : TASK-10080401
상태 : TODO
목표 : 
    - 공통 기반 기능 10-08 국제화 (CF-10)의 FD(backend)를 구현한다 : Web 안내 페이지 Server Template 문자열 리소스(한국어) (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10080401/에 저장한다.
의존 : [TASK-10030401]

### 국제화 (CF-10) - FD (mobile)
이름 : TASK-10080402
상태 : TODO
목표 : 
    - 공통 기반 기능 10-08 국제화 (CF-10)의 FD(mobile)를 구현한다 : ARB 리소스(`lib/l10n/app_ko.arb`) + gen-l10n, 오류 코드 → 문구 매핑, `intl` ko_KR 날짜·단위 (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. Widget 테스트와 `integration_test`(`device` Suite) 시나리오를 작성하고 mobile `fd` Tag 테스트가 통과한다. iOS 실행 확인은 사용자 Mac(WA-65, PLT-03)에서 하므로 이 TASK는 Android Emulator·Widget 테스트로 완료한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10080402/에 저장한다.
의존 : [TASK-10030402]

## 10-09 배경작업 ABR

### Background Job / Domain Event (CF-11) - ABR (backend)
이름 : TASK-10090201
상태 : TODO
목표 : 
    - 공통 기반 기능 10-09 Background Job / Domain Event (CF-11)의 ABR(backend)를 구현한다 : `EventPublisher`, `JobQueue` Port (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10090201/에 저장한다.
의존 : [TASK-10050201]

## 10-09 배경작업 IA

### Background Job / Domain Event (CF-11) - IA (backend)
이름 : TASK-10090301
상태 : TODO
목표 : 
    - 공통 기반 기능 10-09 Background Job / Domain Event (CF-11)의 IA(backend)를 구현한다 : Job Table Gateway, Job Payload Schema 검증(entry-point-controls.md 5절) (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Job Payload Schema 검증 테스트(잘못된 Payload 거부·재시도 없음)가 통과한다.
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10090301/에 저장한다.
의존 : [TASK-10090201]

## 10-09 배경작업 FD

### Background Job / Domain Event (CF-11) - FD (backend)
이름 : TASK-10090401
상태 : TODO
목표 : 
    - 공통 기반 기능 10-09 Background Job / Domain Event (CF-11)의 FD(backend)를 구현한다 : Event Dispatcher(동기·비동기 Handler), worker Scheduler(asyncio Loop), `FOR UPDATE SKIP LOCKED`, 지수 재시도·`EXHAUSTED`·Cleanup Task 기록, worker Heartbeat 파일 기록 (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-DATA-004
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-DATA-004 : Integration (FixedClock : 기간 경과 행·파일 삭제) (TEST-SEC-060)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10090401/에 저장한다.
의존 : [TASK-10090301, TASK-10070401]

## 10-10 RateLimit ABR

### Rate Limit·App 버전 확인 (CF-12) - ABR (backend)
이름 : TASK-10100201
상태 : TODO
목표 : 
    - 공통 기반 기능 10-10 Rate Limit·App 버전 확인 (CF-12)의 ABR(backend)를 구현한다 : `RateLimitPort`(Account·Email 단위 제한) (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-APP-008
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-APP-008 : Integration (각 RL 초과 → 429 + Audit) (TEST-SEC-046)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10100201/에 저장한다.
의존 : [TASK-10030201]

## 10-10 RateLimit IA

### Rate Limit·App 버전 확인 (CF-12) - IA (backend)
이름 : TASK-10100301
상태 : TODO
목표 : 
    - 공통 기반 기능 10-10 Rate Limit·App 버전 확인 (CF-12)의 IA(backend)를 구현한다 : Database 카운터 Gateway(`rate_limit_counter`) (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-APP-008
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-APP-008 : Integration (각 RL 초과 → 429 + Audit) (TEST-SEC-046)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10100301/에 저장한다.
의존 : [TASK-10100201, TASK-10050301]

## 10-10 RateLimit FD

### Rate Limit·App 버전 확인 (CF-12) - FD (backend)
이름 : TASK-10100401
상태 : TODO
목표 : 
    - 공통 기반 기능 10-10 Rate Limit·App 버전 확인 (CF-12)의 FD(backend)를 구현한다 : 출처 단위 Token Bucket Middleware, `X-App-Version` < `MIN_SUPPORTED_APP_VERSION` → 426, `GET /api/v1/app-compatibility`, Uvicorn `forwarded_allow_ips`, `edge` Caddyfile(TLS 모드·경로 허용 목록·요청 크기·시간 상한·Header) 확인·보완 (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-APP-008, CTRL-APP-017, CTRL-APP-019, CTRL-NET-005, CTRL-NET-007, CTRL-NET-008, CTRL-NET-009
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-APP-008 : Integration (각 RL 초과 → 429 + Audit) (TEST-SEC-046)
    4. 보안 통제 검증 CTRL-APP-017 : Contract (최소 버전 미만 → 426) (TEST-SEC-056)
    5. 보안 통제 검증 CTRL-APP-019 : Contract (Route 종류별 Header 확인) (TEST-SEC-037)
    6. 보안 통제 검증 CTRL-NET-005 : 배포 후 점검 : TLS 버전·인증서·HSTS·평문 API 거부 (TEST-SEC-036)
    7. 보안 통제 검증 CTRL-NET-007 : E2E (sandbox Compose : `/docs`·임의 경로 404) (TEST-SEC-037)
    8. 보안 통제 검증 CTRL-NET-008 : E2E (6MB 초과·64KB 초과 → 413) (TEST-SEC-037, 053)
    9. 보안 통제 검증 CTRL-NET-009 : E2E (위조 `X-Forwarded-For`가 Rate Limit Key에 쓰이지 않음)
    10. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    11. 이 TASK에서 생성한 Test를 모두 통과한다.
    12. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10100401/에 저장한다.
의존 : [TASK-10100301, TASK-10070401, TASK-10040401]

### App 버전 확인 (CF-12) - FD (mobile)
이름 : TASK-10100402
상태 : TODO
목표 : 
    - 공통 기반 기능 10-10 App 버전 확인 (CF-12)의 FD(mobile)를 구현한다 : 426 `APP_UPDATE_REQUIRED` 수신 시 업데이트 안내 화면 (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-APP-017
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. Widget 테스트와 `integration_test`(`device` Suite) 시나리오를 작성하고 mobile `fd` Tag 테스트가 통과한다. iOS 실행 확인은 사용자 Mac(WA-65, PLT-03)에서 하므로 이 TASK는 Android Emulator·Widget 테스트로 완료한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-APP-017 : Contract (최소 버전 미만 → 426) (TEST-SEC-056)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10100402/에 저장한다.
의존 : [TASK-10100401, TASK-10120402]

## 10-11 API계약 FD

### API 계약 생성 (10-11) - FD (backend)
이름 : TASK-10110401
상태 : TODO
목표 : 
    - 공통 기반 기능 10-11 API 계약 생성 (10-11)의 FD(backend)를 구현한다 : `openapi.json` 내보내기 Script와 `static` 단계 계약 검사(api-catalog.md와 Route·오류 코드 대조) (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - OQ-FEAT-007 : 10-11을 별도 공통 기능 번호로 확정한다 (TASK-00000015 결정). docs/features/README.md 3.1절 "(후보)" 표기를 정리한다.
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10110401/에 저장한다.
의존 : [TASK-10040401, TASK-10030401]

## 10-12 AppShell IA

### mobile App Shell (10-12) - IA (mobile)
이름 : TASK-10120302
상태 : TODO
목표 : 
    - 공통 기반 기능 10-12 mobile App Shell (10-12)의 IA(mobile)를 구현한다 : GoRouter 경로 정의, 인증 Redirect, App Link 경로 허용 목록 (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-CLIENT-006
    - OQ-FEAT-007 : 10-12를 별도 공통 기능 번호로 확정한다.
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. API Client·DTO 변환·오류 코드 Mapping 테스트(Fake HTTP)를 작성하고 mobile `ia` Tag 테스트가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-CLIENT-006 : Unit (URI Parser : 허용 외 경로 무시, Route 위치에 token 없음) + 수동 (OS 검증) (TEST-SEC-038)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10120302/에 저장한다.
의존 : [TASK-10040402]

## 10-12 AppShell FD

### mobile App Shell (10-12) - FD (mobile)
이름 : TASK-10120402
상태 : TODO
목표 : 
    - 공통 기반 기능 10-12 mobile App Shell (10-12)의 FD(mobile)를 구현한다 : 공통 Widget·Theme, Release Build 설정(난독화·평문 통신 차단·권한 목록), "오픈소스 라이선스" 화면(WA-71) (docs/architecture/common-foundation.md, docs/features/dependencies.md 4절).
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-CLIENT-004, CTRL-CLIENT-005
    - 공통 기반 TASK이므로 Domain TASK보다 먼저 수행하며, 해당 CF의 Unit·Contract 테스트와 Port Fake(`src/tests/fakes/`), `smoke` 대표 테스트 1개를 함께 작성한다 (test-strategy.md 4절).
완료 조건 :
    1. Widget 테스트와 `integration_test`(`device` Suite) 시나리오를 작성하고 mobile `fd` Tag 테스트가 통과한다. iOS 실행 확인은 사용자 Mac(WA-65, PLT-03)에서 하므로 이 TASK는 Android Emulator·Widget 테스트로 완료한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-CLIENT-004 : 빌드 검사 (Manifest·Network Security Config·Info.plist 검사 Script) (TEST-SEC-036)
    4. 보안 통제 검증 CTRL-CLIENT-005 : 빌드 검사 (병합된 Manifest·Info.plist 권한 목록 = 허용 목록) (TEST-SEC-065)
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-10120402/에 저장한다.
의존 : [TASK-10120302, TASK-10080402, TASK-10030402]

## 20-01 공유커널 EBR

### Shared Kernel - EBR (backend)
이름 : TASK-20010101
상태 : TODO
목표 : 
    - Domain 기능 20-01 Shared Kernel (Account ID, Nutrition, User Time Zone)(공통)의 EBR(backend)를 구현한다 : EBR-SHARED-001, 002, 003 (docs/features/ebr/shared-kernel.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-APP-002
    - Domain TASK의 시작점이며 모든 공통 기능 TASK(10-xx)와 테스트 기반 구축 TASK(82-01-01 ~ 04) 이후에 수행한다.
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-APP-002 : Unit (EBR 경계값)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-20010101/에 저장한다.
의존 : [TASK-10010401, TASK-10020201, TASK-10020401, TASK-10030101, TASK-10030201, TASK-10030301, TASK-10030401, TASK-10040201, TASK-10040301, TASK-10040401, TASK-10050201, TASK-10050301, TASK-10050401, TASK-10060201, TASK-10060401, TASK-10070201, TASK-10070301, TASK-10070401, TASK-10080401, TASK-10090201, TASK-10090301, TASK-10090401, TASK-10100201, TASK-10100301, TASK-10100401, TASK-10110401, TASK-82010401]

### Shared Kernel - EBR (mobile)
이름 : TASK-20010102
상태 : TODO
목표 : 
    - Domain 기능 20-01 Shared Kernel (Account ID, Nutrition, User Time Zone)(공통)의 EBR(mobile)를 구현한다 : EBR-SHARED-101 (docs/features/ebr/shared-kernel.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
    - Domain TASK의 시작점이며 모든 공통 기능 TASK(10-xx)와 테스트 기반 구축 TASK(82-01-01 ~ 04) 이후에 수행한다.
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-20010102/에 저장한다.
의존 : [TASK-10010402, TASK-10020202, TASK-10020402, TASK-10030302, TASK-10030402, TASK-10040202, TASK-10040402, TASK-10050202, TASK-10050402, TASK-10060402, TASK-10080402, TASK-10100402, TASK-10120302, TASK-10120402, TASK-20010101, TASK-82010401]

## 21-01 SNS로그인 EBR

### SNS Login·SNS 가입 - EBR (backend)
이름 : TASK-21010101
상태 : TODO
목표 : 
    - Domain 기능 21-01 SNS Login·SNS 가입(UC-AUTH-001)의 EBR(backend)를 구현한다 : EBR-IDENTITY-001, 002, 004, 005, 011 (docs/features/ebr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-008, CTRL-AUTH-009, CTRL-DATA-011
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-008 : Unit (EBR 판정) + Contract (Fake JWKS : 위조 서명·다른 aud·만료·nonce 불일치·재사용) (TEST-SEC-003, 004)
    4. 보안 통제 검증 CTRL-AUTH-009 : Unit + Integration (재사용·만료 Ticket 거부)
    5. 보안 통제 검증 CTRL-DATA-011 : Unit (EBR 동의 판정) + Integration (동의 없이 Account 생성 0건, 모든 Account에 버전·시각) (TEST-SEC-068)
    6. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    7. 이 TASK에서 생성한 Test를 모두 통과한다.
    8. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21010101/에 저장한다.
의존 : [TASK-20010101]

## 21-01 SNS로그인 ABR

### SNS Login·SNS 가입 - ABR (backend)
이름 : TASK-21010201
상태 : TODO
목표 : 
    - Domain 기능 21-01 SNS Login·SNS 가입(UC-AUTH-001)의 ABR(backend)를 구현한다 : ABR-IDENTITY-001, 002 (docs/features/abr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-002, CTRL-AUTH-008, CTRL-AUTH-009, CTRL-AUTH-017, CTRL-LOG-001
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-002 : Unit (EBR 발급 조건) + Integration (Database에 원문 없음) (TEST-SEC-016, 021)
    4. 보안 통제 검증 CTRL-AUTH-008 : Unit (EBR 판정) + Contract (Fake JWKS : 위조 서명·다른 aud·만료·nonce 불일치·재사용) (TEST-SEC-003, 004)
    5. 보안 통제 검증 CTRL-AUTH-009 : Unit + Integration (재사용·만료 Ticket 거부)
    6. 보안 통제 검증 CTRL-AUTH-017 : Unit + Integration (61초 전 재요청·6번째 요청 미발송) (TEST-SEC-012)
    7. 보안 통제 검증 CTRL-LOG-001 : Integration (이벤트별 필수 Field 있는 기록 생성) (TEST-SEC-066)
    8. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    9. 이 TASK에서 생성한 Test를 모두 통과한다.
    10. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21010201/에 저장한다.
의존 : [TASK-21010101]

### SNS Login·SNS 가입 - ABR (mobile)
이름 : TASK-21010202
상태 : TODO
목표 : 
    - Domain 기능 21-01 SNS Login·SNS 가입(UC-AUTH-001)의 ABR(mobile)를 구현한다 : ABR-IDENTITY-101 (docs/features/abr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-DATA-011
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-DATA-011 : Unit (EBR 동의 판정) + Integration (동의 없이 Account 생성 0건, 모든 Account에 버전·시각) (TEST-SEC-068)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21010202/에 저장한다.
의존 : [TASK-20010102, TASK-21010301, TASK-21020102]

## 21-01 SNS로그인 IA

### SNS Login·SNS 가입 - IA (backend)
이름 : TASK-21010301
상태 : TODO
목표 : 
    - Domain 기능 21-01 SNS Login·SNS 가입(UC-AUTH-001)의 IA(backend)를 구현한다 : IA-IDENTITY-001, 008, 009, 015, 016, 018, 020 (docs/features/ia/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-007, CTRL-AUTH-008, CTRL-APP-001
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-007 : Contract (Query Credential 거부, 응답 Header) + Integration (Log 검색) (TEST-SEC-023)
    4. 보안 통제 검증 CTRL-AUTH-008 : Unit (EBR 판정) + Contract (Fake JWKS : 위조 서명·다른 aud·만료·nonce 불일치·재사용) (TEST-SEC-003, 004)
    5. 보안 통제 검증 CTRL-APP-001 : Contract (경계값·위반 값·알 수 없는 Field·허용 외 Content-Type → 400/422, 저장 0건) (TEST-SEC-042, 053)
    6. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    7. 이 TASK에서 생성한 Test를 모두 통과한다.
    8. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21010301/에 저장한다.
의존 : [TASK-21010201]

### SNS Login·SNS 가입 - IA (mobile)
이름 : TASK-21010302
상태 : TODO
목표 : 
    - Domain 기능 21-01 SNS Login·SNS 가입(UC-AUTH-001)의 IA(mobile)를 구현한다 : IA-IDENTITY-101, 105, 106 (docs/features/ia/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. API Client·DTO 변환·오류 코드 Mapping 테스트(Fake HTTP)를 작성하고 mobile `ia` Tag 테스트가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21010302/에 저장한다.
의존 : [TASK-21010202]

## 21-01 SNS로그인 FD

### SNS Login·SNS 가입 - FD (backend)
이름 : TASK-21010401
상태 : TODO
목표 : 
    - Domain 기능 21-01 SNS Login·SNS 가입(UC-AUTH-001)의 FD(backend)를 구현한다 : FD-IDENTITY-001, 005 (docs/features/fd/backend.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-023
    - Revision `0003_identity_tables`(identity Schema 전체 Table, migration-plan.md 2절)을 작성한다. 이후 identity FD TASK는 이 Revision을 사용한다.
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-023 : 정적 검사 (Ruff·grep : `verify=False` 금지) + Integration (자체 서명 인증서 Mock 서버 연결 실패) (TEST-SEC-033)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21010401/에 저장한다.
의존 : [TASK-21010301]

### SNS Login·SNS 가입 - FD (mobile)
이름 : TASK-21010402
상태 : TODO
목표 : 
    - Domain 기능 21-01 SNS Login·SNS 가입(UC-AUTH-001)의 FD(mobile)를 구현한다 : FD-IDENTITY-101, 102 (+ Platform-Specific -ANDROID / -IOS) (docs/features/fd/mobile.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-DATA-011, CTRL-CLIENT-001
완료 조건 :
    1. Widget 테스트와 `integration_test`(`device` Suite) 시나리오를 작성하고 mobile `fd` Tag 테스트가 통과한다. iOS 실행 확인은 사용자 Mac(WA-65, PLT-03)에서 하므로 이 TASK는 Android Emulator·Widget 테스트로 완료한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-DATA-011 : Unit (EBR 동의 판정) + Integration (동의 없이 Account 생성 0건, 모든 Account에 버전·시각) (TEST-SEC-068)
    4. 보안 통제 검증 CTRL-CLIENT-001 : Unit (첫 실행 로직, Fake Storage) + 수동 기기 (일반 파일 검색, 재설치, Backup 제외) (TEST-SEC-063)
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21010402/에 저장한다.
의존 : [TASK-21010302, TASK-21010401]

## 21-02 Email가입 EBR

### Email Sign Up·Email 인증·재발송 - EBR (backend)
이름 : TASK-21020101
상태 : TODO
목표 : 
    - Domain 기능 21-02 Email Sign Up·Email 인증·재발송(UC-AUTH-002)의 EBR(backend)를 구현한다 : EBR-IDENTITY-003, 004, 005, 007, 008 (docs/features/ebr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-010, CTRL-AUTH-011, CTRL-AUTH-015, CTRL-AUTH-017, CTRL-DATA-011
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-010 : Unit (EBR) + Integration (대소문자만 다른 가입 중복 처리) (TEST-SEC-005)
    4. 보안 통제 검증 CTRL-AUTH-011 : Unit (경계값 7·8·64·65, 거부 목록) (TEST-SEC-006)
    5. 보안 통제 검증 CTRL-AUTH-015 : Unit (상태 전이) + Integration (동시 2회 처리 1건 성공, 만료·대체·변조 거부) (TEST-SEC-010)
    6. 보안 통제 검증 CTRL-AUTH-017 : Unit + Integration (61초 전 재요청·6번째 요청 미발송) (TEST-SEC-012)
    7. 보안 통제 검증 CTRL-DATA-011 : Unit (EBR 동의 판정) + Integration (동의 없이 Account 생성 0건, 모든 Account에 버전·시각) (TEST-SEC-068)
    8. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    9. 이 TASK에서 생성한 Test를 모두 통과한다.
    10. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21020101/에 저장한다.
의존 : [TASK-20010101, TASK-21010101]

### Email Sign Up·Email 인증·재발송 - EBR (mobile)
이름 : TASK-21020102
상태 : TODO
목표 : 
    - Domain 기능 21-02 Email Sign Up·Email 인증·재발송(UC-AUTH-002)의 EBR(mobile)를 구현한다 : EBR-IDENTITY-101 (docs/features/ebr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21020102/에 저장한다.
의존 : [TASK-20010102]

## 21-02 Email가입 ABR

### Email Sign Up·Email 인증·재발송 - ABR (backend)
이름 : TASK-21020201
상태 : TODO
목표 : 
    - Domain 기능 21-02 Email Sign Up·Email 인증·재발송(UC-AUTH-002)의 ABR(backend)를 구현한다 : ABR-IDENTITY-003, 004, 005 (docs/features/abr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-013, CTRL-AUTH-015, CTRL-AUTH-017, CTRL-LOG-001
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-013 : Unit (ABR 응답 동일) + Integration (응답 Body·Status 비교) (TEST-SEC-008)
    4. 보안 통제 검증 CTRL-AUTH-015 : Unit (상태 전이) + Integration (동시 2회 처리 1건 성공, 만료·대체·변조 거부) (TEST-SEC-010)
    5. 보안 통제 검증 CTRL-AUTH-017 : Unit + Integration (61초 전 재요청·6번째 요청 미발송) (TEST-SEC-012)
    6. 보안 통제 검증 CTRL-LOG-001 : Integration (이벤트별 필수 Field 있는 기록 생성) (TEST-SEC-066)
    7. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    8. 이 TASK에서 생성한 Test를 모두 통과한다.
    9. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21020201/에 저장한다.
의존 : [TASK-21020101, TASK-21010201]

### Email Sign Up·Email 인증·재발송 - ABR (mobile)
이름 : TASK-21020202
상태 : TODO
목표 : 
    - Domain 기능 21-02 Email Sign Up·Email 인증·재발송(UC-AUTH-002)의 ABR(mobile)를 구현한다 : ABR-IDENTITY-102 (docs/features/abr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21020202/에 저장한다.
의존 : [TASK-21020102, TASK-21020301, TASK-21010202]

## 21-02 Email가입 IA

### Email Sign Up·Email 인증·재발송 - IA (backend)
이름 : TASK-21020301
상태 : TODO
목표 : 
    - Domain 기능 21-02 Email Sign Up·Email 인증·재발송(UC-AUTH-002)의 IA(backend)를 구현한다 : IA-IDENTITY-002, 008, 010, 017, 018, 019 (docs/features/ia/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-010, CTRL-AUTH-015, CTRL-AUTH-024
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-010 : Unit (EBR) + Integration (대소문자만 다른 가입 중복 처리) (TEST-SEC-005)
    4. 보안 통제 검증 CTRL-AUTH-015 : Unit (상태 전이) + Integration (동시 2회 처리 1건 성공, 만료·대체·변조 거부) (TEST-SEC-010)
    5. 보안 통제 검증 CTRL-AUTH-024 : Unit (Template Link 주소) + 배포 후 점검 (DNS 기록 확인)
    6. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    7. 이 TASK에서 생성한 Test를 모두 통과한다.
    8. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21020301/에 저장한다.
의존 : [TASK-21020201, TASK-21010301]

### Email Sign Up·Email 인증·재발송 - IA (mobile)
이름 : TASK-21020302
상태 : TODO
목표 : 
    - Domain 기능 21-02 Email Sign Up·Email 인증·재발송(UC-AUTH-002)의 IA(mobile)를 구현한다 : IA-IDENTITY-102, 105 (docs/features/ia/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. API Client·DTO 변환·오류 코드 Mapping 테스트(Fake HTTP)를 작성하고 mobile `ia` Tag 테스트가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21020302/에 저장한다.
의존 : [TASK-21020202, TASK-21010302]

## 21-02 Email가입 FD

### Email Sign Up·Email 인증·재발송 - FD (backend)
이름 : TASK-21020401
상태 : TODO
목표 : 
    - Domain 기능 21-02 Email Sign Up·Email 인증·재발송(UC-AUTH-002)의 FD(backend)를 구현한다 : FD-IDENTITY-002, 004, 005 (docs/features/fd/backend.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-012, CTRL-AUTH-023, CTRL-AUTH-024
    - SMTP Mail Gateway를 구현하고 관리 명령 `send-alert --to --subject`(본문 표준 입력, 경보 메일 — monitoring.md 4절)를 추가한다 (OQ-OPS-005 일부).
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-012 : Integration (Database에 원문 없음, Parameter 변경 후 Rehash) (TEST-SEC-007) + 성능 측정 (검증 ≤ 500ms)
    4. 보안 통제 검증 CTRL-AUTH-023 : 정적 검사 (Ruff·grep : `verify=False` 금지) + Integration (자체 서명 인증서 Mock 서버 연결 실패) (TEST-SEC-033)
    5. 보안 통제 검증 CTRL-AUTH-024 : Unit (Template Link 주소) + 배포 후 점검 (DNS 기록 확인)
    6. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    7. 이 TASK에서 생성한 Test를 모두 통과한다.
    8. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21020401/에 저장한다.
의존 : [TASK-21020301, TASK-21010401]

### Email Sign Up·Email 인증·재발송 - FD (mobile)
이름 : TASK-21020402
상태 : TODO
목표 : 
    - Domain 기능 21-02 Email Sign Up·Email 인증·재발송(UC-AUTH-002)의 FD(mobile)를 구현한다 : FD-IDENTITY-101 (docs/features/fd/mobile.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Widget 테스트와 `integration_test`(`device` Suite) 시나리오를 작성하고 mobile `fd` Tag 테스트가 통과한다. iOS 실행 확인은 사용자 Mac(WA-65, PLT-03)에서 하므로 이 TASK는 Android Emulator·Widget 테스트로 완료한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21020402/에 저장한다.
의존 : [TASK-21020302, TASK-21020401, TASK-21010402]

## 21-03 Email로그인 EBR

### Email Login - EBR (backend)
이름 : TASK-21030101
상태 : TODO
목표 : 
    - Domain 기능 21-03 Email Login(UC-AUTH-003)의 EBR(backend)를 구현한다 : EBR-IDENTITY-003, 005, 006, 008 (docs/features/ebr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-014, CTRL-AUTH-020
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-014 : Unit (EBR 판정, FixedClock) + Integration (TEST-SEC-009)
    4. 보안 통제 검증 CTRL-AUTH-020 : Unit + Integration (FixedClock 7일) (TEST-SEC-015)
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21030101/에 저장한다.
의존 : [TASK-20010101, TASK-21020401, TASK-21010101]

## 21-03 Email로그인 ABR

### Email Login - ABR (backend)
이름 : TASK-21030201
상태 : TODO
목표 : 
    - Domain 기능 21-03 Email Login(UC-AUTH-003)의 ABR(backend)를 구현한다 : ABR-IDENTITY-006 (docs/features/abr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-002, CTRL-AUTH-012, CTRL-AUTH-013, CTRL-AUTH-014, CTRL-AUTH-020, CTRL-LOG-001
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-002 : Unit (EBR 발급 조건) + Integration (Database에 원문 없음) (TEST-SEC-016, 021)
    4. 보안 통제 검증 CTRL-AUTH-012 : Integration (Database에 원문 없음, Parameter 변경 후 Rehash) (TEST-SEC-007) + 성능 측정 (검증 ≤ 500ms)
    5. 보안 통제 검증 CTRL-AUTH-013 : Unit (ABR 응답 동일) + Integration (응답 Body·Status 비교) (TEST-SEC-008)
    6. 보안 통제 검증 CTRL-AUTH-014 : Unit (EBR 판정, FixedClock) + Integration (TEST-SEC-009)
    7. 보안 통제 검증 CTRL-AUTH-020 : Unit + Integration (FixedClock 7일) (TEST-SEC-015)
    8. 보안 통제 검증 CTRL-LOG-001 : Integration (이벤트별 필수 Field 있는 기록 생성) (TEST-SEC-066)
    9. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    10. 이 TASK에서 생성한 Test를 모두 통과한다.
    11. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21030201/에 저장한다.
의존 : [TASK-21030101, TASK-21010201]

### Email Login - ABR (mobile)
이름 : TASK-21030202
상태 : TODO
목표 : 
    - Domain 기능 21-03 Email Login(UC-AUTH-003)의 ABR(mobile)를 구현한다 : ABR-IDENTITY-103 (docs/features/abr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21030202/에 저장한다.
의존 : [TASK-20010102, TASK-21030301, TASK-21010202, TASK-21020102]

## 21-03 Email로그인 IA

### Email Login - IA (backend)
이름 : TASK-21030301
상태 : TODO
목표 : 
    - Domain 기능 21-03 Email Login(UC-AUTH-003)의 IA(backend)를 구현한다 : IA-IDENTITY-002, 008, 009, 017, 018 (docs/features/ia/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-012, CTRL-AUTH-014
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-012 : Integration (Database에 원문 없음, Parameter 변경 후 Rehash) (TEST-SEC-007) + 성능 측정 (검증 ≤ 500ms)
    4. 보안 통제 검증 CTRL-AUTH-014 : Unit (EBR 판정, FixedClock) + Integration (TEST-SEC-009)
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21030301/에 저장한다.
의존 : [TASK-21030201, TASK-21010301]

### Email Login - IA (mobile)
이름 : TASK-21030302
상태 : TODO
목표 : 
    - Domain 기능 21-03 Email Login(UC-AUTH-003)의 IA(mobile)를 구현한다 : IA-IDENTITY-101, 105 (docs/features/ia/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. API Client·DTO 변환·오류 코드 Mapping 테스트(Fake HTTP)를 작성하고 mobile `ia` Tag 테스트가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21030302/에 저장한다.
의존 : [TASK-21030202, TASK-21010302]

## 21-03 Email로그인 FD

### Email Login - FD (backend)
이름 : TASK-21030401
상태 : TODO
목표 : 
    - Domain 기능 21-03 Email Login(UC-AUTH-003)의 FD(backend)를 구현한다 : FD-IDENTITY-004, 005 (docs/features/fd/backend.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-012
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-012 : Integration (Database에 원문 없음, Parameter 변경 후 Rehash) (TEST-SEC-007) + 성능 측정 (검증 ≤ 500ms)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21030401/에 저장한다.
의존 : [TASK-21030301, TASK-21010401]

### Email Login - FD (mobile)
이름 : TASK-21030402
상태 : TODO
목표 : 
    - Domain 기능 21-03 Email Login(UC-AUTH-003)의 FD(mobile)를 구현한다 : FD-IDENTITY-101 (docs/features/fd/mobile.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Widget 테스트와 `integration_test`(`device` Suite) 시나리오를 작성하고 mobile `fd` Tag 테스트가 통과한다. iOS 실행 확인은 사용자 Mac(WA-65, PLT-03)에서 하므로 이 TASK는 Android Emulator·Widget 테스트로 완료한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21030402/에 저장한다.
의존 : [TASK-21030302, TASK-21030401, TASK-21010402]

## 21-04 비번재설정 EBR

### 비밀번호 재설정 - EBR (backend)
이름 : TASK-21040101
상태 : TODO
목표 : 
    - Domain 기능 21-04 비밀번호 재설정(UC-AUTH-004)의 EBR(backend)를 구현한다 : EBR-IDENTITY-003, 005, 006, 007, 008 (docs/features/ebr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-011, CTRL-AUTH-015
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-011 : Unit (경계값 7·8·64·65, 거부 목록) (TEST-SEC-006)
    4. 보안 통제 검증 CTRL-AUTH-015 : Unit (상태 전이) + Integration (동시 2회 처리 1건 성공, 만료·대체·변조 거부) (TEST-SEC-010)
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21040101/에 저장한다.
의존 : [TASK-20010101, TASK-21030401, TASK-21050401, TASK-21010101]

## 21-04 비번재설정 ABR

### 비밀번호 재설정 - ABR (backend)
이름 : TASK-21040201
상태 : TODO
목표 : 
    - Domain 기능 21-04 비밀번호 재설정(UC-AUTH-004)의 ABR(backend)를 구현한다 : ABR-IDENTITY-007, 008 (docs/features/abr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-005, CTRL-AUTH-013, CTRL-AUTH-015, CTRL-AUTH-017, CTRL-AUTH-018
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-005 : Integration (무효화 후 요청 401) (TEST-SEC-013, 019) + 운영 Script `--dry-run`
    4. 보안 통제 검증 CTRL-AUTH-013 : Unit (ABR 응답 동일) + Integration (응답 Body·Status 비교) (TEST-SEC-008)
    5. 보안 통제 검증 CTRL-AUTH-015 : Unit (상태 전이) + Integration (동시 2회 처리 1건 성공, 만료·대체·변조 거부) (TEST-SEC-010)
    6. 보안 통제 검증 CTRL-AUTH-017 : Unit + Integration (61초 전 재요청·6번째 요청 미발송) (TEST-SEC-012)
    7. 보안 통제 검증 CTRL-AUTH-018 : Integration (재설정 후 다른 기기 Session 401) (TEST-SEC-013)
    8. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    9. 이 TASK에서 생성한 Test를 모두 통과한다.
    10. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21040201/에 저장한다.
의존 : [TASK-21040101, TASK-21010201]

### 비밀번호 재설정 - ABR (mobile)
이름 : TASK-21040202
상태 : TODO
목표 : 
    - Domain 기능 21-04 비밀번호 재설정(UC-AUTH-004)의 ABR(mobile)를 구현한다 : ABR-IDENTITY-104 (docs/features/abr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21040202/에 저장한다.
의존 : [TASK-20010102, TASK-21040301, TASK-21010202, TASK-21020102]

## 21-04 비번재설정 IA

### 비밀번호 재설정 - IA (backend)
이름 : TASK-21040301
상태 : TODO
목표 : 
    - Domain 기능 21-04 비밀번호 재설정(UC-AUTH-004)의 IA(backend)를 구현한다 : IA-IDENTITY-002, 008, 009, 010, 017, 018, 019 (docs/features/ia/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-015, CTRL-AUTH-024
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-015 : Unit (상태 전이) + Integration (동시 2회 처리 1건 성공, 만료·대체·변조 거부) (TEST-SEC-010)
    4. 보안 통제 검증 CTRL-AUTH-024 : Unit (Template Link 주소) + 배포 후 점검 (DNS 기록 확인)
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21040301/에 저장한다.
의존 : [TASK-21040201, TASK-21010301]

### 비밀번호 재설정 - IA (mobile)
이름 : TASK-21040302
상태 : TODO
목표 : 
    - Domain 기능 21-04 비밀번호 재설정(UC-AUTH-004)의 IA(mobile)를 구현한다 : IA-IDENTITY-102, 105 (docs/features/ia/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. API Client·DTO 변환·오류 코드 Mapping 테스트(Fake HTTP)를 작성하고 mobile `ia` Tag 테스트가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21040302/에 저장한다.
의존 : [TASK-21040202, TASK-21010302]

## 21-04 비번재설정 FD

### 비밀번호 재설정 - FD (backend)
이름 : TASK-21040401
상태 : TODO
목표 : 
    - Domain 기능 21-04 비밀번호 재설정(UC-AUTH-004)의 FD(backend)를 구현한다 : FD-IDENTITY-002, 004, 005 (docs/features/fd/backend.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-012
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-012 : Integration (Database에 원문 없음, Parameter 변경 후 Rehash) (TEST-SEC-007) + 성능 측정 (검증 ≤ 500ms)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21040401/에 저장한다.
의존 : [TASK-21040301, TASK-21010401]

### 비밀번호 재설정 - FD (mobile)
이름 : TASK-21040402
상태 : TODO
목표 : 
    - Domain 기능 21-04 비밀번호 재설정(UC-AUTH-004)의 FD(mobile)를 구현한다 : FD-IDENTITY-101 (docs/features/fd/mobile.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Widget 테스트와 `integration_test`(`device` Suite) 시나리오를 작성하고 mobile `fd` Tag 테스트가 통과한다. iOS 실행 확인은 사용자 Mac(WA-65, PLT-03)에서 하므로 이 TASK는 Android Emulator·Widget 테스트로 완료한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21040402/에 저장한다.
의존 : [TASK-21040302, TASK-21040401, TASK-21010402]

## 21-05 EmailLink EBR

### Email Link 처리·Web 안내 페이지 - EBR (backend)
이름 : TASK-21050101
상태 : TODO
목표 : 
    - Domain 기능 21-05 Email Link 처리·Web 안내 페이지(UC-AUTH-002, 004)의 EBR(backend)를 구현한다 : EBR-IDENTITY-007 (docs/features/ebr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-015
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-015 : Unit (상태 전이) + Integration (동시 2회 처리 1건 성공, 만료·대체·변조 거부) (TEST-SEC-010)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21050101/에 저장한다.
의존 : [TASK-20010101, TASK-21020401, TASK-21010101]

## 21-05 EmailLink ABR

### Email Link 처리·Web 안내 페이지 - ABR (backend)
이름 : TASK-21050201
상태 : TODO
목표 : 
    - Domain 기능 21-05 Email Link 처리·Web 안내 페이지(UC-AUTH-002, 004)의 ABR(backend)를 구현한다 : ABR-IDENTITY-009 (docs/features/abr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-015, CTRL-AUTH-016
    - OQ-DB-004 : Web Form Token(Hash + 용도 + 대상, 30분, 1회)의 Repository Port를 기능 설계(ABR-IDENTITY-019 정리, IA-IDENTITY-006)에 추가하고 구현한다.
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-015 : Unit (상태 전이) + Integration (동시 2회 처리 1건 성공, 만료·대체·변조 거부) (TEST-SEC-010)
    4. 보안 통제 검증 CTRL-AUTH-016 : Unit (mobile ABR : 현재 Session 불변) + 수동 (TEST-SEC-011)
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21050201/에 저장한다.
의존 : [TASK-21050101, TASK-21010201]

### Email Link 처리·Web 안내 페이지 - ABR (mobile)
이름 : TASK-21050202
상태 : TODO
목표 : 
    - Domain 기능 21-05 Email Link 처리·Web 안내 페이지(UC-AUTH-002, 004)의 ABR(mobile)를 구현한다 : ABR-IDENTITY-105 (docs/features/abr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-016
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-016 : Unit (mobile ABR : 현재 Session 불변) + 수동 (TEST-SEC-011)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21050202/에 저장한다.
의존 : [TASK-20010102, TASK-21050301, TASK-21010202, TASK-21020102]

## 21-05 EmailLink IA

### Email Link 처리·Web 안내 페이지 - IA (backend)
이름 : TASK-21050301
상태 : TODO
목표 : 
    - Domain 기능 21-05 Email Link 처리·Web 안내 페이지(UC-AUTH-002, 004)의 IA(backend)를 구현한다 : IA-IDENTITY-002, 006, 010 (docs/features/ia/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-APP-005, CTRL-APP-006, CTRL-APP-019
    - OQ-DB-004 : `identity.web_form_token` Gateway(AP-ID-030·031)를 구현한다.
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-APP-005 : Integration (XSS Payload가 Escape되어 출력) + 수동 (App 화면) (TEST-SEC-044)
    4. 보안 통제 검증 CTRL-APP-006 : Integration (Token 없음·재사용·다른 Origin 제출 → 거부) (TEST-SEC-045)
    5. 보안 통제 검증 CTRL-APP-019 : Contract (Route 종류별 Header 확인) (TEST-SEC-037)
    6. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    7. 이 TASK에서 생성한 Test를 모두 통과한다.
    8. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21050301/에 저장한다.
의존 : [TASK-21050201, TASK-21010301]

### Email Link 처리·Web 안내 페이지 - IA (mobile)
이름 : TASK-21050302
상태 : TODO
목표 : 
    - Domain 기능 21-05 Email Link 처리·Web 안내 페이지(UC-AUTH-002, 004)의 IA(mobile)를 구현한다 : IA-IDENTITY-103, 105 (docs/features/ia/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-CLIENT-006
완료 조건 :
    1. API Client·DTO 변환·오류 코드 Mapping 테스트(Fake HTTP)를 작성하고 mobile `ia` Tag 테스트가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-CLIENT-006 : Unit (URI Parser : 허용 외 경로 무시, Route 위치에 token 없음) + 수동 (OS 검증) (TEST-SEC-038)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21050302/에 저장한다.
의존 : [TASK-21050202, TASK-21010302]

## 21-05 EmailLink FD

### Email Link 처리·Web 안내 페이지 - FD (backend)
이름 : TASK-21050401
상태 : TODO
목표 : 
    - Domain 기능 21-05 Email Link 처리·Web 안내 페이지(UC-AUTH-002, 004)의 FD(backend)를 구현한다 : FD-IDENTITY-003 (docs/features/fd/backend.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-NET-013, CTRL-APP-005
    - `/.well-known/assetlinks.json`·`apple-app-site-association` 생성을 포함한다. App Links·Universal Links 실제 OS 검증은 Pub Domain 준비 후 사용자(WA-77, OQ-TEST-007)이며 이 TASK는 연결 파일 형식·Content-Type Contract까지 한다.
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-NET-013 : Contract (연결 파일 형식·Content-Type) + 배포 후 점검 (OS 검증 도구) (TEST-SEC-038)
    4. 보안 통제 검증 CTRL-APP-005 : Integration (XSS Payload가 Escape되어 출력) + 수동 (App 화면) (TEST-SEC-044)
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21050401/에 저장한다.
의존 : [TASK-21050301, TASK-21010401]

### Email Link 처리·Web 안내 페이지 - FD (mobile)
이름 : TASK-21050402
상태 : TODO
목표 : 
    - Domain 기능 21-05 Email Link 처리·Web 안내 페이지(UC-AUTH-002, 004)의 FD(mobile)를 구현한다 : FD-IDENTITY-103 (docs/features/fd/mobile.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-CLIENT-006
완료 조건 :
    1. Widget 테스트와 `integration_test`(`device` Suite) 시나리오를 작성하고 mobile `fd` Tag 테스트가 통과한다. iOS 실행 확인은 사용자 Mac(WA-65, PLT-03)에서 하므로 이 TASK는 Android Emulator·Widget 테스트로 완료한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-CLIENT-006 : Unit (URI Parser : 허용 외 경로 무시, Route 위치에 token 없음) + 수동 (OS 검증) (TEST-SEC-038)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21050402/에 저장한다.
의존 : [TASK-21050302, TASK-21050401, TASK-21010402]

## 21-06 Session인증 EBR

### Login Session 인증·갱신·내 Account 조회 - EBR (backend)
이름 : TASK-21060101
상태 : TODO
목표 : 
    - Domain 기능 21-06 Login Session 인증·갱신·내 Account 조회(UC-AUTH-010)의 EBR(backend)를 구현한다 : EBR-IDENTITY-005, 006 (docs/features/ebr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-002, CTRL-AUTH-004
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-002 : Unit (EBR 발급 조건) + Integration (Database에 원문 없음) (TEST-SEC-016, 021)
    4. 보안 통제 검증 CTRL-AUTH-004 : Unit + Integration (동시 갱신·재사용) (TEST-SEC-018)
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21060101/에 저장한다.
의존 : [TASK-20010101, TASK-21010401, TASK-21010101]

## 21-06 Session인증 ABR

### Login Session 인증·갱신·내 Account 조회 - ABR (backend)
이름 : TASK-21060201
상태 : TODO
목표 : 
    - Domain 기능 21-06 Login Session 인증·갱신·내 Account 조회(UC-AUTH-010)의 ABR(backend)를 구현한다 : ABR-IDENTITY-010, 011, 013 (docs/features/abr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-003, CTRL-AUTH-004, CTRL-AUTHZ-004, CTRL-LOG-001
    - 공통 기반 10-04의 `SessionAuthenticator` Port 구현을 제공한다.
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-003 : Unit (ABR, FixedClock) + Integration (TEST-SEC-017, 019, 022)
    4. 보안 통제 검증 CTRL-AUTH-004 : Unit + Integration (동시 갱신·재사용) (TEST-SEC-018)
    5. 보안 통제 검증 CTRL-AUTHZ-004 : Integration (TEST-SEC-022)
    6. 보안 통제 검증 CTRL-LOG-001 : Integration (이벤트별 필수 Field 있는 기록 생성) (TEST-SEC-066)
    7. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    8. 이 TASK에서 생성한 Test를 모두 통과한다.
    9. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21060201/에 저장한다.
의존 : [TASK-21060101, TASK-21010201]

### Login Session 인증·갱신·내 Account 조회 - ABR (mobile)
이름 : TASK-21060202
상태 : TODO
목표 : 
    - Domain 기능 21-06 Login Session 인증·갱신·내 Account 조회(UC-AUTH-010)의 ABR(mobile)를 구현한다 : ABR-IDENTITY-106 (docs/features/abr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-CLIENT-001, CTRL-CLIENT-003
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-CLIENT-001 : Unit (첫 실행 로직, Fake Storage) + 수동 기기 (일반 파일 검색, 재설치, Backup 제외) (TEST-SEC-063)
    4. 보안 통제 검증 CTRL-CLIENT-003 : Unit (동시 3요청 → 갱신 1회, 재전송 1회)
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21060202/에 저장한다.
의존 : [TASK-20010102, TASK-21060301, TASK-21010202, TASK-21020102]

## 21-06 Session인증 IA

### Login Session 인증·갱신·내 Account 조회 - IA (backend)
이름 : TASK-21060301
상태 : TODO
목표 : 
    - Domain 기능 21-06 Login Session 인증·갱신·내 Account 조회(UC-AUTH-010)의 IA(backend)를 구현한다 : IA-IDENTITY-003, 004, 008, 009, 018 (docs/features/ia/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-003, CTRL-AUTH-004, CTRL-AUTH-007, CTRL-SECRET-006
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-003 : Unit (ABR, FixedClock) + Integration (TEST-SEC-017, 019, 022)
    4. 보안 통제 검증 CTRL-AUTH-004 : Unit + Integration (동시 갱신·재사용) (TEST-SEC-018)
    5. 보안 통제 검증 CTRL-AUTH-007 : Contract (Query Credential 거부, 응답 Header) + Integration (Log 검색) (TEST-SEC-023)
    6. 보안 통제 검증 CTRL-SECRET-006 : Unit (이전 Key Hash로 조회 성공, 갱신 후 현재 Key) + 운영 점검
    7. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    8. 이 TASK에서 생성한 Test를 모두 통과한다.
    9. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21060301/에 저장한다.
의존 : [TASK-21060201, TASK-21010301]

### Login Session 인증·갱신·내 Account 조회 - IA (mobile)
이름 : TASK-21060302
상태 : TODO
목표 : 
    - Domain 기능 21-06 Login Session 인증·갱신·내 Account 조회(UC-AUTH-010)의 IA(mobile)를 구현한다 : IA-IDENTITY-104, 105 (docs/features/ia/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. API Client·DTO 변환·오류 코드 Mapping 테스트(Fake HTTP)를 작성하고 mobile `ia` Tag 테스트가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21060302/에 저장한다.
의존 : [TASK-21060202, TASK-21010302]

## 21-06 Session인증 FD

### Login Session 인증·갱신·내 Account 조회 - FD (backend)
이름 : TASK-21060401
상태 : TODO
목표 : 
    - Domain 기능 21-06 Login Session 인증·갱신·내 Account 조회(UC-AUTH-010)의 FD(backend)를 구현한다 : FD-IDENTITY-005 (docs/features/fd/backend.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 관리 명령 `revoke-sessions`(CTRL-AUTH-005 Operator 긴급 무효화, `revoked_reason = OPERATOR_REVOKED`)를 추가한다 (OQ-OPS-005 일부, OQ-SECARCH-010).
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21060401/에 저장한다.
의존 : [TASK-21060301, TASK-21010401]

## 21-07 Logout EBR

### Logout - EBR (backend)
이름 : TASK-21070101
상태 : TODO
목표 : 
    - Domain 기능 21-07 Logout(UC-AUTH-005)의 EBR(backend)를 구현한다 : EBR-IDENTITY-006 (docs/features/ebr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-005
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-005 : Integration (무효화 후 요청 401) (TEST-SEC-013, 019) + 운영 Script `--dry-run`
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21070101/에 저장한다.
의존 : [TASK-20010101, TASK-21060401, TASK-21010101]

## 21-07 Logout ABR

### Logout - ABR (backend)
이름 : TASK-21070201
상태 : TODO
목표 : 
    - Domain 기능 21-07 Logout(UC-AUTH-005)의 ABR(backend)를 구현한다 : ABR-IDENTITY-012 (docs/features/abr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-005, CTRL-AUTH-006
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-005 : Integration (무효화 후 요청 401) (TEST-SEC-013, 019) + 운영 Script `--dry-run`
    4. 보안 통제 검증 CTRL-AUTH-006 : Integration (기기 A Logout 후 B 사용 가능) (TEST-SEC-020)
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21070201/에 저장한다.
의존 : [TASK-21070101, TASK-21010201]

### Logout - ABR (mobile)
이름 : TASK-21070202
상태 : TODO
목표 : 
    - Domain 기능 21-07 Logout(UC-AUTH-005)의 ABR(mobile)를 구현한다 : ABR-IDENTITY-107 (docs/features/abr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-CLIENT-002
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-CLIENT-002 : Unit (mobile ABR : 정리 Port 호출) + 수동 기기 (TEST-SEC-064)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21070202/에 저장한다.
의존 : [TASK-20010102, TASK-21070301, TASK-21010202, TASK-21020102]

## 21-07 Logout IA

### Logout - IA (backend)
이름 : TASK-21070301
상태 : TODO
목표 : 
    - Domain 기능 21-07 Logout(UC-AUTH-005)의 IA(backend)를 구현한다 : IA-IDENTITY-003, 009 (docs/features/ia/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-005
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-005 : Integration (무효화 후 요청 401) (TEST-SEC-013, 019) + 운영 Script `--dry-run`
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21070301/에 저장한다.
의존 : [TASK-21070201, TASK-21010301]

### Logout - IA (mobile)
이름 : TASK-21070302
상태 : TODO
목표 : 
    - Domain 기능 21-07 Logout(UC-AUTH-005)의 IA(mobile)를 구현한다 : IA-IDENTITY-104, 105 (docs/features/ia/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. API Client·DTO 변환·오류 코드 Mapping 테스트(Fake HTTP)를 작성하고 mobile `ia` Tag 테스트가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21070302/에 저장한다.
의존 : [TASK-21070202, TASK-21010302]

## 21-07 Logout FD

### Logout - FD (backend)
이름 : TASK-21070401
상태 : TODO
목표 : 
    - Domain 기능 21-07 Logout(UC-AUTH-005)의 FD(backend)를 구현한다 : FD-IDENTITY-005 (docs/features/fd/backend.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21070401/에 저장한다.
의존 : [TASK-21070301, TASK-21010401]

### Logout - FD (mobile)
이름 : TASK-21070402
상태 : TODO
목표 : 
    - Domain 기능 21-07 Logout(UC-AUTH-005)의 FD(mobile)를 구현한다 : FD-IDENTITY-101 (docs/features/fd/mobile.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-CLIENT-002
완료 조건 :
    1. Widget 테스트와 `integration_test`(`device` Suite) 시나리오를 작성하고 mobile `fd` Tag 테스트가 통과한다. iOS 실행 확인은 사용자 Mac(WA-65, PLT-03)에서 하므로 이 TASK는 Android Emulator·Widget 테스트로 완료한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-CLIENT-002 : Unit (mobile ABR : 정리 Port 호출) + 수동 기기 (TEST-SEC-064)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21070402/에 저장한다.
의존 : [TASK-21070302, TASK-21070401, TASK-21010402]

## 21-08 계정삭제 EBR

### Account Deletion - EBR (backend)
이름 : TASK-21080101
상태 : TODO
목표 : 
    - Domain 기능 21-08 Account Deletion (재인증, 확정, 진행, SNS 연결 해제)(UC-USER-002)의 EBR(backend)를 구현한다 : EBR-IDENTITY-005, 006, 009, 010 (docs/features/ebr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-019, CTRL-AUTHZ-008
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-019 : Unit + Integration (재인증 없음·5분 경과·다른 SNS·다른 Session 거부) (TEST-SEC-014)
    4. 보안 통제 검증 CTRL-AUTHZ-008 : Unit (ABR : 결과별 Task 상태) + Contract (Fake Unlink Gateway 3종) (TEST-SEC-070) + 운영 Script `--dry-run`
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21080101/에 저장한다.
의존 : [TASK-20010101, TASK-22020401, TASK-23090401, TASK-24040401, TASK-21010101]

## 21-08 계정삭제 ABR

### Account Deletion - ABR (backend)
이름 : TASK-21080201
상태 : TODO
목표 : 
    - Domain 기능 21-08 Account Deletion (재인증, 확정, 진행, SNS 연결 해제)(UC-USER-002)의 ABR(backend)를 구현한다 : ABR-IDENTITY-014, 015, 016, 017 (docs/features/abr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-014, CTRL-AUTH-019, CTRL-DATA-005, CTRL-DATA-006, CTRL-AUTHZ-008, CTRL-LOG-001
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-014 : Unit (EBR 판정, FixedClock) + Integration (TEST-SEC-009)
    4. 보안 통제 검증 CTRL-AUTH-019 : Unit + Integration (재인증 없음·5분 경과·다른 SNS·다른 Session 거부) (TEST-SEC-014)
    5. 보안 통제 검증 CTRL-DATA-005 : E2E (삭제 후 Account ID로 Database·저장소 검색 0건, Deletion Record·Audit 제외) (TEST-SEC-061, 070)
    6. 보안 통제 검증 CTRL-DATA-006 : E2E (Web 삭제 → 로그인 불가)
    7. 보안 통제 검증 CTRL-AUTHZ-008 : Unit (ABR : 결과별 Task 상태) + Contract (Fake Unlink Gateway 3종) (TEST-SEC-070) + 운영 Script `--dry-run`
    8. 보안 통제 검증 CTRL-LOG-001 : Integration (이벤트별 필수 Field 있는 기록 생성) (TEST-SEC-066)
    9. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    10. 이 TASK에서 생성한 Test를 모두 통과한다.
    11. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21080201/에 저장한다.
의존 : [TASK-21080101, TASK-21010201]

### Account Deletion - ABR (mobile)
이름 : TASK-21080202
상태 : TODO
목표 : 
    - Domain 기능 21-08 Account Deletion (재인증, 확정, 진행, SNS 연결 해제)(UC-USER-002)의 ABR(mobile)를 구현한다 : ABR-IDENTITY-108 (docs/features/abr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-CLIENT-002
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-CLIENT-002 : Unit (mobile ABR : 정리 Port 호출) + 수동 기기 (TEST-SEC-064)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21080202/에 저장한다.
의존 : [TASK-20010102, TASK-21080301, TASK-21010202, TASK-21020102]

## 21-08 계정삭제 IA

### Account Deletion - IA (backend)
이름 : TASK-21080301
상태 : TODO
목표 : 
    - Domain 기능 21-08 Account Deletion (재인증, 확정, 진행, SNS 연결 해제)(UC-USER-002)의 IA(backend)를 구현한다 : IA-IDENTITY-004, 006, 007, 008, 009, 011, 012, 013, 014, 016, 017, 018 (docs/features/ia/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-019, CTRL-AUTHZ-008, CTRL-APP-006
    - OQ-DB-002 : IA-IDENTITY-008 Data Mapping에 Account Deletion 진행 기록(`account_deletion_step`)을 추가하고 구현한다.
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-019 : Unit + Integration (재인증 없음·5분 경과·다른 SNS·다른 Session 거부) (TEST-SEC-014)
    4. 보안 통제 검증 CTRL-AUTHZ-008 : Unit (ABR : 결과별 Task 상태) + Contract (Fake Unlink Gateway 3종) (TEST-SEC-070) + 운영 Script `--dry-run`
    5. 보안 통제 검증 CTRL-APP-006 : Integration (Token 없음·재사용·다른 Origin 제출 → 거부) (TEST-SEC-045)
    6. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    7. 이 TASK에서 생성한 Test를 모두 통과한다.
    8. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21080301/에 저장한다.
의존 : [TASK-21080201, TASK-21010301]

### Account Deletion - IA (mobile)
이름 : TASK-21080302
상태 : TODO
목표 : 
    - Domain 기능 21-08 Account Deletion (재인증, 확정, 진행, SNS 연결 해제)(UC-USER-002)의 IA(mobile)를 구현한다 : IA-IDENTITY-104, 105, 106 (docs/features/ia/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. API Client·DTO 변환·오류 코드 Mapping 테스트(Fake HTTP)를 작성하고 mobile `ia` Tag 테스트가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21080302/에 저장한다.
의존 : [TASK-21080202, TASK-21010302]

## 21-08 계정삭제 FD

### Account Deletion - FD (backend)
이름 : TASK-21080401
상태 : TODO
목표 : 
    - Domain 기능 21-08 Account Deletion (재인증, 확정, 진행, SNS 연결 해제)(UC-USER-002)의 FD(backend)를 구현한다 : FD-IDENTITY-001, 003, 005 (docs/features/fd/backend.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-023
    - 관리 명령 `export-deleted-accounts --since <ISO>`, `redelete-accounts --ids-stdin`(출력 `redeleted=N`, `remaining_deleted_accounts=N`)을 추가한다 (OQ-OPS-005, backup-restore.md 8절).
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-023 : 정적 검사 (Ruff·grep : `verify=False` 금지) + Integration (자체 서명 인증서 Mock 서버 연결 실패) (TEST-SEC-033)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21080401/에 저장한다.
의존 : [TASK-21080301, TASK-21010401]

### Account Deletion - FD (mobile)
이름 : TASK-21080402
상태 : TODO
목표 : 
    - Domain 기능 21-08 Account Deletion (재인증, 확정, 진행, SNS 연결 해제)(UC-USER-002)의 FD(mobile)를 구현한다 : FD-IDENTITY-101 (docs/features/fd/mobile.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-CLIENT-002
완료 조건 :
    1. Widget 테스트와 `integration_test`(`device` Suite) 시나리오를 작성하고 mobile `fd` Tag 테스트가 통과한다. iOS 실행 확인은 사용자 Mac(WA-65, PLT-03)에서 하므로 이 TASK는 Android Emulator·Widget 테스트로 완료한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-CLIENT-002 : Unit (mobile ABR : 정리 Port 호출) + 수동 기기 (TEST-SEC-064)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21080402/에 저장한다.
의존 : [TASK-21080302, TASK-21080401, TASK-21010402]

## 21-09 Identity정리 EBR

### Identity 배경 정리 - EBR (backend)
이름 : TASK-21090101
상태 : TODO
목표 : 
    - Domain 기능 21-09 Identity 배경 정리 (미인증 Account, 만료 Session·Link·Ticket·재인증)(UC-AUTH-002, 010)의 EBR(backend)를 구현한다 : EBR-IDENTITY-005, 006, 007, 009, 011 (docs/features/ebr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-020
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-020 : Unit + Integration (FixedClock 7일) (TEST-SEC-015)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21090101/에 저장한다.
의존 : [TASK-20010101, TASK-21080401, TASK-21010101]

## 21-09 Identity정리 ABR

### Identity 배경 정리 - ABR (backend)
이름 : TASK-21090201
상태 : TODO
목표 : 
    - Domain 기능 21-09 Identity 배경 정리 (미인증 Account, 만료 Session·Link·Ticket·재인증)(UC-AUTH-002, 010)의 ABR(backend)를 구현한다 : ABR-IDENTITY-018, 019 (docs/features/abr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-020, CTRL-DATA-004
    - OQ-DB-003 : `IdentityCleanupTaskRepository.delete_completed_before`(30일) 등 보존 정리 Method를 기능 설계에 추가하고 구현한다.
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-020 : Unit + Integration (FixedClock 7일) (TEST-SEC-015)
    4. 보안 통제 검증 CTRL-DATA-004 : Integration (FixedClock : 기간 경과 행·파일 삭제) (TEST-SEC-060)
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21090201/에 저장한다.
의존 : [TASK-21090101, TASK-21010201]

## 21-09 Identity정리 IA

### Identity 배경 정리 - IA (backend)
이름 : TASK-21090301
상태 : TODO
목표 : 
    - Domain 기능 21-09 Identity 배경 정리 (미인증 Account, 만료 Session·Link·Ticket·재인증)(UC-AUTH-002, 010)의 IA(backend)를 구현한다 : IA-IDENTITY-007, 008, 009, 010, 012, 015 (docs/features/ia/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - IA-IDENTITY-007 Job Payload 검증(entry-point-controls.md 5절)을 포함한다.
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21090301/에 저장한다.
의존 : [TASK-21090201, TASK-21010301]

## 21-09 Identity정리 FD

### Identity 배경 정리 - FD (backend)
이름 : TASK-21090401
상태 : TODO
목표 : 
    - Domain 기능 21-09 Identity 배경 정리 (미인증 Account, 만료 Session·Link·Ticket·재인증)(UC-AUTH-002, 010)의 FD(backend)를 구현한다 : FD-IDENTITY-005 (docs/features/fd/backend.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 관리 명령 `cleanup-tasks`, `close-cleanup-task --kind identity`(`MANUAL_CLOSED`, AUDIT-OPS-007)를 추가한다 (OQ-OPS-005, OQ-OPS-008, OQ-DB-006).
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21090401/에 저장한다.
의존 : [TASK-21090301, TASK-21010401]

## 21-10 동의문서 EBR

### 동의 문서 제공 - EBR (backend)
이름 : TASK-21100101
상태 : TODO
목표 : 
    - Domain 기능 21-10 동의 문서 제공(UC-AUTH-001, 002)의 EBR(backend)를 구현한다 : EBR-IDENTITY-004 (docs/features/ebr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-DATA-011
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-DATA-011 : Unit (EBR 동의 판정) + Integration (동의 없이 Account 생성 0건, 모든 Account에 버전·시각) (TEST-SEC-068)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21100101/에 저장한다.
의존 : [TASK-20010101, TASK-21010101]

## 21-10 동의문서 ABR

### 동의 문서 제공 - ABR (backend)
이름 : TASK-21100201
상태 : TODO
목표 : 
    - Domain 기능 21-10 동의 문서 제공(UC-AUTH-001, 002)의 ABR(backend)를 구현한다 : ABR-IDENTITY-021 (docs/features/abr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-DATA-011, CTRL-DATA-012
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-DATA-011 : Unit (EBR 동의 판정) + Integration (동의 없이 Account 생성 0건, 모든 Account에 버전·시각) (TEST-SEC-068)
    4. 보안 통제 검증 CTRL-DATA-012 : 수동 (로그인 전·후 열람) (TEST-SEC-069) + 출시 Checklist 검토
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21100201/에 저장한다.
의존 : [TASK-21100101, TASK-21010201]

## 21-10 동의문서 IA

### 동의 문서 제공 - IA (backend)
이름 : TASK-21100301
상태 : TODO
목표 : 
    - Domain 기능 21-10 동의 문서 제공(UC-AUTH-001, 002)의 IA(backend)를 구현한다 : IA-IDENTITY-005, 006, 020 (docs/features/ia/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-DATA-012
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-DATA-012 : 수동 (로그인 전·후 열람) (TEST-SEC-069) + 출시 Checklist 검토
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21100301/에 저장한다.
의존 : [TASK-21100201, TASK-21010301]

### 동의 문서 제공 - IA (mobile)
이름 : TASK-21100302
상태 : TODO
목표 : 
    - Domain 기능 21-10 동의 문서 제공(UC-AUTH-001, 002)의 IA(mobile)를 구현한다 : IA-IDENTITY-105 (docs/features/ia/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. API Client·DTO 변환·오류 코드 Mapping 테스트(Fake HTTP)를 작성하고 mobile `ia` Tag 테스트가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21100302/에 저장한다.
의존 : [TASK-20010102, TASK-21100301, TASK-21010302]

## 21-10 동의문서 FD

### 동의 문서 제공 - FD (backend)
이름 : TASK-21100401
상태 : TODO
목표 : 
    - Domain 기능 21-10 동의 문서 제공(UC-AUTH-001, 002)의 FD(backend)를 구현한다 : FD-IDENTITY-003 (docs/features/fd/backend.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-APP-005
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-APP-005 : Integration (XSS Payload가 Escape되어 출력) + 수동 (App 화면) (TEST-SEC-044)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21100401/에 저장한다.
의존 : [TASK-21100301, TASK-21010401]

## 21-11 Web계정삭제 EBR

### App 밖(Web) Account Deletion 요청 - EBR (backend)
이름 : TASK-21110101
상태 : TODO
목표 : 
    - Domain 기능 21-11 App 밖(Web) Account Deletion 요청 (WA-62)(UC-USER-002)의 EBR(backend)를 구현한다 : EBR-IDENTITY-005, 008, 010, 012 (docs/features/ebr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-DATA-006, CTRL-AUTH-008
    - AS-FEAT-021 : SEC-UNLINK-01(확인 결과 5분 경계)을 테스트한다 (docs/test/security-tests.md 5절).
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-DATA-006 : E2E (Web 삭제 → 로그인 불가)
    4. 보안 통제 검증 CTRL-AUTH-008 : Unit (EBR 판정) + Contract (Fake JWKS : 위조 서명·다른 aud·만료·nonce 불일치·재사용) (TEST-SEC-003, 004)
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21110101/에 저장한다.
의존 : [TASK-20010101, TASK-21080401, TASK-21010101]

## 21-11 Web계정삭제 ABR

### App 밖(Web) Account Deletion 요청 - ABR (backend)
이름 : TASK-21110201
상태 : TODO
목표 : 
    - Domain 기능 21-11 App 밖(Web) Account Deletion 요청 (WA-62)(UC-USER-002)의 ABR(backend)를 구현한다 : ABR-IDENTITY-020, 022, 023, 024 (docs/features/abr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-DATA-005, CTRL-DATA-006, CTRL-AUTH-008, CTRL-AUTH-014, CTRL-AUTHZ-008, CTRL-LOG-001
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-DATA-005 : E2E (삭제 후 Account ID로 Database·저장소 검색 0건, Deletion Record·Audit 제외) (TEST-SEC-061, 070)
    4. 보안 통제 검증 CTRL-DATA-006 : E2E (Web 삭제 → 로그인 불가)
    5. 보안 통제 검증 CTRL-AUTH-008 : Unit (EBR 판정) + Contract (Fake JWKS : 위조 서명·다른 aud·만료·nonce 불일치·재사용) (TEST-SEC-003, 004)
    6. 보안 통제 검증 CTRL-AUTH-014 : Unit (EBR 판정, FixedClock) + Integration (TEST-SEC-009)
    7. 보안 통제 검증 CTRL-AUTHZ-008 : Unit (ABR : 결과별 Task 상태) + Contract (Fake Unlink Gateway 3종) (TEST-SEC-070) + 운영 Script `--dry-run`
    8. 보안 통제 검증 CTRL-LOG-001 : Integration (이벤트별 필수 Field 있는 기록 생성) (TEST-SEC-066)
    9. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    10. 이 TASK에서 생성한 Test를 모두 통과한다.
    11. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21110201/에 저장한다.
의존 : [TASK-21110101, TASK-21010201]

## 21-11 Web계정삭제 IA

### App 밖(Web) Account Deletion 요청 - IA (backend)
이름 : TASK-21110301
상태 : TODO
목표 : 
    - Domain 기능 21-11 App 밖(Web) Account Deletion 요청 (WA-62)(UC-USER-002)의 IA(backend)를 구현한다 : IA-IDENTITY-006, 008, 011, 012, 014, 016, 017, 021, 022, 023 (docs/features/ia/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-APP-005, CTRL-APP-006, CTRL-DATA-006
    - OQ-DB-007 : IA-IDENTITY-022 `nonce`를 원문 대신 `nonce_hash`로 저장한다 (기능 설계 문서 갱신 포함).
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-APP-005 : Integration (XSS Payload가 Escape되어 출력) + 수동 (App 화면) (TEST-SEC-044)
    4. 보안 통제 검증 CTRL-APP-006 : Integration (Token 없음·재사용·다른 Origin 제출 → 거부) (TEST-SEC-045)
    5. 보안 통제 검증 CTRL-DATA-006 : E2E (Web 삭제 → 로그인 불가)
    6. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    7. 이 TASK에서 생성한 Test를 모두 통과한다.
    8. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21110301/에 저장한다.
의존 : [TASK-21110201, TASK-21010301]

## 21-11 Web계정삭제 FD

### App 밖(Web) Account Deletion 요청 - FD (backend)
이름 : TASK-21110401
상태 : TODO
목표 : 
    - Domain 기능 21-11 App 밖(Web) Account Deletion 요청 (WA-62)(UC-USER-002)의 FD(backend)를 구현한다 : FD-IDENTITY-001, 003, 005, 006 (docs/features/fd/backend.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTH-023, CTRL-APP-005
    - AS-FEAT-021 : `encrypted_unlink_value` 인증 암호화(Nonce, 행 ID Associated Data)와 SEC-UNLINK-02 ~ 06, 09 테스트를 구현한다.
    - OQ-TEST-006·OQ-DB-005 : `UNLINK_VALUE_ENCRYPTION_KEY`를 env.example `[Secret]`에 Key·설명으로 추가하고 Settings 검증(Fail Fast)을 넣는다. Test Host 값은 사용자가 env.test.local에 넣는다.
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTH-023 : 정적 검사 (Ruff·grep : `verify=False` 금지) + Integration (자체 서명 인증서 Mock 서버 연결 실패) (TEST-SEC-033)
    4. 보안 통제 검증 CTRL-APP-005 : Integration (XSS Payload가 Escape되어 출력) + 수동 (App 화면) (TEST-SEC-044)
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21110401/에 저장한다.
의존 : [TASK-21110301, TASK-21010401]

## 21-12 재동의 EBR

### 약관·처리방침 재동의·동의 전 기능 제한 - EBR (backend)
이름 : TASK-21120101
상태 : TODO
목표 : 
    - Domain 기능 21-12 약관·처리방침 재동의·동의 전 기능 제한 (WA-64)(UC-AUTH-010)의 EBR(backend)를 구현한다 : EBR-IDENTITY-013 (docs/features/ebr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-DATA-011
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-DATA-011 : Unit (EBR 동의 판정) + Integration (동의 없이 Account 생성 0건, 모든 Account에 버전·시각) (TEST-SEC-068)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21120101/에 저장한다.
의존 : [TASK-20010101, TASK-21060401, TASK-21100401, TASK-21010101]

## 21-12 재동의 ABR

### 약관·처리방침 재동의·동의 전 기능 제한 - ABR (backend)
이름 : TASK-21120201
상태 : TODO
목표 : 
    - Domain 기능 21-12 약관·처리방침 재동의·동의 전 기능 제한 (WA-64)(UC-AUTH-010)의 ABR(backend)를 구현한다 : ABR-IDENTITY-010, 013, 025 (docs/features/abr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-DATA-011, CTRL-LOG-001
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-DATA-011 : Unit (EBR 동의 판정) + Integration (동의 없이 Account 생성 0건, 모든 Account에 버전·시각) (TEST-SEC-068)
    4. 보안 통제 검증 CTRL-LOG-001 : Integration (이벤트별 필수 Field 있는 기록 생성) (TEST-SEC-066)
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21120201/에 저장한다.
의존 : [TASK-21120101, TASK-21010201]

### 약관·처리방침 재동의·동의 전 기능 제한 - ABR (mobile)
이름 : TASK-21120202
상태 : TODO
목표 : 
    - Domain 기능 21-12 약관·처리방침 재동의·동의 전 기능 제한 (WA-64)(UC-AUTH-010)의 ABR(mobile)를 구현한다 : ABR-IDENTITY-109 (docs/features/abr/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-DATA-011
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-DATA-011 : Unit (EBR 동의 판정) + Integration (동의 없이 Account 생성 0건, 모든 Account에 버전·시각) (TEST-SEC-068)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21120202/에 저장한다.
의존 : [TASK-20010102, TASK-21120301, TASK-21010202, TASK-21020102]

## 21-12 재동의 IA

### 약관·처리방침 재동의·동의 전 기능 제한 - IA (backend)
이름 : TASK-21120301
상태 : TODO
목표 : 
    - Domain 기능 21-12 약관·처리방침 재동의·동의 전 기능 제한 (WA-64)(UC-AUTH-010)의 IA(backend)를 구현한다 : IA-IDENTITY-003, 004, 008, 020 (docs/features/ia/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-DATA-011
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-DATA-011 : Unit (EBR 동의 판정) + Integration (동의 없이 Account 생성 0건, 모든 Account에 버전·시각) (TEST-SEC-068)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21120301/에 저장한다.
의존 : [TASK-21120201, TASK-21010301]

### 약관·처리방침 재동의·동의 전 기능 제한 - IA (mobile)
이름 : TASK-21120302
상태 : TODO
목표 : 
    - Domain 기능 21-12 약관·처리방침 재동의·동의 전 기능 제한 (WA-64)(UC-AUTH-010)의 IA(mobile)를 구현한다 : IA-IDENTITY-105, 107 (docs/features/ia/identity.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. API Client·DTO 변환·오류 코드 Mapping 테스트(Fake HTTP)를 작성하고 mobile `ia` Tag 테스트가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21120302/에 저장한다.
의존 : [TASK-21120202, TASK-21010302]

## 21-12 재동의 FD

### 약관·처리방침 재동의·동의 전 기능 제한 - FD (backend)
이름 : TASK-21120401
상태 : TODO
목표 : 
    - Domain 기능 21-12 약관·처리방침 재동의·동의 전 기능 제한 (WA-64)(UC-AUTH-010)의 FD(backend)를 구현한다 : FD-IDENTITY-005 (docs/features/fd/backend.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21120401/에 저장한다.
의존 : [TASK-21120301, TASK-21010401]

### 약관·처리방침 재동의·동의 전 기능 제한 - FD (mobile)
이름 : TASK-21120402
상태 : TODO
목표 : 
    - Domain 기능 21-12 약관·처리방침 재동의·동의 전 기능 제한 (WA-64)(UC-AUTH-010)의 FD(mobile)를 구현한다 : FD-IDENTITY-101 (docs/features/fd/mobile.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Widget 테스트와 `integration_test`(`device` Suite) 시나리오를 작성하고 mobile `fd` Tag 테스트가 통과한다. iOS 실행 확인은 사용자 Mac(WA-65, PLT-03)에서 하므로 이 TASK는 Android Emulator·Widget 테스트로 완료한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-21120402/에 저장한다.
의존 : [TASK-21120302, TASK-21120401, TASK-21010402]

## 22-01 칼로리목표 EBR

### Daily Calorie Goal 조회·변경·기본값 복원 - EBR (backend)
이름 : TASK-22010101
상태 : TODO
목표 : 
    - Domain 기능 22-01 Daily Calorie Goal 조회·변경·기본값 복원(UC-USER-001)의 EBR(backend)를 구현한다 : EBR-PROFILE-001 (docs/features/ebr/profile.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-APP-002
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-APP-002 : Unit (EBR 경계값)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-22010101/에 저장한다.
의존 : [TASK-20010101, TASK-21060401]

### Daily Calorie Goal 조회·변경·기본값 복원 - EBR (mobile)
이름 : TASK-22010102
상태 : TODO
목표 : 
    - Domain 기능 22-01 Daily Calorie Goal 조회·변경·기본값 복원(UC-USER-001)의 EBR(mobile)를 구현한다 : EBR-PROFILE-101 (docs/features/ebr/profile.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-22010102/에 저장한다.
의존 : [TASK-20010102]

## 22-01 칼로리목표 ABR

### Daily Calorie Goal 조회·변경·기본값 복원 - ABR (backend)
이름 : TASK-22010201
상태 : TODO
목표 : 
    - Domain 기능 22-01 Daily Calorie Goal 조회·변경·기본값 복원(UC-USER-001)의 ABR(backend)를 구현한다 : ABR-PROFILE-001, 002, 003 (docs/features/abr/profile.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTHZ-001
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTHZ-001 : Unit (ABR : Context 없으면 호출 불가) + Contract (Body에 accountId → 422) (TEST-SEC-027)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-22010201/에 저장한다.
의존 : [TASK-22010101]

### Daily Calorie Goal 조회·변경·기본값 복원 - ABR (mobile)
이름 : TASK-22010202
상태 : TODO
목표 : 
    - Domain 기능 22-01 Daily Calorie Goal 조회·변경·기본값 복원(UC-USER-001)의 ABR(mobile)를 구현한다 : ABR-PROFILE-101 (docs/features/abr/profile.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-22010202/에 저장한다.
의존 : [TASK-22010102, TASK-22010301]

## 22-01 칼로리목표 IA

### Daily Calorie Goal 조회·변경·기본값 복원 - IA (backend)
이름 : TASK-22010301
상태 : TODO
목표 : 
    - Domain 기능 22-01 Daily Calorie Goal 조회·변경·기본값 복원(UC-USER-001)의 IA(backend)를 구현한다 : IA-PROFILE-001, 003 (docs/features/ia/profile.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTHZ-002, CTRL-APP-001, CTRL-APP-003
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTHZ-002 : Integration (User A로 User B Resource 조회·수정·삭제 → 404, 0건 변경) (TEST-SEC-025)
    4. 보안 통제 검증 CTRL-APP-001 : Contract (경계값·위반 값·알 수 없는 Field·허용 외 Content-Type → 400/422, 저장 0건) (TEST-SEC-042, 053)
    5. 보안 통제 검증 CTRL-APP-003 : Contract (해당 Field 포함 요청 → 422, 저장 값 불변) (TEST-SEC-027)
    6. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    7. 이 TASK에서 생성한 Test를 모두 통과한다.
    8. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-22010301/에 저장한다.
의존 : [TASK-22010201]

### Daily Calorie Goal 조회·변경·기본값 복원 - IA (mobile)
이름 : TASK-22010302
상태 : TODO
목표 : 
    - Domain 기능 22-01 Daily Calorie Goal 조회·변경·기본값 복원(UC-USER-001)의 IA(mobile)를 구현한다 : IA-PROFILE-101, 102 (docs/features/ia/profile.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. API Client·DTO 변환·오류 코드 Mapping 테스트(Fake HTTP)를 작성하고 mobile `ia` Tag 테스트가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-22010302/에 저장한다.
의존 : [TASK-22010202]

## 22-01 칼로리목표 FD

### Daily Calorie Goal 조회·변경·기본값 복원 - FD (backend)
이름 : TASK-22010401
상태 : TODO
목표 : 
    - Domain 기능 22-01 Daily Calorie Goal 조회·변경·기본값 복원(UC-USER-001)의 FD(backend)를 구현한다 : FD-PROFILE-001 (docs/features/fd/backend.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - Revision `0004_profile_tables`를 작성한다 (migration-plan.md 2절).
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-22010401/에 저장한다.
의존 : [TASK-22010301]

### Daily Calorie Goal 조회·변경·기본값 복원 - FD (mobile)
이름 : TASK-22010402
상태 : TODO
목표 : 
    - Domain 기능 22-01 Daily Calorie Goal 조회·변경·기본값 복원(UC-USER-001)의 FD(mobile)를 구현한다 : FD-PROFILE-101 (docs/features/fd/mobile.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Widget 테스트와 `integration_test`(`device` Suite) 시나리오를 작성하고 mobile `fd` Tag 테스트가 통과한다. iOS 실행 확인은 사용자 Mac(WA-65, PLT-03)에서 하므로 이 TASK는 Android Emulator·Widget 테스트로 완료한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-22010402/에 저장한다.
의존 : [TASK-22010302, TASK-22010401]

## 22-02 Profile수명 EBR

### Profile Account 수명주기 반응 - EBR (backend)
이름 : TASK-22020101
상태 : TODO
목표 : 
    - Domain 기능 22-02 Profile Account 수명주기 반응 (기본 Goal 생성, 데이터 삭제)(UC-AUTH-001, 002, UC-USER-002)의 EBR(backend)를 구현한다 : EBR-PROFILE-001 (docs/features/ebr/profile.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-22020101/에 저장한다.
의존 : [TASK-20010101, TASK-21010401, TASK-21020401, TASK-22010401, TASK-22010101]

## 22-02 Profile수명 ABR

### Profile Account 수명주기 반응 - ABR (backend)
이름 : TASK-22020201
상태 : TODO
목표 : 
    - Domain 기능 22-02 Profile Account 수명주기 반응 (기본 Goal 생성, 데이터 삭제)(UC-AUTH-001, 002, UC-USER-002)의 ABR(backend)를 구현한다 : ABR-PROFILE-004, 005 (docs/features/abr/profile.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-DATA-005
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-DATA-005 : E2E (삭제 후 Account ID로 Database·저장소 검색 0건, Deletion Record·Audit 제외) (TEST-SEC-061, 070)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-22020201/에 저장한다.
의존 : [TASK-22020101, TASK-22010201]

## 22-02 Profile수명 IA

### Profile Account 수명주기 반응 - IA (backend)
이름 : TASK-22020301
상태 : TODO
목표 : 
    - Domain 기능 22-02 Profile Account 수명주기 반응 (기본 Goal 생성, 데이터 삭제)(UC-AUTH-001, 002, UC-USER-002)의 IA(backend)를 구현한다 : IA-PROFILE-002, 003 (docs/features/ia/profile.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - IA-PROFILE-002 Job Payload 검증(entry-point-controls.md 5절)을 포함한다.
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-22020301/에 저장한다.
의존 : [TASK-22020201, TASK-22010301]

## 22-02 Profile수명 FD

### Profile Account 수명주기 반응 - FD (backend)
이름 : TASK-22020401
상태 : TODO
목표 : 
    - Domain 기능 22-02 Profile Account 수명주기 반응 (기본 Goal 생성, 데이터 삭제)(UC-AUTH-001, 002, UC-USER-002)의 FD(backend)를 구현한다 : FD-PROFILE-001 (docs/features/fd/backend.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-22020401/에 저장한다.
의존 : [TASK-22020301, TASK-22010401]

## 23-01 기록시작 EBR

### 식사 기록 시작·Meal Photo 등록·다시 촬영 - EBR (backend)
이름 : TASK-23010101
상태 : TODO
목표 : 
    - Domain 기능 23-01 식사 기록 시작·Meal Photo 등록·다시 촬영(UC-MEAL-001)의 EBR(backend)를 구현한다 : EBR-MEAL-001, 005, 006 (docs/features/ebr/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-APP-012
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-APP-012 : Integration (위장 형식·손상·Bomb·5MB 초과 거부, 임시 파일 잔존 없음) (TEST-SEC-050)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23010101/에 저장한다.
의존 : [TASK-20010101, TASK-24010401, TASK-24030401]

### 식사 기록 시작·Meal Photo 등록·다시 촬영 - EBR (mobile)
이름 : TASK-23010102
상태 : TODO
목표 : 
    - Domain 기능 23-01 식사 기록 시작·Meal Photo 등록·다시 촬영(UC-MEAL-001)의 EBR(mobile)를 구현한다 : EBR-MEAL-101 (docs/features/ebr/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23010102/에 저장한다.
의존 : [TASK-20010102]

## 23-01 기록시작 ABR

### 식사 기록 시작·Meal Photo 등록·다시 촬영 - ABR (backend)
이름 : TASK-23010201
상태 : TODO
목표 : 
    - Domain 기능 23-01 식사 기록 시작·Meal Photo 등록·다시 촬영(UC-MEAL-001)의 ABR(backend)를 구현한다 : ABR-MEAL-001, 002, 011 (docs/features/abr/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTHZ-001, CTRL-APP-008, CTRL-LOG-001
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTHZ-001 : Unit (ABR : Context 없으면 호출 불가) + Contract (Body에 accountId → 422) (TEST-SEC-027)
    4. 보안 통제 검증 CTRL-APP-008 : Integration (각 RL 초과 → 429 + Audit) (TEST-SEC-046)
    5. 보안 통제 검증 CTRL-LOG-001 : Integration (이벤트별 필수 Field 있는 기록 생성) (TEST-SEC-066)
    6. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    7. 이 TASK에서 생성한 Test를 모두 통과한다.
    8. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23010201/에 저장한다.
의존 : [TASK-23010101]

### 식사 기록 시작·Meal Photo 등록·다시 촬영 - ABR (mobile)
이름 : TASK-23010202
상태 : TODO
목표 : 
    - Domain 기능 23-01 식사 기록 시작·Meal Photo 등록·다시 촬영(UC-MEAL-001)의 ABR(mobile)를 구현한다 : ABR-MEAL-101, 102 (docs/features/abr/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-CLIENT-002
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-CLIENT-002 : Unit (mobile ABR : 정리 Port 호출) + 수동 기기 (TEST-SEC-064)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23010202/에 저장한다.
의존 : [TASK-23010102, TASK-23010301]

## 23-01 기록시작 IA

### 식사 기록 시작·Meal Photo 등록·다시 촬영 - IA (backend)
이름 : TASK-23010301
상태 : TODO
목표 : 
    - Domain 기능 23-01 식사 기록 시작·Meal Photo 등록·다시 촬영(UC-MEAL-001)의 IA(backend)를 구현한다 : IA-MEAL-001, 005, 007, 008, 009, 012 (docs/features/ia/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-APP-011, CTRL-APP-012, CTRL-APP-013, CTRL-AUTHZ-002
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-APP-011 : Contract (경로 문자 포함 식별자 → 422/404) + Unit (경로 생성) (TEST-SEC-049)
    4. 보안 통제 검증 CTRL-APP-012 : Integration (위장 형식·손상·Bomb·5MB 초과 거부, 임시 파일 잔존 없음) (TEST-SEC-050)
    5. 보안 통제 검증 CTRL-APP-013 : Integration (GPS EXIF 사진 → 저장본·AI 전송본에 위치 없음) (TEST-SEC-051)
    6. 보안 통제 검증 CTRL-AUTHZ-002 : Integration (User A로 User B Resource 조회·수정·삭제 → 404, 0건 변경) (TEST-SEC-025)
    7. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    8. 이 TASK에서 생성한 Test를 모두 통과한다.
    9. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23010301/에 저장한다.
의존 : [TASK-23010201]

### 식사 기록 시작·Meal Photo 등록·다시 촬영 - IA (mobile)
이름 : TASK-23010302
상태 : TODO
목표 : 
    - Domain 기능 23-01 식사 기록 시작·Meal Photo 등록·다시 촬영(UC-MEAL-001)의 IA(mobile)를 구현한다 : IA-MEAL-101, 104, 105, 106 (docs/features/ia/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-CLIENT-005, CTRL-CLIENT-007
완료 조건 :
    1. API Client·DTO 변환·오류 코드 Mapping 테스트(Fake HTTP)를 작성하고 mobile `ia` Tag 테스트가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-CLIENT-005 : 빌드 검사 (병합된 Manifest·Info.plist 권한 목록 = 허용 목록) (TEST-SEC-065)
    4. 보안 통제 검증 CTRL-CLIENT-007 : Unit (변환 결과에 EXIF 없음 — Fake/실제 Converter 계약) + Server 측 CTRL-APP-013으로 이중 확인
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23010302/에 저장한다.
의존 : [TASK-23010202]

## 23-01 기록시작 FD

### 식사 기록 시작·Meal Photo 등록·다시 촬영 - FD (backend)
이름 : TASK-23010401
상태 : TODO
목표 : 
    - Domain 기능 23-01 식사 기록 시작·Meal Photo 등록·다시 촬영(UC-MEAL-001)의 FD(backend)를 구현한다 : FD-MEAL-001, 002, 003 (docs/features/fd/backend.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-APP-011, CTRL-APP-013, CTRL-APP-014
    - meal Schema Revision과 마지막 Revision `0007_ops_readonly_grants`(ops_readonly 열 단위 SELECT, `DB_OPS_READONLY_ROLE` 없으면 건너뜀, OQ-SECARCH-010)를 작성한다 (migration-plan.md 2절, AS-15-01).
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-APP-011 : Contract (경로 문자 포함 식별자 → 422/404) + Unit (경로 생성) (TEST-SEC-049)
    4. 보안 통제 검증 CTRL-APP-013 : Integration (GPS EXIF 사진 → 저장본·AI 전송본에 위치 없음) (TEST-SEC-051)
    5. 보안 통제 검증 CTRL-APP-014 : 정적 검사 (Compose Mount 대상) + Integration (파일 권한)
    6. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    7. 이 TASK에서 생성한 Test를 모두 통과한다.
    8. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23010401/에 저장한다.
의존 : [TASK-23010301]

### 식사 기록 시작·Meal Photo 등록·다시 촬영 - FD (mobile)
이름 : TASK-23010402
상태 : TODO
목표 : 
    - Domain 기능 23-01 식사 기록 시작·Meal Photo 등록·다시 촬영(UC-MEAL-001)의 FD(mobile)를 구현한다 : FD-MEAL-101, 102, 103 (+ Platform-Specific) (docs/features/fd/mobile.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-CLIENT-005, CTRL-CLIENT-007
완료 조건 :
    1. Widget 테스트와 `integration_test`(`device` Suite) 시나리오를 작성하고 mobile `fd` Tag 테스트가 통과한다. iOS 실행 확인은 사용자 Mac(WA-65, PLT-03)에서 하므로 이 TASK는 Android Emulator·Widget 테스트로 완료한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-CLIENT-005 : 빌드 검사 (병합된 Manifest·Info.plist 권한 목록 = 허용 목록) (TEST-SEC-065)
    4. 보안 통제 검증 CTRL-CLIENT-007 : Unit (변환 결과에 EXIF 없음 — Fake/실제 Converter 계약) + Server 측 CTRL-APP-013으로 이중 확인
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23010402/에 저장한다.
의존 : [TASK-23010302, TASK-23010401]

## 23-02 음식인식 EBR

### Food Recognition·Manual Entry 추정 - EBR (backend)
이름 : TASK-23020101
상태 : TODO
목표 : 
    - Domain 기능 23-02 Food Recognition·Manual Entry 추정(UC-MEAL-001)의 EBR(backend)를 구현한다 : EBR-MEAL-002, 003, 004, 006 (docs/features/ebr/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-APP-010
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-APP-010 : Unit (EBR 범위 판정) + Contract (Fake AI : 지시문 사진·텍스트, Schema 밖·범위 밖 응답 → 저장 0건) (TEST-SEC-048)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23020101/에 저장한다.
의존 : [TASK-20010101, TASK-23010401, TASK-23010101]

## 23-02 음식인식 ABR

### Food Recognition·Manual Entry 추정 - ABR (backend)
이름 : TASK-23020201
상태 : TODO
목표 : 
    - Domain 기능 23-02 Food Recognition·Manual Entry 추정(UC-MEAL-001)의 ABR(backend)를 구현한다 : ABR-MEAL-003, 004 (docs/features/abr/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTHZ-006, CTRL-APP-016
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTHZ-006 : Unit (EBR) + Integration (동시 31요청 → 30건 예약, 재전송 이중 차감 없음) (TEST-SEC-028)
    4. 보안 통제 검증 CTRL-APP-016 : Integration (같은 요청 재전송 → 1건·1회 차감) (TEST-SEC-054)
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23020201/에 저장한다.
의존 : [TASK-23020101, TASK-23010201]

### Food Recognition·Manual Entry 추정 - ABR (mobile)
이름 : TASK-23020202
상태 : TODO
목표 : 
    - Domain 기능 23-02 Food Recognition·Manual Entry 추정(UC-MEAL-001)의 ABR(mobile)를 구현한다 : ABR-MEAL-102, 103 (docs/features/abr/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23020202/에 저장한다.
의존 : [TASK-20010102, TASK-23020301, TASK-23010202, TASK-23010102]

## 23-02 음식인식 IA

### Food Recognition·Manual Entry 추정 - IA (backend)
이름 : TASK-23020301
상태 : TODO
목표 : 
    - Domain 기능 23-02 Food Recognition·Manual Entry 추정(UC-MEAL-001)의 IA(backend)를 구현한다 : IA-MEAL-001, 005, 010, 012 (docs/features/ia/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-APP-010, CTRL-DATA-003, CTRL-AUTH-023, CTRL-NET-010
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-APP-010 : Unit (EBR 범위 판정) + Contract (Fake AI : 지시문 사진·텍스트, Schema 밖·범위 밖 응답 → 저장 0건) (TEST-SEC-048)
    4. 보안 통제 검증 CTRL-DATA-003 : Contract (Fake 수신 서버가 받은 Body·Header에 금지 항목 0건) (TEST-SEC-059)
    5. 보안 통제 검증 CTRL-AUTH-023 : 정적 검사 (Ruff·grep : `verify=False` 금지) + Integration (자체 서명 인증서 Mock 서버 연결 실패) (TEST-SEC-033)
    6. 보안 통제 검증 CTRL-NET-010 : Contract (Gateway가 설정 Base URL만 사용) + 배포 후 점검 (`db` Outbound 실패)
    7. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    8. 이 TASK에서 생성한 Test를 모두 통과한다.
    9. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23020301/에 저장한다.
의존 : [TASK-23020201, TASK-23010301]

### Food Recognition·Manual Entry 추정 - IA (mobile)
이름 : TASK-23020302
상태 : TODO
목표 : 
    - Domain 기능 23-02 Food Recognition·Manual Entry 추정(UC-MEAL-001)의 IA(mobile)를 구현한다 : IA-MEAL-102, 104 (docs/features/ia/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. API Client·DTO 변환·오류 코드 Mapping 테스트(Fake HTTP)를 작성하고 mobile `ia` Tag 테스트가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23020302/에 저장한다.
의존 : [TASK-23020202, TASK-23010302]

## 23-02 음식인식 FD

### Food Recognition·Manual Entry 추정 - FD (backend)
이름 : TASK-23020401
상태 : TODO
목표 : 
    - Domain 기능 23-02 Food Recognition·Manual Entry 추정(UC-MEAL-001)의 FD(backend)를 구현한다 : FD-MEAL-001, 004 (docs/features/fd/backend.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-DATA-003, CTRL-AUTH-023
    - AI Adapter(Anthropic 기본, 설정값 `AI_PROVIDER`·`AI_MODEL`, WA-59)와 런타임 Fake AI Gateway(`AI_PROVIDER=fake`, 결정적 규칙, test-environment.md)를 구현한다. 자동 Suite에서 실제 AI 호출은 0이다.
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-DATA-003 : Contract (Fake 수신 서버가 받은 Body·Header에 금지 항목 0건) (TEST-SEC-059)
    4. 보안 통제 검증 CTRL-AUTH-023 : 정적 검사 (Ruff·grep : `verify=False` 금지) + Integration (자체 서명 인증서 Mock 서버 연결 실패) (TEST-SEC-033)
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23020401/에 저장한다.
의존 : [TASK-23020301, TASK-23010401]

### Food Recognition·Manual Entry 추정 - FD (mobile)
이름 : TASK-23020402
상태 : TODO
목표 : 
    - Domain 기능 23-02 Food Recognition·Manual Entry 추정(UC-MEAL-001)의 FD(mobile)를 구현한다 : FD-MEAL-104 (docs/features/fd/mobile.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Widget 테스트와 `integration_test`(`device` Suite) 시나리오를 작성하고 mobile `fd` Tag 테스트가 통과한다. iOS 실행 확인은 사용자 Mac(WA-65, PLT-03)에서 하므로 이 TASK는 Android Emulator·Widget 테스트로 완료한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23020402/에 저장한다.
의존 : [TASK-23020302, TASK-23020401, TASK-23010402]

## 23-03 인식결과수정 EBR

### Recognition Result 수정 - EBR (backend)
이름 : TASK-23030101
상태 : TODO
목표 : 
    - Domain 기능 23-03 Recognition Result 수정 (저장 전 Food Item 수정·추가·제외)(UC-MEAL-001)의 EBR(backend)를 구현한다 : EBR-MEAL-002, 003, 006 (docs/features/ebr/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-APP-002, CTRL-APP-003
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-APP-002 : Unit (EBR 경계값)
    4. 보안 통제 검증 CTRL-APP-003 : Contract (해당 Field 포함 요청 → 422, 저장 값 불변) (TEST-SEC-027)
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23030101/에 저장한다.
의존 : [TASK-20010101, TASK-23020401, TASK-23010101]

## 23-03 인식결과수정 ABR

### Recognition Result 수정 - ABR (backend)
이름 : TASK-23030201
상태 : TODO
목표 : 
    - Domain 기능 23-03 Recognition Result 수정 (저장 전 Food Item 수정·추가·제외)(UC-MEAL-001)의 ABR(backend)를 구현한다 : ABR-MEAL-005, 006, 007 (docs/features/abr/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTHZ-001, CTRL-AUTHZ-003, CTRL-AUTHZ-006
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTHZ-001 : Unit (ABR : Context 없으면 호출 불가) + Contract (Body에 accountId → 422) (TEST-SEC-027)
    4. 보안 통제 검증 CTRL-AUTHZ-003 : Integration (응답 동일 + Audit 생성) (TEST-SEC-025, 066)
    5. 보안 통제 검증 CTRL-AUTHZ-006 : Unit (EBR) + Integration (동시 31요청 → 30건 예약, 재전송 이중 차감 없음) (TEST-SEC-028)
    6. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    7. 이 TASK에서 생성한 Test를 모두 통과한다.
    8. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23030201/에 저장한다.
의존 : [TASK-23030101, TASK-23010201]

### Recognition Result 수정 - ABR (mobile)
이름 : TASK-23030202
상태 : TODO
목표 : 
    - Domain 기능 23-03 Recognition Result 수정 (저장 전 Food Item 수정·추가·제외)(UC-MEAL-001)의 ABR(mobile)를 구현한다 : ABR-MEAL-102 (docs/features/abr/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23030202/에 저장한다.
의존 : [TASK-20010102, TASK-23030301, TASK-23010202, TASK-23010102]

## 23-03 인식결과수정 IA

### Recognition Result 수정 - IA (backend)
이름 : TASK-23030301
상태 : TODO
목표 : 
    - Domain 기능 23-03 Recognition Result 수정 (저장 전 Food Item 수정·추가·제외)(UC-MEAL-001)의 IA(backend)를 구현한다 : IA-MEAL-001, 005, 010, 012 (docs/features/ia/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-APP-003, CTRL-AUTHZ-002
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-APP-003 : Contract (해당 Field 포함 요청 → 422, 저장 값 불변) (TEST-SEC-027)
    4. 보안 통제 검증 CTRL-AUTHZ-002 : Integration (User A로 User B Resource 조회·수정·삭제 → 404, 0건 변경) (TEST-SEC-025)
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23030301/에 저장한다.
의존 : [TASK-23030201, TASK-23010301]

### Recognition Result 수정 - IA (mobile)
이름 : TASK-23030302
상태 : TODO
목표 : 
    - Domain 기능 23-03 Recognition Result 수정 (저장 전 Food Item 수정·추가·제외)(UC-MEAL-001)의 IA(mobile)를 구현한다 : IA-MEAL-102, 104 (docs/features/ia/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. API Client·DTO 변환·오류 코드 Mapping 테스트(Fake HTTP)를 작성하고 mobile `ia` Tag 테스트가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23030302/에 저장한다.
의존 : [TASK-23030202, TASK-23010302]

## 23-03 인식결과수정 FD

### Recognition Result 수정 - FD (backend)
이름 : TASK-23030401
상태 : TODO
목표 : 
    - Domain 기능 23-03 Recognition Result 수정 (저장 전 Food Item 수정·추가·제외)(UC-MEAL-001)의 FD(backend)를 구현한다 : FD-MEAL-001, 004 (docs/features/fd/backend.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23030401/에 저장한다.
의존 : [TASK-23030301, TASK-23010401]

### Recognition Result 수정 - FD (mobile)
이름 : TASK-23030402
상태 : TODO
목표 : 
    - Domain 기능 23-03 Recognition Result 수정 (저장 전 Food Item 수정·추가·제외)(UC-MEAL-001)의 FD(mobile)를 구현한다 : FD-MEAL-104 (docs/features/fd/mobile.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Widget 테스트와 `integration_test`(`device` Suite) 시나리오를 작성하고 mobile `fd` Tag 테스트가 통과한다. iOS 실행 확인은 사용자 Mac(WA-65, PLT-03)에서 하므로 이 TASK는 Android Emulator·Widget 테스트로 완료한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23030402/에 저장한다.
의존 : [TASK-23030302, TASK-23030401, TASK-23010402]

## 23-04 기록저장 EBR

### Meal Record 저장 - EBR (backend)
이름 : TASK-23040101
상태 : TODO
목표 : 
    - Domain 기능 23-04 Meal Record 저장 (일반·Direct Entry)(UC-MEAL-001)의 EBR(backend)를 구현한다 : EBR-MEAL-005, 006, 007 (docs/features/ebr/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-APP-002
    - OQ-FEAT-002 : 미래 식사 일시 허용 범위는 AS-FEAT-007(+5분)로 구현하고 Q-35 답변 시 설정값만 바꾼다.
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-APP-002 : Unit (EBR 경계값)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23040101/에 저장한다.
의존 : [TASK-20010101, TASK-23030401, TASK-23010101]

## 23-04 기록저장 ABR

### Meal Record 저장 - ABR (backend)
이름 : TASK-23040201
상태 : TODO
목표 : 
    - Domain 기능 23-04 Meal Record 저장 (일반·Direct Entry)(UC-MEAL-001)의 ABR(backend)를 구현한다 : ABR-MEAL-008, 009 (docs/features/abr/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-APP-016, CTRL-AUTHZ-001
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-APP-016 : Integration (같은 요청 재전송 → 1건·1회 차감) (TEST-SEC-054)
    4. 보안 통제 검증 CTRL-AUTHZ-001 : Unit (ABR : Context 없으면 호출 불가) + Contract (Body에 accountId → 422) (TEST-SEC-027)
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23040201/에 저장한다.
의존 : [TASK-23040101, TASK-23010201]

### Meal Record 저장 - ABR (mobile)
이름 : TASK-23040202
상태 : TODO
목표 : 
    - Domain 기능 23-04 Meal Record 저장 (일반·Direct Entry)(UC-MEAL-001)의 ABR(mobile)를 구현한다 : ABR-MEAL-102, 103 (docs/features/abr/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23040202/에 저장한다.
의존 : [TASK-20010102, TASK-23040301, TASK-23010202, TASK-23010102]

## 23-04 기록저장 IA

### Meal Record 저장 - IA (backend)
이름 : TASK-23040301
상태 : TODO
목표 : 
    - Domain 기능 23-04 Meal Record 저장 (일반·Direct Entry)(UC-MEAL-001)의 IA(backend)를 구현한다 : IA-MEAL-001, 005, 006, 007 (docs/features/ia/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTHZ-002
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTHZ-002 : Integration (User A로 User B Resource 조회·수정·삭제 → 404, 0건 변경) (TEST-SEC-025)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23040301/에 저장한다.
의존 : [TASK-23040201, TASK-23010301]

### Meal Record 저장 - IA (mobile)
이름 : TASK-23040302
상태 : TODO
목표 : 
    - Domain 기능 23-04 Meal Record 저장 (일반·Direct Entry)(UC-MEAL-001)의 IA(mobile)를 구현한다 : IA-MEAL-102, 104 (docs/features/ia/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. API Client·DTO 변환·오류 코드 Mapping 테스트(Fake HTTP)를 작성하고 mobile `ia` Tag 테스트가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23040302/에 저장한다.
의존 : [TASK-23040202, TASK-23010302]

## 23-04 기록저장 FD

### Meal Record 저장 - FD (backend)
이름 : TASK-23040401
상태 : TODO
목표 : 
    - Domain 기능 23-04 Meal Record 저장 (일반·Direct Entry)(UC-MEAL-001)의 FD(backend)를 구현한다 : FD-MEAL-001 (docs/features/fd/backend.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-APP-016
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-APP-016 : Integration (같은 요청 재전송 → 1건·1회 차감) (TEST-SEC-054)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23040401/에 저장한다.
의존 : [TASK-23040301, TASK-23010401]

### Meal Record 저장 - FD (mobile)
이름 : TASK-23040402
상태 : TODO
목표 : 
    - Domain 기능 23-04 Meal Record 저장 (일반·Direct Entry)(UC-MEAL-001)의 FD(mobile)를 구현한다 : FD-MEAL-104 (docs/features/fd/mobile.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Widget 테스트와 `integration_test`(`device` Suite) 시나리오를 작성하고 mobile `fd` Tag 테스트가 통과한다. iOS 실행 확인은 사용자 Mac(WA-65, PLT-03)에서 하므로 이 TASK는 Android Emulator·Widget 테스트로 완료한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23040402/에 저장한다.
의존 : [TASK-23040302, TASK-23040401, TASK-23010402]

## 23-05 기록취소 EBR

### 식사 기록 취소 - EBR (backend)
이름 : TASK-23050101
상태 : TODO
목표 : 
    - Domain 기능 23-05 식사 기록 취소(UC-MEAL-001)의 EBR(backend)를 구현한다 : EBR-MEAL-001, 006 (docs/features/ebr/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23050101/에 저장한다.
의존 : [TASK-20010101, TASK-23010401, TASK-23010101]

## 23-05 기록취소 ABR

### 식사 기록 취소 - ABR (backend)
이름 : TASK-23050201
상태 : TODO
목표 : 
    - Domain 기능 23-05 식사 기록 취소(UC-MEAL-001)의 ABR(backend)를 구현한다 : ABR-MEAL-010 (docs/features/abr/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-APP-015, CTRL-AUTHZ-003
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-APP-015 : Integration (FixedClock : 24시간 내 정리) (TEST-SEC-052)
    4. 보안 통제 검증 CTRL-AUTHZ-003 : Integration (응답 동일 + Audit 생성) (TEST-SEC-025, 066)
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23050201/에 저장한다.
의존 : [TASK-23050101, TASK-23010201]

### 식사 기록 취소 - ABR (mobile)
이름 : TASK-23050202
상태 : TODO
목표 : 
    - Domain 기능 23-05 식사 기록 취소(UC-MEAL-001)의 ABR(mobile)를 구현한다 : ABR-MEAL-102 (docs/features/abr/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23050202/에 저장한다.
의존 : [TASK-20010102, TASK-23050301, TASK-23010202, TASK-23010102]

## 23-05 기록취소 IA

### 식사 기록 취소 - IA (backend)
이름 : TASK-23050301
상태 : TODO
목표 : 
    - Domain 기능 23-05 식사 기록 취소(UC-MEAL-001)의 IA(backend)를 구현한다 : IA-MEAL-001, 005, 007 (docs/features/ia/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTHZ-002
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTHZ-002 : Integration (User A로 User B Resource 조회·수정·삭제 → 404, 0건 변경) (TEST-SEC-025)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23050301/에 저장한다.
의존 : [TASK-23050201, TASK-23010301]

### 식사 기록 취소 - IA (mobile)
이름 : TASK-23050302
상태 : TODO
목표 : 
    - Domain 기능 23-05 식사 기록 취소(UC-MEAL-001)의 IA(mobile)를 구현한다 : IA-MEAL-102, 104 (docs/features/ia/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. API Client·DTO 변환·오류 코드 Mapping 테스트(Fake HTTP)를 작성하고 mobile `ia` Tag 테스트가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23050302/에 저장한다.
의존 : [TASK-23050202, TASK-23010302]

## 23-05 기록취소 FD

### 식사 기록 취소 - FD (backend)
이름 : TASK-23050401
상태 : TODO
목표 : 
    - Domain 기능 23-05 식사 기록 취소(UC-MEAL-001)의 FD(backend)를 구현한다 : FD-MEAL-001 (docs/features/fd/backend.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23050401/에 저장한다.
의존 : [TASK-23050301, TASK-23010401]

### 식사 기록 취소 - FD (mobile)
이름 : TASK-23050402
상태 : TODO
목표 : 
    - Domain 기능 23-05 식사 기록 취소(UC-MEAL-001)의 FD(mobile)를 구현한다 : FD-MEAL-104 (docs/features/fd/mobile.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Widget 테스트와 `integration_test`(`device` Suite) 시나리오를 작성하고 mobile `fd` Tag 테스트가 통과한다. iOS 실행 확인은 사용자 Mac(WA-65, PLT-03)에서 하므로 이 TASK는 Android Emulator·Widget 테스트로 완료한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23050402/에 저장한다.
의존 : [TASK-23050302, TASK-23050401, TASK-23010402]

## 23-06 기록상세 EBR

### Meal Record 상세 조회·Meal Photo 제공 - EBR (backend)
이름 : TASK-23060101
상태 : TODO
목표 : 
    - Domain 기능 23-06 Meal Record 상세 조회·Meal Photo 제공(UC-MEAL-002)의 EBR(backend)를 구현한다 : EBR-MEAL-007 (docs/features/ebr/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23060101/에 저장한다.
의존 : [TASK-20010101, TASK-23040401, TASK-23010101]

## 23-06 기록상세 ABR

### Meal Record 상세 조회·Meal Photo 제공 - ABR (backend)
이름 : TASK-23060201
상태 : TODO
목표 : 
    - Domain 기능 23-06 Meal Record 상세 조회·Meal Photo 제공(UC-MEAL-002)의 ABR(backend)를 구현한다 : ABR-MEAL-012, 013 (docs/features/abr/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTHZ-003, CTRL-AUTHZ-005
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTHZ-003 : Integration (응답 동일 + Audit 생성) (TEST-SEC-025, 066)
    4. 보안 통제 검증 CTRL-AUTHZ-005 : Integration (다른 Account·삭제 사진 404, 응답 Header) (TEST-SEC-026)
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23060201/에 저장한다.
의존 : [TASK-23060101, TASK-23010201]

### Meal Record 상세 조회·Meal Photo 제공 - ABR (mobile)
이름 : TASK-23060202
상태 : TODO
목표 : 
    - Domain 기능 23-06 Meal Record 상세 조회·Meal Photo 제공(UC-MEAL-002)의 ABR(mobile)를 구현한다 : ABR-MEAL-104 (docs/features/abr/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23060202/에 저장한다.
의존 : [TASK-20010102, TASK-23060301, TASK-23010202, TASK-23010102]

## 23-06 기록상세 IA

### Meal Record 상세 조회·Meal Photo 제공 - IA (backend)
이름 : TASK-23060301
상태 : TODO
목표 : 
    - Domain 기능 23-06 Meal Record 상세 조회·Meal Photo 제공(UC-MEAL-002)의 IA(backend)를 구현한다 : IA-MEAL-002, 003, 006, 007, 008 (docs/features/ia/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTHZ-005, CTRL-APP-011, CTRL-APP-019
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTHZ-005 : Integration (다른 Account·삭제 사진 404, 응답 Header) (TEST-SEC-026)
    4. 보안 통제 검증 CTRL-APP-011 : Contract (경로 문자 포함 식별자 → 422/404) + Unit (경로 생성) (TEST-SEC-049)
    5. 보안 통제 검증 CTRL-APP-019 : Contract (Route 종류별 Header 확인) (TEST-SEC-037)
    6. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    7. 이 TASK에서 생성한 Test를 모두 통과한다.
    8. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23060301/에 저장한다.
의존 : [TASK-23060201, TASK-23010301]

### Meal Record 상세 조회·Meal Photo 제공 - IA (mobile)
이름 : TASK-23060302
상태 : TODO
목표 : 
    - Domain 기능 23-06 Meal Record 상세 조회·Meal Photo 제공(UC-MEAL-002)의 IA(mobile)를 구현한다 : IA-MEAL-103, 104 (docs/features/ia/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. API Client·DTO 변환·오류 코드 Mapping 테스트(Fake HTTP)를 작성하고 mobile `ia` Tag 테스트가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23060302/에 저장한다.
의존 : [TASK-23060202, TASK-23010302]

## 23-06 기록상세 FD

### Meal Record 상세 조회·Meal Photo 제공 - FD (backend)
이름 : TASK-23060401
상태 : TODO
목표 : 
    - Domain 기능 23-06 Meal Record 상세 조회·Meal Photo 제공(UC-MEAL-002)의 FD(backend)를 구현한다 : FD-MEAL-001, 002 (docs/features/fd/backend.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTHZ-005, CTRL-APP-005
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTHZ-005 : Integration (다른 Account·삭제 사진 404, 응답 Header) (TEST-SEC-026)
    4. 보안 통제 검증 CTRL-APP-005 : Integration (XSS Payload가 Escape되어 출력) + 수동 (App 화면) (TEST-SEC-044)
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23060401/에 저장한다.
의존 : [TASK-23060301, TASK-23010401]

### Meal Record 상세 조회·Meal Photo 제공 - FD (mobile)
이름 : TASK-23060402
상태 : TODO
목표 : 
    - Domain 기능 23-06 Meal Record 상세 조회·Meal Photo 제공(UC-MEAL-002)의 FD(mobile)를 구현한다 : FD-MEAL-104 (docs/features/fd/mobile.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-CLIENT-002
    - OQ-OPS-007·OQ-DB-010 : 사진 파일이 없는 기록은 "사진 없음"으로 표시한다 (AP-MEAL-015).
완료 조건 :
    1. Widget 테스트와 `integration_test`(`device` Suite) 시나리오를 작성하고 mobile `fd` Tag 테스트가 통과한다. iOS 실행 확인은 사용자 Mac(WA-65, PLT-03)에서 하므로 이 TASK는 Android Emulator·Widget 테스트로 완료한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-CLIENT-002 : Unit (mobile ABR : 정리 Port 호출) + 수동 기기 (TEST-SEC-064)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23060402/에 저장한다.
의존 : [TASK-23060302, TASK-23060401, TASK-23010402]

## 23-07 기록수정 EBR

### Meal Record 수정 - EBR (backend)
이름 : TASK-23070101
상태 : TODO
목표 : 
    - Domain 기능 23-07 Meal Record 수정 (양 비례 계산 WA-61, 저장 시 AI 재추정 1회 + 확인 화면 WA-63)(UC-MEAL-003)의 EBR(backend)를 구현한다 : EBR-MEAL-002, 003, 005, 007, 009 (docs/features/ebr/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-APP-002, CTRL-APP-003
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-APP-002 : Unit (EBR 경계값)
    4. 보안 통제 검증 CTRL-APP-003 : Contract (해당 Field 포함 요청 → 422, 저장 값 불변) (TEST-SEC-027)
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23070101/에 저장한다.
의존 : [TASK-20010101, TASK-23040401, TASK-23010101]

## 23-07 기록수정 ABR

### Meal Record 수정 - ABR (backend)
이름 : TASK-23070201
상태 : TODO
목표 : 
    - Domain 기능 23-07 Meal Record 수정 (양 비례 계산 WA-61, 저장 시 AI 재추정 1회 + 확인 화면 WA-63)(UC-MEAL-003)의 ABR(backend)를 구현한다 : ABR-MEAL-014, 019 (docs/features/abr/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTHZ-003, CTRL-AUTHZ-006, CTRL-APP-016
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTHZ-003 : Integration (응답 동일 + Audit 생성) (TEST-SEC-025, 066)
    4. 보안 통제 검증 CTRL-AUTHZ-006 : Unit (EBR) + Integration (동시 31요청 → 30건 예약, 재전송 이중 차감 없음) (TEST-SEC-028)
    5. 보안 통제 검증 CTRL-APP-016 : Integration (같은 요청 재전송 → 1건·1회 차감) (TEST-SEC-054)
    6. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    7. 이 TASK에서 생성한 Test를 모두 통과한다.
    8. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23070201/에 저장한다.
의존 : [TASK-23070101, TASK-23010201]

### Meal Record 수정 - ABR (mobile)
이름 : TASK-23070202
상태 : TODO
목표 : 
    - Domain 기능 23-07 Meal Record 수정 (양 비례 계산 WA-61, 저장 시 AI 재추정 1회 + 확인 화면 WA-63)(UC-MEAL-003)의 ABR(mobile)를 구현한다 : ABR-MEAL-105 (docs/features/abr/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23070202/에 저장한다.
의존 : [TASK-20010102, TASK-23070301, TASK-23010202, TASK-23010102]

## 23-07 기록수정 IA

### Meal Record 수정 - IA (backend)
이름 : TASK-23070301
상태 : TODO
목표 : 
    - Domain 기능 23-07 Meal Record 수정 (양 비례 계산 WA-61, 저장 시 AI 재추정 1회 + 확인 화면 WA-63)(UC-MEAL-003)의 IA(backend)를 구현한다 : IA-MEAL-002, 006, 010, 012, 013 (docs/features/ia/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-APP-003, CTRL-APP-010, CTRL-AUTHZ-002
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-APP-003 : Contract (해당 Field 포함 요청 → 422, 저장 값 불변) (TEST-SEC-027)
    4. 보안 통제 검증 CTRL-APP-010 : Unit (EBR 범위 판정) + Contract (Fake AI : 지시문 사진·텍스트, Schema 밖·범위 밖 응답 → 저장 0건) (TEST-SEC-048)
    5. 보안 통제 검증 CTRL-AUTHZ-002 : Integration (User A로 User B Resource 조회·수정·삭제 → 404, 0건 변경) (TEST-SEC-025)
    6. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    7. 이 TASK에서 생성한 Test를 모두 통과한다.
    8. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23070301/에 저장한다.
의존 : [TASK-23070201, TASK-23010301]

### Meal Record 수정 - IA (mobile)
이름 : TASK-23070302
상태 : TODO
목표 : 
    - Domain 기능 23-07 Meal Record 수정 (양 비례 계산 WA-61, 저장 시 AI 재추정 1회 + 확인 화면 WA-63)(UC-MEAL-003)의 IA(mobile)를 구현한다 : IA-MEAL-103, 104 (docs/features/ia/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. API Client·DTO 변환·오류 코드 Mapping 테스트(Fake HTTP)를 작성하고 mobile `ia` Tag 테스트가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23070302/에 저장한다.
의존 : [TASK-23070202, TASK-23010302]

## 23-07 기록수정 FD

### Meal Record 수정 - FD (backend)
이름 : TASK-23070401
상태 : TODO
목표 : 
    - Domain 기능 23-07 Meal Record 수정 (양 비례 계산 WA-61, 저장 시 AI 재추정 1회 + 확인 화면 WA-63)(UC-MEAL-003)의 FD(backend)를 구현한다 : FD-MEAL-001, 004 (docs/features/fd/backend.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23070401/에 저장한다.
의존 : [TASK-23070301, TASK-23010401]

### Meal Record 수정 - FD (mobile)
이름 : TASK-23070402
상태 : TODO
목표 : 
    - Domain 기능 23-07 Meal Record 수정 (양 비례 계산 WA-61, 저장 시 AI 재추정 1회 + 확인 화면 WA-63)(UC-MEAL-003)의 FD(mobile)를 구현한다 : FD-MEAL-104 (docs/features/fd/mobile.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Widget 테스트와 `integration_test`(`device` Suite) 시나리오를 작성하고 mobile `fd` Tag 테스트가 통과한다. iOS 실행 확인은 사용자 Mac(WA-65, PLT-03)에서 하므로 이 TASK는 Android Emulator·Widget 테스트로 완료한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23070402/에 저장한다.
의존 : [TASK-23070302, TASK-23070401, TASK-23010402]

## 23-08 기록삭제 EBR

### Meal Record 삭제 - EBR (backend)
이름 : TASK-23080101
상태 : TODO
목표 : 
    - Domain 기능 23-08 Meal Record 삭제(UC-MEAL-004)의 EBR(backend)를 구현한다 : EBR-MEAL-007, 008 (docs/features/ebr/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23080101/에 저장한다.
의존 : [TASK-20010101, TASK-23040401, TASK-23010101]

## 23-08 기록삭제 ABR

### Meal Record 삭제 - ABR (backend)
이름 : TASK-23080201
상태 : TODO
목표 : 
    - Domain 기능 23-08 Meal Record 삭제(UC-MEAL-004)의 ABR(backend)를 구현한다 : ABR-MEAL-015 (docs/features/abr/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTHZ-003, CTRL-APP-016
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTHZ-003 : Integration (응답 동일 + Audit 생성) (TEST-SEC-025, 066)
    4. 보안 통제 검증 CTRL-APP-016 : Integration (같은 요청 재전송 → 1건·1회 차감) (TEST-SEC-054)
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23080201/에 저장한다.
의존 : [TASK-23080101, TASK-23010201]

### Meal Record 삭제 - ABR (mobile)
이름 : TASK-23080202
상태 : TODO
목표 : 
    - Domain 기능 23-08 Meal Record 삭제(UC-MEAL-004)의 ABR(mobile)를 구현한다 : ABR-MEAL-106 (docs/features/abr/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23080202/에 저장한다.
의존 : [TASK-20010102, TASK-23080301, TASK-23010202, TASK-23010102]

## 23-08 기록삭제 IA

### Meal Record 삭제 - IA (backend)
이름 : TASK-23080301
상태 : TODO
목표 : 
    - Domain 기능 23-08 Meal Record 삭제(UC-MEAL-004)의 IA(backend)를 구현한다 : IA-MEAL-002, 006, 011 (docs/features/ia/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTHZ-002
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTHZ-002 : Integration (User A로 User B Resource 조회·수정·삭제 → 404, 0건 변경) (TEST-SEC-025)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23080301/에 저장한다.
의존 : [TASK-23080201, TASK-23010301]

### Meal Record 삭제 - IA (mobile)
이름 : TASK-23080302
상태 : TODO
목표 : 
    - Domain 기능 23-08 Meal Record 삭제(UC-MEAL-004)의 IA(mobile)를 구현한다 : IA-MEAL-103, 104 (docs/features/ia/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. API Client·DTO 변환·오류 코드 Mapping 테스트(Fake HTTP)를 작성하고 mobile `ia` Tag 테스트가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23080302/에 저장한다.
의존 : [TASK-23080202, TASK-23010302]

## 23-08 기록삭제 FD

### Meal Record 삭제 - FD (backend)
이름 : TASK-23080401
상태 : TODO
목표 : 
    - Domain 기능 23-08 Meal Record 삭제(UC-MEAL-004)의 FD(backend)를 구현한다 : FD-MEAL-001 (docs/features/fd/backend.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23080401/에 저장한다.
의존 : [TASK-23080301, TASK-23010401]

### Meal Record 삭제 - FD (mobile)
이름 : TASK-23080402
상태 : TODO
목표 : 
    - Domain 기능 23-08 Meal Record 삭제(UC-MEAL-004)의 FD(mobile)를 구현한다 : FD-MEAL-104 (docs/features/fd/mobile.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Widget 테스트와 `integration_test`(`device` Suite) 시나리오를 작성하고 mobile `fd` Tag 테스트가 통과한다. iOS 실행 확인은 사용자 Mac(WA-65, PLT-03)에서 하므로 이 TASK는 Android Emulator·Widget 테스트로 완료한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23080402/에 저장한다.
의존 : [TASK-23080302, TASK-23080401, TASK-23010402]

## 23-09 Meal정리 EBR

### Meal 배경 정리 - EBR (backend)
이름 : TASK-23090101
상태 : TODO
목표 : 
    - Domain 기능 23-09 Meal 배경 정리 (임시 사진·만료 Draft·사진 삭제 재시도·고아 파일·Account 데이터 삭제)(UC-MEAL-001, 004, UC-USER-002)의 EBR(backend)를 구현한다 : EBR-MEAL-001, 006, 008 (docs/features/ebr/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23090101/에 저장한다.
의존 : [TASK-20010101, TASK-23050401, TASK-23060401, TASK-23070401, TASK-23080401, TASK-23010101]

## 23-09 Meal정리 ABR

### Meal 배경 정리 - ABR (backend)
이름 : TASK-23090201
상태 : TODO
목표 : 
    - Domain 기능 23-09 Meal 배경 정리 (임시 사진·만료 Draft·사진 삭제 재시도·고아 파일·Account 데이터 삭제)(UC-MEAL-001, 004, UC-USER-002)의 ABR(backend)를 구현한다 : ABR-MEAL-016, 017, 018 (docs/features/abr/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-APP-015, CTRL-DATA-004, CTRL-DATA-005
    - OQ-DB-003 : 보존 정리 Port Method(`MealRecordingDraftRepository.delete_ended_before`, `MealCleanupTaskRepository.delete_completed_before`)를 기능 설계에 추가하고 구현한다.
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-APP-015 : Integration (FixedClock : 24시간 내 정리) (TEST-SEC-052)
    4. 보안 통제 검증 CTRL-DATA-004 : Integration (FixedClock : 기간 경과 행·파일 삭제) (TEST-SEC-060)
    5. 보안 통제 검증 CTRL-DATA-005 : E2E (삭제 후 Account ID로 Database·저장소 검색 0건, Deletion Record·Audit 제외) (TEST-SEC-061, 070)
    6. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    7. 이 TASK에서 생성한 Test를 모두 통과한다.
    8. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23090201/에 저장한다.
의존 : [TASK-23090101, TASK-23010201]

## 23-09 Meal정리 IA

### Meal 배경 정리 - IA (backend)
이름 : TASK-23090301
상태 : TODO
목표 : 
    - Domain 기능 23-09 Meal 배경 정리 (임시 사진·만료 Draft·사진 삭제 재시도·고아 파일·Account 데이터 삭제)(UC-MEAL-001, 004, UC-USER-002)의 IA(backend)를 구현한다 : IA-MEAL-004, 005, 006, 007, 008, 011 (docs/features/ia/meal.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-APP-011
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-APP-011 : Contract (경로 문자 포함 식별자 → 422/404) + Unit (경로 생성) (TEST-SEC-049)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23090301/에 저장한다.
의존 : [TASK-23090201, TASK-23010301]

## 23-09 Meal정리 FD

### Meal 배경 정리 - FD (backend)
이름 : TASK-23090401
상태 : TODO
목표 : 
    - Domain 기능 23-09 Meal 배경 정리 (임시 사진·만료 Draft·사진 삭제 재시도·고아 파일·Account 데이터 삭제)(UC-MEAL-001, 004, UC-USER-002)의 FD(backend)를 구현한다 : FD-MEAL-001, 002 (docs/features/fd/backend.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 관리 명령 `close-cleanup-task --kind meal`, `photo-reconcile [--delete-orphan-files]`, `orphan-check`를 추가한다 (OQ-OPS-005, OQ-OPS-007, OQ-OPS-008, OQ-DB-006, OQ-DB-010).
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-23090401/에 저장한다.
의존 : [TASK-23090301, TASK-23010401]

## 24-01 인식한도 EBR

### Recognition Limit 예약·확정·반환 - EBR (backend)
이름 : TASK-24010101
상태 : TODO
목표 : 
    - Domain 기능 24-01 Recognition Limit 예약·확정·반환 (QuotaPort)(UC-MEAL-001, 003)의 EBR(backend)를 구현한다 : EBR-QUOTA-001 (docs/features/ebr/quota.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTHZ-006
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTHZ-006 : Unit (EBR) + Integration (동시 31요청 → 30건 예약, 재전송 이중 차감 없음) (TEST-SEC-028)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-24010101/에 저장한다.
의존 : [TASK-20010101, TASK-21060401]

## 24-01 인식한도 ABR

### Recognition Limit 예약·확정·반환 - ABR (backend)
이름 : TASK-24010201
상태 : TODO
목표 : 
    - Domain 기능 24-01 Recognition Limit 예약·확정·반환 (QuotaPort)(UC-MEAL-001, 003)의 ABR(backend)를 구현한다 : ABR-QUOTA-001, 002 (docs/features/abr/quota.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTHZ-006, CTRL-LOG-001
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTHZ-006 : Unit (EBR) + Integration (동시 31요청 → 30건 예약, 재전송 이중 차감 없음) (TEST-SEC-028)
    4. 보안 통제 검증 CTRL-LOG-001 : Integration (이벤트별 필수 Field 있는 기록 생성) (TEST-SEC-066)
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-24010201/에 저장한다.
의존 : [TASK-24010101]

## 24-01 인식한도 IA

### Recognition Limit 예약·확정·반환 - IA (backend)
이름 : TASK-24010301
상태 : TODO
목표 : 
    - Domain 기능 24-01 Recognition Limit 예약·확정·반환 (QuotaPort)(UC-MEAL-001, 003)의 IA(backend)를 구현한다 : IA-QUOTA-001, 004 (docs/features/ia/quota.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTHZ-006
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTHZ-006 : Unit (EBR) + Integration (동시 31요청 → 30건 예약, 재전송 이중 차감 없음) (TEST-SEC-028)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-24010301/에 저장한다.
의존 : [TASK-24010201]

## 24-01 인식한도 FD

### Recognition Limit 예약·확정·반환 - FD (backend)
이름 : TASK-24010401
상태 : TODO
목표 : 
    - Domain 기능 24-01 Recognition Limit 예약·확정·반환 (QuotaPort)(UC-MEAL-001, 003)의 FD(backend)를 구현한다 : FD-QUOTA-001 (docs/features/fd/backend.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTHZ-006, CTRL-APP-016
    - quota Schema Revision을 작성한다. 기능 선후(24 → 23)상 meal보다 먼저 작성되므로 Revision 순서를 실제 작성 순서(0004 profile → 0005 quota → 0006 meal)로 하고 docs/database/migration-plan.md 2절 번호를 갱신한다 (TASK-00000015 가정 AS-15-01).
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTHZ-006 : Unit (EBR) + Integration (동시 31요청 → 30건 예약, 재전송 이중 차감 없음) (TEST-SEC-028)
    4. 보안 통제 검증 CTRL-APP-016 : Integration (같은 요청 재전송 → 1건·1회 차감) (TEST-SEC-054)
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-24010401/에 저장한다.
의존 : [TASK-24010301]

## 24-02 AI호출상한 EBR

### 전체 하루 AI 호출 상한 - EBR (backend)
이름 : TASK-24020101
상태 : TODO
목표 : 
    - Domain 기능 24-02 전체 하루 AI 호출 상한(UC-MEAL-001)의 EBR(backend)를 구현한다 : EBR-QUOTA-002 (docs/features/ebr/quota.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTHZ-006
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTHZ-006 : Unit (EBR) + Integration (동시 31요청 → 30건 예약, 재전송 이중 차감 없음) (TEST-SEC-028)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-24020101/에 저장한다.
의존 : [TASK-20010101, TASK-24010401, TASK-24010101]

## 24-02 AI호출상한 ABR

### 전체 하루 AI 호출 상한 - ABR (backend)
이름 : TASK-24020201
상태 : TODO
목표 : 
    - Domain 기능 24-02 전체 하루 AI 호출 상한(UC-MEAL-001)의 ABR(backend)를 구현한다 : ABR-QUOTA-001, 002 (분기) (docs/features/abr/quota.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTHZ-006
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTHZ-006 : Unit (EBR) + Integration (동시 31요청 → 30건 예약, 재전송 이중 차감 없음) (TEST-SEC-028)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-24020201/에 저장한다.
의존 : [TASK-24020101, TASK-24010201]

## 24-02 AI호출상한 IA

### 전체 하루 AI 호출 상한 - IA (backend)
이름 : TASK-24020301
상태 : TODO
목표 : 
    - Domain 기능 24-02 전체 하루 AI 호출 상한(UC-MEAL-001)의 IA(backend)를 구현한다 : IA-QUOTA-001, 005 (docs/features/ia/quota.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTHZ-006
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTHZ-006 : Unit (EBR) + Integration (동시 31요청 → 30건 예약, 재전송 이중 차감 없음) (TEST-SEC-028)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-24020301/에 저장한다.
의존 : [TASK-24020201, TASK-24010301]

## 24-02 AI호출상한 FD

### 전체 하루 AI 호출 상한 - FD (backend)
이름 : TASK-24020401
상태 : TODO
목표 : 
    - Domain 기능 24-02 전체 하루 AI 호출 상한(UC-MEAL-001)의 FD(backend)를 구현한다 : FD-QUOTA-001 (docs/features/fd/backend.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTHZ-006
    - 관리 명령 `ai-usage`를 추가한다 (OQ-OPS-005 일부).
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTHZ-006 : Unit (EBR) + Integration (동시 31요청 → 30건 예약, 재전송 이중 차감 없음) (TEST-SEC-028)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-24020401/에 저장한다.
의존 : [TASK-24020301, TASK-24010401]

## 24-03 남은횟수 EBR

### 남은 Recognition 횟수 조회 - EBR (backend)
이름 : TASK-24030101
상태 : TODO
목표 : 
    - Domain 기능 24-03 남은 Recognition 횟수 조회(UC-MEAL-001)의 EBR(backend)를 구현한다 : EBR-QUOTA-001 (docs/features/ebr/quota.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-24030101/에 저장한다.
의존 : [TASK-20010101, TASK-24010401, TASK-24010101]

## 24-03 남은횟수 ABR

### 남은 Recognition 횟수 조회 - ABR (backend)
이름 : TASK-24030201
상태 : TODO
목표 : 
    - Domain 기능 24-03 남은 Recognition 횟수 조회(UC-MEAL-001)의 ABR(backend)를 구현한다 : ABR-QUOTA-003 (docs/features/abr/quota.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTHZ-001
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTHZ-001 : Unit (ABR : Context 없으면 호출 불가) + Contract (Body에 accountId → 422) (TEST-SEC-027)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-24030201/에 저장한다.
의존 : [TASK-24030101, TASK-24010201]

## 24-03 남은횟수 IA

### 남은 Recognition 횟수 조회 - IA (backend)
이름 : TASK-24030301
상태 : TODO
목표 : 
    - Domain 기능 24-03 남은 Recognition 횟수 조회(UC-MEAL-001)의 IA(backend)를 구현한다 : IA-QUOTA-002 (docs/features/ia/quota.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTHZ-002
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTHZ-002 : Integration (User A로 User B Resource 조회·수정·삭제 → 404, 0건 변경) (TEST-SEC-025)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-24030301/에 저장한다.
의존 : [TASK-24030201, TASK-24010301]

### 남은 Recognition 횟수 조회 - IA (mobile)
이름 : TASK-24030302
상태 : TODO
목표 : 
    - Domain 기능 24-03 남은 Recognition 횟수 조회(UC-MEAL-001)의 IA(mobile)를 구현한다 : IA-MEAL-104 (남은 횟수 API Client) (docs/features/ia/quota.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. API Client·DTO 변환·오류 코드 Mapping 테스트(Fake HTTP)를 작성하고 mobile `ia` Tag 테스트가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-24030302/에 저장한다.
의존 : [TASK-20010102, TASK-24030301]

## 24-03 남은횟수 FD

### 남은 Recognition 횟수 조회 - FD (backend)
이름 : TASK-24030401
상태 : TODO
목표 : 
    - Domain 기능 24-03 남은 Recognition 횟수 조회(UC-MEAL-001)의 FD(backend)를 구현한다 : FD-QUOTA-001 (docs/features/fd/backend.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-24030401/에 저장한다.
의존 : [TASK-24030301, TASK-24010401]

### 남은 Recognition 횟수 조회 - FD (mobile)
이름 : TASK-24030402
상태 : TODO
목표 : 
    - Domain 기능 24-03 남은 Recognition 횟수 조회(UC-MEAL-001)의 FD(mobile)를 구현한다 : FD-MEAL-104 (남은 횟수·한도 도달 표시) (docs/features/fd/mobile.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Widget 테스트와 `integration_test`(`device` Suite) 시나리오를 작성하고 mobile `fd` Tag 테스트가 통과한다. iOS 실행 확인은 사용자 Mac(WA-65, PLT-03)에서 하므로 이 TASK는 Android Emulator·Widget 테스트로 완료한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-24030402/에 저장한다.
의존 : [TASK-24030302, TASK-24030401]

## 24-04 Quota정리 EBR

### Quota 배경 정리 - EBR (backend)
이름 : TASK-24040101
상태 : TODO
목표 : 
    - Domain 기능 24-04 Quota 배경 정리 (만료 예약 회수, Account 데이터 삭제)(UC-MEAL-001, UC-USER-002)의 EBR(backend)를 구현한다 : EBR-QUOTA-001 (docs/features/ebr/quota.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-24040101/에 저장한다.
의존 : [TASK-20010101, TASK-24010401, TASK-24010101]

## 24-04 Quota정리 ABR

### Quota 배경 정리 - ABR (backend)
이름 : TASK-24040201
상태 : TODO
목표 : 
    - Domain 기능 24-04 Quota 배경 정리 (만료 예약 회수, Account 데이터 삭제)(UC-MEAL-001, UC-USER-002)의 ABR(backend)를 구현한다 : ABR-QUOTA-004, 005 (docs/features/abr/quota.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTHZ-006, CTRL-DATA-005
    - OQ-DB-003 : `RecognitionUsageRepository.delete_usage_before`·예약 정리 Method를 기능 설계에 추가하고 구현한다.
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTHZ-006 : Unit (EBR) + Integration (동시 31요청 → 30건 예약, 재전송 이중 차감 없음) (TEST-SEC-028)
    4. 보안 통제 검증 CTRL-DATA-005 : E2E (삭제 후 Account ID로 Database·저장소 검색 0건, Deletion Record·Audit 제외) (TEST-SEC-061, 070)
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-24040201/에 저장한다.
의존 : [TASK-24040101, TASK-24010201]

## 24-04 Quota정리 IA

### Quota 배경 정리 - IA (backend)
이름 : TASK-24040301
상태 : TODO
목표 : 
    - Domain 기능 24-04 Quota 배경 정리 (만료 예약 회수, Account 데이터 삭제)(UC-MEAL-001, UC-USER-002)의 IA(backend)를 구현한다 : IA-QUOTA-003, 004, 005 (docs/features/ia/quota.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - IA-QUOTA-003 Job Payload 검증(entry-point-controls.md 5절)을 포함한다.
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-24040301/에 저장한다.
의존 : [TASK-24040201, TASK-24010301]

## 24-04 Quota정리 FD

### Quota 배경 정리 - FD (backend)
이름 : TASK-24040401
상태 : TODO
목표 : 
    - Domain 기능 24-04 Quota 배경 정리 (만료 예약 회수, Account 데이터 삭제)(UC-MEAL-001, UC-USER-002)의 FD(backend)를 구현한다 : FD-QUOTA-001 (docs/features/fd/backend.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-24040401/에 저장한다.
의존 : [TASK-24040301, TASK-24010401]

## 25-01 일일섭취 EBR

### Daily Intake 조회 - EBR (backend)
이름 : TASK-25010101
상태 : TODO
목표 : 
    - Domain 기능 25-01 Daily Intake 조회 (홈)(UC-INTAKE-001)의 EBR(backend)를 구현한다 : EBR-INTAKE-001 (docs/features/ebr/intake.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-25010101/에 저장한다.
의존 : [TASK-20010101, TASK-22010401, TASK-23040401]

### Daily Intake 조회 - EBR (mobile)
이름 : TASK-25010102
상태 : TODO
목표 : 
    - Domain 기능 25-01 Daily Intake 조회 (홈)(UC-INTAKE-001)의 EBR(mobile)를 구현한다 : EBR-INTAKE-101 (docs/features/ebr/intake.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-25010102/에 저장한다.
의존 : [TASK-20010102]

## 25-01 일일섭취 ABR

### Daily Intake 조회 - ABR (backend)
이름 : TASK-25010201
상태 : TODO
목표 : 
    - Domain 기능 25-01 Daily Intake 조회 (홈)(UC-INTAKE-001)의 ABR(backend)를 구현한다 : ABR-INTAKE-001 (docs/features/abr/intake.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTHZ-001
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTHZ-001 : Unit (ABR : Context 없으면 호출 불가) + Contract (Body에 accountId → 422) (TEST-SEC-027)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-25010201/에 저장한다.
의존 : [TASK-25010101]

### Daily Intake 조회 - ABR (mobile)
이름 : TASK-25010202
상태 : TODO
목표 : 
    - Domain 기능 25-01 Daily Intake 조회 (홈)(UC-INTAKE-001)의 ABR(mobile)를 구현한다 : ABR-INTAKE-101 (docs/features/abr/intake.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-25010202/에 저장한다.
의존 : [TASK-25010102, TASK-25010301]

## 25-01 일일섭취 IA

### Daily Intake 조회 - IA (backend)
이름 : TASK-25010301
상태 : TODO
목표 : 
    - Domain 기능 25-01 Daily Intake 조회 (홈)(UC-INTAKE-001)의 IA(backend)를 구현한다 : IA-INTAKE-001, 003, 004 (docs/features/ia/intake.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTHZ-002, CTRL-APP-001
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTHZ-002 : Integration (User A로 User B Resource 조회·수정·삭제 → 404, 0건 변경) (TEST-SEC-025)
    4. 보안 통제 검증 CTRL-APP-001 : Contract (경계값·위반 값·알 수 없는 Field·허용 외 Content-Type → 400/422, 저장 0건) (TEST-SEC-042, 053)
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-25010301/에 저장한다.
의존 : [TASK-25010201]

### Daily Intake 조회 - IA (mobile)
이름 : TASK-25010302
상태 : TODO
목표 : 
    - Domain 기능 25-01 Daily Intake 조회 (홈)(UC-INTAKE-001)의 IA(mobile)를 구현한다 : IA-INTAKE-101, 103, 104 (docs/features/ia/intake.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. API Client·DTO 변환·오류 코드 Mapping 테스트(Fake HTTP)를 작성하고 mobile `ia` Tag 테스트가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-25010302/에 저장한다.
의존 : [TASK-25010202]

## 25-01 일일섭취 FD

### Daily Intake 조회 - FD (backend)
이름 : TASK-25010401
상태 : TODO
목표 : 
    - Domain 기능 25-01 Daily Intake 조회 (홈)(UC-INTAKE-001)의 FD(backend)를 구현한다 : FD-INTAKE-001 (docs/features/fd/backend.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-25010401/에 저장한다.
의존 : [TASK-25010301]

### Daily Intake 조회 - FD (mobile)
이름 : TASK-25010402
상태 : TODO
목표 : 
    - Domain 기능 25-01 Daily Intake 조회 (홈)(UC-INTAKE-001)의 FD(mobile)를 구현한다 : FD-INTAKE-101, 103 (docs/features/fd/mobile.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-CLIENT-002
완료 조건 :
    1. Widget 테스트와 `integration_test`(`device` Suite) 시나리오를 작성하고 mobile `fd` Tag 테스트가 통과한다. iOS 실행 확인은 사용자 Mac(WA-65, PLT-03)에서 하므로 이 TASK는 Android Emulator·Widget 테스트로 완료한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-CLIENT-002 : Unit (mobile ABR : 정리 Port 호출) + 수동 기기 (TEST-SEC-064)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-25010402/에 저장한다.
의존 : [TASK-25010302, TASK-25010401]

## 25-02 월간습관 EBR

### Monthly Eating Habit 조회 - EBR (backend)
이름 : TASK-25020101
상태 : TODO
목표 : 
    - Domain 기능 25-02 Monthly Eating Habit 조회(UC-INTAKE-002)의 EBR(backend)를 구현한다 : EBR-INTAKE-002 (docs/features/ebr/intake.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ebr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Rule·Acceptance Criteria마다 테스트, 경계값, 허용되지 않은 상태 전이 실패 테스트를 작성하고 `ebr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-25020101/에 저장한다.
의존 : [TASK-20010101, TASK-25010401, TASK-25010101]

## 25-02 월간습관 ABR

### Monthly Eating Habit 조회 - ABR (backend)
이름 : TASK-25020201
상태 : TODO
목표 : 
    - Domain 기능 25-02 Monthly Eating Habit 조회(UC-INTAKE-002)의 ABR(backend)를 구현한다 : ABR-INTAKE-002 (docs/features/abr/intake.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTHZ-001
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTHZ-001 : Unit (ABR : Context 없으면 호출 불가) + Contract (Body에 accountId → 422) (TEST-SEC-027)
    4. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    5. 이 TASK에서 생성한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-25020201/에 저장한다.
의존 : [TASK-25020101, TASK-25010201]

### Monthly Eating Habit 조회 - ABR (mobile)
이름 : TASK-25020202
상태 : TODO
목표 : 
    - Domain 기능 25-02 Monthly Eating Habit 조회(UC-INTAKE-002)의 ABR(mobile)를 구현한다 : ABR-INTAKE-102 (docs/features/abr/intake.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-abr.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Main·Alternative·Exception Flow 테스트, 새 Port의 Fake(`src/tests/fakes/`), Transaction 경계 테스트를 작성하고 `abr` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-25020202/에 저장한다.
의존 : [TASK-20010102, TASK-25020301, TASK-25010202, TASK-25010102]

## 25-02 월간습관 IA

### Monthly Eating Habit 조회 - IA (backend)
이름 : TASK-25020301
상태 : TODO
목표 : 
    - Domain 기능 25-02 Monthly Eating Habit 조회(UC-INTAKE-002)의 IA(backend)를 구현한다 : IA-INTAKE-002, 003, 004 (docs/features/ia/intake.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
    - 보안 통제 (docs/architecture/security/security-controls.md 2절) : CTRL-AUTHZ-002, CTRL-APP-001
완료 조건 :
    1. Controller 변환·오류 Mapping 테스트, Gateway 계약 테스트(Fake·실제 공통)를 작성하고 API 계약(`openapi.json`)을 갱신하며 `ia` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. 보안 통제 검증 CTRL-AUTHZ-002 : Integration (User A로 User B Resource 조회·수정·삭제 → 404, 0건 변경) (TEST-SEC-025)
    4. 보안 통제 검증 CTRL-APP-001 : Contract (경계값·위반 값·알 수 없는 Field·허용 외 Content-Type → 400/422, 저장 0건) (TEST-SEC-042, 053)
    5. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    6. 이 TASK에서 생성한 Test를 모두 통과한다.
    7. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-25020301/에 저장한다.
의존 : [TASK-25020201, TASK-25010301]

### Monthly Eating Habit 조회 - IA (mobile)
이름 : TASK-25020302
상태 : TODO
목표 : 
    - Domain 기능 25-02 Monthly Eating Habit 조회(UC-INTAKE-002)의 IA(mobile)를 구현한다 : IA-INTAKE-102, 103 (docs/features/ia/intake.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-ia.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. API Client·DTO 변환·오류 코드 Mapping 테스트(Fake HTTP)를 작성하고 mobile `ia` Tag 테스트가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절).
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-25020302/에 저장한다.
의존 : [TASK-25020202, TASK-25010302]

## 25-02 월간습관 FD

### Monthly Eating Habit 조회 - FD (backend)
이름 : TASK-25020401
상태 : TODO
목표 : 
    - Domain 기능 25-02 Monthly Eating Habit 조회(UC-INTAKE-002)의 FD(backend)를 구현한다 : FD-INTAKE-001 (docs/features/fd/backend.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/backend/bapsimlog/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/backend/tests/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. `fd` Integration 테스트(Persistence·Migration·Storage·External·Web, testcontainers)를 작성하고 `integration` Suite가 통과한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-25020401/에 저장한다.
의존 : [TASK-25020301, TASK-25010401]

### Monthly Eating Habit 조회 - FD (mobile)
이름 : TASK-25020402
상태 : TODO
목표 : 
    - Domain 기능 25-02 Monthly Eating Habit 조회(UC-INTAKE-002)의 FD(mobile)를 구현한다 : FD-INTAKE-102 (docs/features/fd/mobile.md). 다른 기능에서 이미 구현된 Feature ID는 이 기능에 필요한 부분만 보완한다.
    - .ai/templates/templates/app/docs/dev.md와 .ai/templates/templates/app/docs/dev-fd.md를 참조한다.
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 코드는 `src/mobile/lib/` 아래 repository-architecture.md 구조에, 테스트는 `src/tests/`·`src/mobile/test/` 규칙(docs/test/tooling.md)에 작성한다.
완료 조건 :
    1. Widget 테스트와 `integration_test`(`device` Suite) 시나리오를 작성하고 mobile `fd` Tag 테스트가 통과한다. iOS 실행 확인은 사용자 Mac(WA-65, PLT-03)에서 하므로 이 TASK는 Android Emulator·Widget 테스트로 완료한다 (test-strategy.md 4절).
    2. 각 Feature ID의 Acceptance Criteria가 테스트 이름·AC 연결로 추적된다 (dev.md 8절, Reporter AC 연결률).
    3. Baseline `regression` → 변경 → `regression` 전체 통과, Report 경로를 report.md에 기록한다 (TEST.md 10절). Schema·외부 연동·설정 변경이 있으면 `integration` Suite도 통과한다.
    4. 이 TASK에서 생성한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-25020402/에 저장한다.
의존 : [TASK-25020302, TASK-25020401, TASK-25010402]

## 배포 패키지 (80-01)

### 첫 Release Package Build
이름 : TASK-80010101
상태 : TODO
목표 : 
    - 외부 Image Digest·`src/backend/Dockerfile` 확인 후 `src/deploy/build-package.ps1`로 첫 Release Package(tar.gz·sha256sums, Release Gate `full` 통과)를 만든다. Agent는 env.pub를 사용하지 않으므로(AGENTS.md) `-Env env.test`로 Build해 Test Host 검증에 쓰고, 릴리즈용 `-Env env.test,env.pub` 패키지는 사용자가 TASK-80020301에서 만든다 (Q-110, WA-82).
    - 기준 문서 : docs/deploy/artifacts.md, docs/deploy/scripts.md, docs/deploy/checklist.md
    - Agent는 env.test(env.test.local 포함)의 Test Host에서만 실제로 수행하고 env.stage·env.pub는 사용하지 않는다.
    - 보안 통제 (security-controls.md 2.3절) : CTRL-SUPPLY-001, 002, 003, 007, 009, CTRL-SECRET-003, CTRL-NET-011
    - OQ-DEPLOY-004(Digest 기록 확인), OQ-DEPLOY-014(Dockerfile 규약 확인), OQ-DEPLOY-006·WA-71(`LICENSE`·`NOTICE` — 비공개 License, Open Source 고지 NOTICE 생성), OQ-TEST-001(Release Gate `full`)을 처리한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. Release Package·sha256sums·Verification 대상 Image가 생성되고 Trivy 보고·Secret 검사 0건이 기록된다.
    2. docs/deploy/checklist.md Build 항목을 확인한다.
    3. 실행한 Runbook 단계별 결과(명령·종료 코드·판정)를 TASKS/TASK-80010101/에 기록한다.
    4. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    5. 이 TASK에서 생성·수정한 Test·Script 검사를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-80010101/에 저장한다.
의존 : [TASK-10010401, TASK-10020201, TASK-10020401, TASK-10030101, TASK-10030201, TASK-10030301, TASK-10030401, TASK-10040201, TASK-10040301, TASK-10040401, TASK-10050201, TASK-10050301, TASK-10050401, TASK-10060201, TASK-10060401, TASK-10070201, TASK-10070301, TASK-10070401, TASK-10080401, TASK-10090201, TASK-10090301, TASK-10090401, TASK-10100201, TASK-10100301, TASK-10100401, TASK-10110401, TASK-21010401, TASK-21020401, TASK-21030401, TASK-21040401, TASK-21050401, TASK-21060401, TASK-21070401, TASK-21100401, TASK-22010401, TASK-22020401, TASK-24010401, TASK-24020401, TASK-24030401, TASK-23010401, TASK-23020401, TASK-23030401, TASK-23040401, TASK-23050401, TASK-23060401, TASK-23070401, TASK-23080401, TASK-23090401, TASK-24040401, TASK-21080401, TASK-21090401, TASK-21110401, TASK-21120401, TASK-25010401, TASK-25020401, TASK-82010401, TASK-82060101, TASK-82040501, TASK-05030101, TASK-05010101, TASK-01050201]

## 배포 서버 (80-02)

### Test Host 최초 준비
이름 : TASK-80020101
상태 : TODO
목표 : 
    - first-time-setup.md Step 0 ~ 10을 env.test Test Host에서 수행한다 (Step 11 최초 배포는 TASK-80020201). sudo가 필요한 Step 4·9(배포 계정 권한·`DEPLOY_DIR`, 방화벽)는 실행 전 사용자 확인을 받고, 권한이 없으면 사용자에게 요청한다 (WA-72). Step 6 Secret 파일은 사용자가 env.test.local에 넣은 값으로 Script가 만든다.
    - 기준 문서 : docs/deploy/first-time-setup.md, docs/deploy/environment.md, docs/deploy/variables.md
    - Agent는 env.test(env.test.local 포함)의 Test Host에서만 실제로 수행하고 env.stage·env.pub는 사용하지 않는다.
    - 보안 통제 (security-controls.md 2.3절) : CTRL-NET-003, 004, CTRL-SECRET-002, CTRL-AUTH-025
    - OQ-DEPLOY-007(ufw·Docker 게시 Port), OQ-DEPLOY-002(Disk 암호화 — Test Host는 적용하지 않음, Pub은 Q-61 사용자 결정), OQ-OPS-015(Host 시간대 확인)를 기록한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. `preflight.sh --env env.test`가 통과하고 Step별 확인 결과가 기록된다.
    2. 실행한 Runbook 단계별 결과(명령·종료 코드·판정)를 TASKS/TASK-80020101/에 기록한다.
    3. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    4. 이 TASK에서 생성·수정한 Test·Script 검사를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-80020101/에 저장한다.
의존 : [TASK-05030201, TASK-05030101, TASK-05050101, TASK-01090101]

### Test Host 첫 배포·검증
이름 : TASK-80020201
상태 : TODO
목표 : 
    - release-runbook.md 2절로 첫 버전을 env.test Test Host에 실제 배포하고 verification.md V-01 ~ V-08 전 항목(V-05는 `deploy-smoke.sh`, V-09는 Pub 전용 사용자 항목)을 통과시킨 뒤 Verification Record를 남긴다.
    - 기준 문서 : docs/deploy/release-runbook.md, docs/deploy/verification.md, docs/deploy/checklist.md
    - Agent는 env.test(env.test.local 포함)의 Test Host에서만 실제로 수행하고 env.stage·env.pub는 사용하지 않는다.
    - 보안 통제 (security-controls.md 2.3절) : CTRL-NET-001, 002, 005, 011, CTRL-SECRET-001, 002, 008, 011, CTRL-SUPPLY-003, 004, 005, 008, CTRL-AUTH-022, CTRL-DATA-002, CTRL-LOG-005, CTRL-APP-018
    - OQ-DEPLOY-013(Host Compose v1 1.29.2 `docker-compose config -q` 확인), OQ-OPS-013(`compose logs --since` v1 호환)을 이 배포에서 확인하고 다르면 문법·Script를 조정한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. docs/deploy/verification.md V-01 ~ V-08이 통과하고 Verification Record가 생성된다.
    2. docs/deploy/checklist.md 항목을 확인한다.
    3. 실행한 Runbook 단계별 결과(명령·종료 코드·판정)를 TASKS/TASK-80020201/에 기록한다.
    4. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    5. 이 TASK에서 생성·수정한 Test·Script 검사를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-80020201/에 저장한다.
의존 : [TASK-81020101, TASK-80010101, TASK-80020101, TASK-82060101]

### Pub 릴리즈 (사용자 수행)
이름 : TASK-80020301
상태 : TODO
목표 : 
    - **[사용자 수행]** 사용자가 Test Host 검증이 끝난 같은 Release Package로 release-runbook.md 1절 순서에 따라 env.pub Pub Host 최초 준비(first-time-setup.md, Step 10 인증서 포함)와 릴리즈를 수행하고 verification.md V-01 ~ V-09(V-09 TLS·외부 경로, OQ-TEST-012)를 확인한다. Agent는 env.pub를 사용하지 않는다.
    - 기준 문서 : docs/deploy/release-runbook.md, docs/deploy/first-time-setup.md, docs/deploy/verification.md
    - 선결 사용자 결정 : WA-56·OQ-DEPLOY-009(Pub Domain·`EDGE_SITE_ADDRESS`·`PUBLIC_BASE_URL`), WA-70·OQ-DEPLOY-001(SSH 허용 출처), Q-61·OQ-DEPLOY-002(Disk 암호화).
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. 사용자가 Pub verification.md V-01 ~ V-09 결과를 회신한다 (주소·Secret 미전달).
    2. 실행한 Runbook 단계별 결과(명령·종료 코드·판정)를 TASKS/TASK-80020301/에 기록한다.
    3. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    4. 이 TASK에서 생성·수정한 Test·Script 검사를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-80020301/에 저장한다.
의존 : [TASK-80030101, TASK-81010101, TASK-81020201, TASK-81030201, TASK-81040101, TASK-81050101, TASK-82040601, TASK-82040701, TASK-82020101, TASK-82020201, TASK-82020301, TASK-82020401, TASK-82020501]

### Stage 장기 안정성 테스트 (사용자 수행)
이름 : TASK-80020401
상태 : TODO
목표 : 
    - **[사용자 수행]** 사용자가 필요할 때 env.stage Stage Host에 같은 Release Package를 배포하고 stability-test.md 절차와 `stage_load` Profile(TASK-82050201)로 장기 안정성 테스트를 수행한다. Agent는 env.stage를 사용하지 않는다.
    - 기준 문서 : docs/deploy/stability-test.md, docs/deploy/release-runbook.md
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. stability-test.md 2절 측정 항목·판정 결과를 사용자가 회신한다.
    2. 실행한 Runbook 단계별 결과(명령·종료 코드·판정)를 TASKS/TASK-80020401/에 기록한다.
    3. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    4. 이 TASK에서 생성·수정한 Test·Script 검사를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-80020401/에 저장한다.
의존 : [TASK-80020301, TASK-82050201]

## 배포 되돌리기 (80-03)

### Test Host 되돌리기 훈련
이름 : TASK-80030101
상태 : TODO
목표 : 
    - rollback-runbook.md 2·4절을 env.test Test Host에서 실제로 수행한다 : 두 번째 Release Package(Patch 버전)를 배포한 뒤 직전 버전으로 되돌아가는지, 설정 되돌리기(R-설정)가 동작하는지 확인한다.
    - 기준 문서 : docs/deploy/rollback-runbook.md, docs/deploy/verification.md
    - Agent는 env.test(env.test.local 포함)의 Test Host에서만 실제로 수행하고 env.stage·env.pub는 사용하지 않는다.
    - 보안 통제 (security-controls.md 2.3절) : CTRL-SUPPLY-005, CTRL-LOG-005
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. 되돌린 뒤 verification.md V-01 ~ V-08이 다시 통과하고 운영 기록에 되돌리기 이력이 남는다.
    2. 실행한 Runbook 단계별 결과(명령·종료 코드·판정)를 TASKS/TASK-80030101/에 기록한다.
    3. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    4. 이 TASK에서 생성·수정한 Test·Script 검사를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-80030101/에 저장한다.
의존 : [TASK-80020201]

## 배포 App (80-05)

### Android 내부 테스트 배포
이름 : TASK-80050101
상태 : TODO
목표 : 
    - client-distribution.md 1·3절에 따라 env.test API 주소로 Android AAB를 Build·서명(Upload Key는 사용자 보관, `key.properties`)한다. Play Console 내부 테스트 트랙 업로드(웹)는 사용자가 한다 (OQ-DEPLOY-015).
    - 기준 문서 : docs/deploy/client-distribution.md
    - Agent는 env.test(env.test.local 포함)의 Test Host에서만 실제로 수행하고 env.stage·env.pub는 사용하지 않는다.
    - 보안 통제 (security-controls.md 2.3절) : CTRL-CLIENT-004, 005, CTRL-SECRET-004, 009, CTRL-DATA-012
    - Play Console 업로드와 테스터 지정은 **사용자 수행** 단계다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. AAB Build 검사(Secret 없음·평문 통신 설정·권한 목록)가 통과하고 사용자 업로드 결과(내부 테스트 버전 코드)가 기록된다.
    2. 실행한 Runbook 단계별 결과(명령·종료 코드·판정)를 TASKS/TASK-80050101/에 기록한다.
    3. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    4. 이 TASK에서 생성·수정한 Test·Script 검사를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-80050101/에 저장한다.
의존 : [TASK-10010402, TASK-10020202, TASK-10020402, TASK-10030302, TASK-10030402, TASK-10040202, TASK-10040402, TASK-10050202, TASK-10050402, TASK-10060402, TASK-10080402, TASK-10100402, TASK-10120302, TASK-10120402, TASK-21010402, TASK-21020402, TASK-21030402, TASK-21040402, TASK-21050402, TASK-21070402, TASK-22010402, TASK-24030402, TASK-23010402, TASK-23020402, TASK-23030402, TASK-23040402, TASK-23050402, TASK-23060402, TASK-23070402, TASK-23080402, TASK-21080402, TASK-21120402, TASK-25010402, TASK-25020402, TASK-80020201, TASK-05050101, TASK-05020101, TASK-82030101]

### iOS TestFlight 배포 (사용자 Mac)
이름 : TASK-80050201
상태 : TODO
목표 : 
    - **[사용자 수행]** 사용자가 Mac에서 client-distribution.md 4절에 따라 IPA를 Build·서명하고 Transporter로 TestFlight에 올린다 (WA-65, OQ-DEPLOY-015). Agent는 절차·Script 확인만 한다.
    - 기준 문서 : docs/deploy/client-distribution.md 4절
    - 보안 통제 (security-controls.md 2.3절) : CTRL-CLIENT-004, 005, CTRL-SECRET-004
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. TestFlight 빌드 번호와 Build 검사 결과가 기록된다.
    2. 실행한 Runbook 단계별 결과(명령·종료 코드·판정)를 TASKS/TASK-80050201/에 기록한다.
    3. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    4. 이 TASK에서 생성·수정한 Test·Script 검사를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-80050201/에 저장한다.
의존 : [TASK-05040101, TASK-05050101, TASK-82030301, TASK-80020201]

## 운영 기동·중지 (81-01)

### 기동·중지·재시작·재부팅 후 복구 검증
이름 : TASK-81010101
상태 : TODO
목표 : 
    - runbook-start-stop.md 1 ~ 7절(상태 확인, 기동, 중지, 재시작, Host 재부팅 후 복구, 점검용 edge 중지)을 env.test Test Host에서 실행한다. Host 재부팅은 실행 전 사용자 확인을 받는다.
    - 기준 문서 : docs/operation/runbook-start-stop.md, docs/operation/service-catalog.md
    - Agent는 env.test(env.test.local 포함)의 Test Host에서만 실제로 수행하고 env.stage·env.pub는 사용하지 않는다.
    - OQ-OPS-016 : 점검 중 안내는 `edge` 중지(연결 실패)로 단순화한 6절 절차를 확인한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. 각 Step의 예상 결과가 확인되고 재부팅 후 자동 기동이 확인된다 (NFR-AVAIL-003).
    2. 실행한 Runbook 단계별 결과(명령·종료 코드·판정)를 TASKS/TASK-81010101/에 기록한다.
    3. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    4. 이 TASK에서 생성·수정한 Test·Script 검사를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-81010101/에 저장한다.
의존 : [TASK-80020201]

## 운영 Schema (81-02)

### Test Host 최초 Schema 적용 (첫 배포 이전)
이름 : TASK-81020101
상태 : TODO
목표 : 
    - runbook-schema-migration.md 4.1절(`migrate.sh --initial`)을 첫 Migration 적용에 사용하여 env.test Test Host에 Revision 0001 ~ 0007을 적용하고 Role·권한(`migration_owner`, `app_rw`, `ops_readonly`)을 확인한다. 첫 배포(TASK-80020201) 이전에 수행한다.
    - 기준 문서 : docs/operation/runbook-schema-migration.md, docs/database/migration-plan.md
    - Agent는 env.test(env.test.local 포함)의 Test Host에서만 실제로 수행하고 env.stage·env.pub는 사용하지 않는다.
    - 보안 통제 (security-controls.md 2.3절) : CTRL-AUTH-022
    - OQ-OPS-004(Role 생성 Script 실제 동작)를 확인한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. `migrate current`가 최신 Head이고 계정별 권한 확인 Query 결과가 data-classification.md 3절과 일치한다.
    2. 실행한 Runbook 단계별 결과(명령·종료 코드·판정)를 TASKS/TASK-81020101/에 기록한다.
    3. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    4. 이 TASK에서 생성·수정한 Test·Script 검사를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-81020101/에 저장한다.
의존 : [TASK-80020101, TASK-80010101]

### Migration 적용·실패 복구 훈련
이름 : TASK-81020201
상태 : TODO
목표 : 
    - runbook-schema-migration.md 4·5절로 Test Host에서 시험 Revision(Expand 규칙, 3절) 적용 → 확인 지점 → 실패 복구(직전 Backup 복원 또는 downgrade)를 훈련한다.
    - 기준 문서 : docs/operation/runbook-schema-migration.md
    - Agent는 env.test(env.test.local 포함)의 Test Host에서만 실제로 수행하고 env.stage·env.pub는 사용하지 않는다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. 적용·실패 복구 각 Step의 결과와 소요 시간이 기록된다 (6절).
    2. 실행한 Runbook 단계별 결과(명령·종료 코드·판정)를 TASKS/TASK-81020201/에 기록한다.
    3. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    4. 이 TASK에서 생성·수정한 Test·Script 검사를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-81020201/에 저장한다.
의존 : [TASK-80020201, TASK-81030101]

## 운영 Backup (81-03)

### Backup 준비·실행
이름 : TASK-81030101
상태 : TODO
목표 : 
    - backup-restore.md 3·4절 : Test Host age 설치(sudo — 실행 전 사용자 확인), Backup 디렉터리, 사용자가 만든 공개 Key(`src/config/backup-recipient.test.pub`) 배치, `backup.sh` 실행(Database + Meal Photo 7일 전체·매일 증분, WA-75), 개발 PC `backup.sh --pull latest`로 Host 밖 보관(OQ-OPS-002 위치 미정 시 기본).
    - 기준 문서 : docs/operation/backup-restore.md
    - Agent는 env.test(env.test.local 포함)의 Test Host에서만 실제로 수행하고 env.stage·env.pub는 사용하지 않는다.
    - 보안 통제 (security-controls.md 2.3절) : CTRL-DATA-007, 008
    - OQ-OPS-001(Meal Photo Backup 포함, WA-75 `OPS_BACKUP_PHOTOS=yes`), OQ-OPS-003(age 공개 Key 방식, Host에는 공개 Key만)을 따른다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. Backup 파일이 암호화되어 생성되고 Host 밖 사본과 Checksum이 일치한다.
    2. 실행한 Runbook 단계별 결과(명령·종료 코드·판정)를 TASKS/TASK-81030101/에 기록한다.
    3. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    4. 이 TASK에서 생성·수정한 Test·Script 검사를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-81030101/에 저장한다.
의존 : [TASK-80020201, TASK-05030101, TASK-05050101]

### Backup·복원 훈련
이름 : TASK-81030201
상태 : TODO
목표 : 
    - backup-restore.md 7절 복원 훈련을 Test Host에서 1회 수행한다 : Key 없이 열기 실패 확인, 복원, 삭제된 Account 재삭제(`export-deleted-accounts`·`redelete-accounts`), `photo-reconcile`, 로그인 불가 확인 (SEC-INT-10, TEST-SEC-058, 062).
    - 기준 문서 : docs/operation/backup-restore.md 4·7·8절
    - Agent는 env.test(env.test.local 포함)의 Test Host에서만 실제로 수행하고 env.stage·env.pub는 사용하지 않는다.
    - 보안 통제 (security-controls.md 2.3절) : CTRL-DATA-007, 008, 009, CTRL-SECRET-010
    - OQ-OPS-017(db Container local trust), OQ-OPS-018(Backup 이후 삭제 요청 목록), OQ-OPS-012(훈련 주기)를 확인·기록한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. 복원 훈련 결과(소요 시간 vs RTO, 재삭제 수, 파일 없는 행 수, 판정)가 TASKS/TASK-81030201/에 기록된다.
    2. 실행한 Runbook 단계별 결과(명령·종료 코드·판정)를 TASKS/TASK-81030201/에 기록한다.
    3. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    4. 이 TASK에서 생성·수정한 Test·Script 검사를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-81030201/에 저장한다.
의존 : [TASK-81030101, TASK-21080401, TASK-23090401]

## 운영 감시·Log (81-04)

### 감시·Log 설정
이름 : TASK-81040101
상태 : TODO
목표 : 
    - monitoring.md 6절(감시 시작 : `status.sh --check`, `alert-test` 경보 메일, `security-report` MON 확인)과 logging.md(Container Log 회전 10MB × 5, 보관·조회)를 Test Host에 설정하고 확인한다.
    - 기준 문서 : docs/operation/monitoring.md, docs/operation/logging.md
    - Agent는 env.test(env.test.local 포함)의 Test Host에서만 실제로 수행하고 env.stage·env.pub는 사용하지 않는다.
    - 보안 통제 (security-controls.md 2.3절) : CTRL-LOG-006, 007, 008
    - OQ-OPS-010(Log 보관 기간)을 확인한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. `status.sh --check`가 감시 항목별 정상 판정을 출력하고 `alert-test` 메일 수신을 사용자가 확인한다.
    2. 실행한 Runbook 단계별 결과(명령·종료 코드·판정)를 TASKS/TASK-81040101/에 기록한다.
    3. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    4. 이 TASK에서 생성·수정한 Test·Script 검사를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-81040101/에 저장한다.
의존 : [TASK-80020201]

## 운영 정기점검 (81-05)

### 정기 점검 체계 등록
이름 : TASK-81050101
상태 : TODO
목표 : 
    - maintenance.md 1·2절과 checklist.md의 정기 작업(자동 Backup, 정리 작업, 보고)을 `schedule.sh --install`로 Test Host Cron에 등록하고 첫 실행을 확인한다.
    - 기준 문서 : docs/operation/maintenance.md, docs/operation/checklist.md
    - Agent는 env.test(env.test.local 포함)의 Test Host에서만 실제로 수행하고 env.stage·env.pub는 사용하지 않는다.
    - 보안 통제 (security-controls.md 2.3절) : CTRL-NET-012
    - OQ-OPS-015(Host 시간대 — UTC면 CRON 값 환산), OQ-OPS-011(계획 점검 기록), OQ-OPS-014(`chattr +a` 선택)를 처리한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. `schedule.sh --install` 결과(등록된 작업·시간대)와 첫 자동 실행 결과가 기록된다.
    2. 실행한 Runbook 단계별 결과(명령·종료 코드·판정)를 TASKS/TASK-81050101/에 기록한다.
    3. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    4. 이 TASK에서 생성·수정한 Test·Script 검사를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-81050101/에 저장한다.
의존 : [TASK-81030101, TASK-81040101]

## 운영 보안 (81-06)

### 보안 운영 리허설
이름 : TASK-81060101
상태 : TODO
목표 : 
    - security-operations.md 2 ~ 6절을 Test Host에서 리허설한다 : Secret 교체(DB 비밀번호·Hash Key 등, `ops.sh set-db-password --role ops_readonly` 포함), 인증서 갱신 절차 확인(Test는 TLS off 예외 — 절차 검토만), 감사 Log 월간 검토, 보안 경보 대응, 관리 명령(`revoke-sessions`, `close-cleanup-task`, `data-access`) 사용.
    - 기준 문서 : docs/operation/security-operations.md
    - Agent는 env.test(env.test.local 포함)의 Test Host에서만 실제로 수행하고 env.stage·env.pub는 사용하지 않는다.
    - 보안 통제 (security-controls.md 2.3절) : CTRL-AUTHZ-007, 008, CTRL-SECRET-006, 007, CTRL-AUTH-005, CTRL-LOG-005
    - OQ-OPS-021·OQ-DB-005 : secret-controls.md의 SI-17(`DB_OPS_READONLY_PASSWORD`)·SI-18 제안(`UNLINK_VALUE_ENCRYPTION_KEY`) 표기를 정리한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. 각 리허설 Step 결과와 교체 후 서비스 정상(V-04·V-05)이 기록된다.
    2. 실행한 Runbook 단계별 결과(명령·종료 코드·판정)를 TASKS/TASK-81060101/에 기록한다.
    3. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    4. 이 TASK에서 생성·수정한 Test·Script 검사를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-81060101/에 저장한다.
의존 : [TASK-80020201, TASK-81040101]

## 운영 외부확인 (81-07)

### 외부 가용성 확인 등록
이름 : TASK-81070101
상태 : TODO
목표 : 
    - monitoring.md 5절에 따라 개발 PC 작업 스케줄러(사용자 단위)에 `external-check.sh --record`를 등록하고 측정을 확인한다 (WA-76, OQ-OPS-009). 외부 Uptime 서비스는 사용자가 필요 시 추가한다.
    - 기준 문서 : docs/operation/monitoring.md 5절
    - Agent는 env.test(env.test.local 포함)의 Test Host에서만 실제로 수행하고 env.stage·env.pub는 사용하지 않는다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. `external-check.sh --record` 기록이 생성되고 등록 결과가 기록된다.
    2. 실행한 Runbook 단계별 결과(명령·종료 코드·판정)를 TASKS/TASK-81070101/에 기록한다.
    3. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    4. 이 TASK에서 생성·수정한 Test·Script 검사를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-81070101/에 저장한다.
의존 : [TASK-80020201]

## 운영 Pub·Stage (81-09)

### Pub·Stage 운영 적용 (사용자 수행)
이름 : TASK-81090101
상태 : TODO
목표 : 
    - **[사용자 수행]** 사용자가 Pub(필요 시 Stage) Host에 Test Host에서 검증한 운영 절차(Backup 준비, 감시 시작, `schedule.sh --install`, 외부 확인)를 같은 Runbook으로 적용한다. Agent는 env.stage·env.pub를 사용하지 않는다.
    - 기준 문서 : docs/operation/README.md, backup-restore.md, monitoring.md, maintenance.md
    - 사용자 결정 대기 : OQ-OPS-002(Offsite 위치, WA-56), OQ-OPS-019(유출 통지 기한, WA-55), OQ-OPS-020(Host Disk 크기).
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. 사용자가 적용 결과(판정만)를 회신한다.
    2. 실행한 Runbook 단계별 결과(명령·종료 코드·판정)를 TASKS/TASK-81090101/에 기록한다.
    3. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    4. 이 TASK에서 생성·수정한 Test·Script 검사를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-81090101/에 저장한다.
의존 : [TASK-80020301, TASK-81050101, TASK-81060101, TASK-81070101]

## 테스트 기반 (82-01)

### 테스트 Runner·Suite·Reporter
이름 : TASK-82010101
상태 : TODO
목표 : 
    - `src/tests/` 골격, pytest·Flutter 설정(Marker·Tag), `suites/run.ps1`·`run.sh`·`suites.toml`(env.stage·env.pub·*.local 거부 종료 코드 5), Reporter(pytest Plugin, Flutter 변환기, 집계·Baseline·Coverage·AC 연결률), `src/tests/README.md`, `.gitignore`를 작성한다 (82-01-01).
    - 기준 문서 : docs/test/tooling.md, docs/test/suites.md, docs/test/reporter.md, docs/test/test-environment.md, docs/test/test-strategy.md 9.1절
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. `test:smoke`(`pwsh src/tests/suites/run.ps1 smoke`, `bash run.sh smoke`)가 실행되고 Reporter가 상세 결과와 전체 통계(계층·Domain·실패·느린 10개·Coverage·AC 연결률)를 Console과 `src/tests/reports/`에 출력한다.
    2. Reporter 자체 테스트가 통과하고 실패 시 종료 코드 1을 반환한다.
    3. `src/tests/README.md`가 작성되어 있다.
    4. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    5. 이 TASK에서 생성·수정한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-82010101/에 저장한다.
의존 : [TASK-01090101]

### 공통 Fake·Fixture·Helper
이름 : TASK-82010201
상태 : TODO
목표 : 
    - `FixedClock`, `SequenceIdGenerator`, Builder 기반, 이미지 Fixture 생성기(Pillow), 공격 Payload 목록, Fake JWKS Key 생성 Helper, mobile 공통 Fake(`src/tests/fakes/mobile/`, 상대 경로 Barrel)를 작성한다 (82-01-02).
    - 기준 문서 : docs/test/test-environment.md 4·7절, docs/test/tooling.md 2.1절
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. `smoke`에 Helper 자체 테스트가 포함되어 통과한다.
    2. OQ-TEST-003 : mobile Fake 상대 경로 가져오기가 `flutter analyze`·`flutter test`에서 동작하는지 확인하고, 문제가 있으면 Path Package로 바꾸고 tooling.md 2.1절을 갱신한다.
    3. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    4. 이 TASK에서 생성·수정한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-82010201/에 저장한다.
의존 : [TASK-82010101]

### 정적 검사·Script 테스트 단계
이름 : TASK-82010301
상태 : TODO
목표 : 
    - `static` 단계(Ruff·mypy·import-linter·flutter analyze·ShellCheck·PSScriptAnalyzer·Compose·env·Secret 검사)와 `ops` Script 테스트 기반(가짜 env·Stub 명령)을 만들고 기존 배포·운영 Script 테스트를 이관한다 (82-01-03).
    - 기준 문서 : docs/test/suites.md, docs/test/security-tests.md 6절
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. `test:regression`에 static·ops 단계가 포함되어 통과한다.
    2. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    3. 이 TASK에서 생성·수정한 Test를 모두 통과한다.
    4. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-82010301/에 저장한다.
의존 : [TASK-82010101, TASK-01050201]

### sandbox E2E 기반
이름 : TASK-82010401
상태 : TODO
목표 : 
    - `src/deploy/compose.sandbox.yaml`(mailpit, fake-sns, Image Tag `sandbox`, Compose v1 문법), `fake_sns` 서버, Runner의 Compose 수명 주기·임시 Secret, E2E Helper(API Client, Mailpit Link 추출), env.sandbox 테스트 Key, `src/backend/Dockerfile`(OQ-DEPLOY-014 : `BUILD_DIR` Build Arg, 비 Root UID 10001), Release Gate 변경(`build-package.ps1` → `full`)을 작성한다 (82-01-04).
    - 기준 문서 : docs/test/test-environment.md 2·4절, docs/test/test-strategy.md 9.1절
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 테스트 기반 구축 TASK이며 공통 기능 10-01·10-06 FD 이후, 모든 Domain TASK보다 먼저 수행한다 (test-strategy.md 9.1절).
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. `test:e2e`가 `/health` E2E 1개로 동작하고 `compose config` v1 문법 검사가 통과한다.
    2. OQ-TEST-001(Release Gate `full`), OQ-TEST-002(compose.sandbox.yaml)를 Closed로 갱신한다. OQ-TEST-015(`full` 30분) 측정값을 report.md에 기록한다.
    3. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    4. 이 TASK에서 생성·수정한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-82010401/에 저장한다.
의존 : [TASK-82010101, TASK-10010401, TASK-10060401]

## 테스트 E2E (82-02)

### E2E 인증
이름 : TASK-82020101
상태 : TODO
목표 : 
    - E2E-AUTH-01 ~ 05 API·Web E2E를 sandbox Compose(edge 경유)로 작성·실행한다 (UC-AUTH-001 ~ 005, 010). 관련 Use Case의 기능 TASK가 모두 끝난 뒤 수행한다.
    - 기준 문서 : docs/test/test-strategy.md 5.1·9.2절, docs/test/test-environment.md
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. `test:e2e`에서 E2E-AUTH-01 ~ 05가 모두 통과하고 Reporter에 E2E ID·Use Case 연결이 출력된다.
    2. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    3. 이 TASK에서 생성·수정한 Test를 모두 통과한다.
    4. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-82020101/에 저장한다.
의존 : [TASK-21010401, TASK-21010402, TASK-21020401, TASK-21020402, TASK-21030401, TASK-21030402, TASK-21040401, TASK-21040402, TASK-21050401, TASK-21050402, TASK-21060401, TASK-21060302, TASK-21070401, TASK-21070402, TASK-21100401, TASK-21100302, TASK-21120401, TASK-21120402, TASK-22020401, TASK-82010401]

### E2E Account
이름 : TASK-82020201
상태 : TODO
목표 : 
    - E2E-USER-01 ~ 03 API·Web E2E를 sandbox Compose(edge 경유)로 작성·실행한다 (UC-USER-001, 002). 관련 Use Case의 기능 TASK가 모두 끝난 뒤 수행한다.
    - 기준 문서 : docs/test/test-strategy.md 5.1·9.2절, docs/test/test-environment.md
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. `test:e2e`에서 E2E-USER-01 ~ 03가 모두 통과하고 Reporter에 E2E ID·Use Case 연결이 출력된다.
    2. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    3. 이 TASK에서 생성·수정한 Test를 모두 통과한다.
    4. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-82020201/에 저장한다.
의존 : [TASK-21080401, TASK-21080402, TASK-21110401, TASK-22010401, TASK-22010402, TASK-22020401, TASK-23090401, TASK-24040401, TASK-82010401]

### E2E 식사 기록
이름 : TASK-82020301
상태 : TODO
목표 : 
    - E2E-MEAL-01 ~ 07 API·Web E2E를 sandbox Compose(edge 경유)로 작성·실행한다 (UC-MEAL-001 ~ 004). 관련 Use Case의 기능 TASK가 모두 끝난 뒤 수행한다.
    - 기준 문서 : docs/test/test-strategy.md 5.1·9.2절, docs/test/test-environment.md
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. `test:e2e`에서 E2E-MEAL-01 ~ 07가 모두 통과하고 Reporter에 E2E ID·Use Case 연결이 출력된다.
    2. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    3. 이 TASK에서 생성·수정한 Test를 모두 통과한다.
    4. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-82020301/에 저장한다.
의존 : [TASK-23010401, TASK-23010402, TASK-23020401, TASK-23020402, TASK-23030401, TASK-23030402, TASK-23040401, TASK-23040402, TASK-23050401, TASK-23050402, TASK-23060401, TASK-23060402, TASK-23070401, TASK-23070402, TASK-23080401, TASK-23080402, TASK-23090401, TASK-24010401, TASK-24020401, TASK-24030401, TASK-24030402, TASK-24040401, TASK-82010401]

### E2E 현황
이름 : TASK-82020401
상태 : TODO
목표 : 
    - E2E-INTAKE-01, 02 API·Web E2E를 sandbox Compose(edge 경유)로 작성·실행한다 (UC-INTAKE-001, 002). 관련 Use Case의 기능 TASK가 모두 끝난 뒤 수행한다.
    - 기준 문서 : docs/test/test-strategy.md 5.1·9.2절, docs/test/test-environment.md
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. `test:e2e`에서 E2E-INTAKE-01, 02가 모두 통과하고 Reporter에 E2E ID·Use Case 연결이 출력된다.
    2. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    3. 이 TASK에서 생성·수정한 Test를 모두 통과한다.
    4. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-82020401/에 저장한다.
의존 : [TASK-25010401, TASK-25010402, TASK-25020401, TASK-25020402, TASK-22010401, TASK-22010402, TASK-23040401, TASK-23040402, TASK-82010401]

### E2E 공통 (App 버전 확인)
이름 : TASK-82020501
상태 : TODO
목표 : 
    - E2E-SYS-01(FR-COM-003 최소 App 버전 426)을 sandbox Compose로 작성·실행한다.
    - 기준 문서 : docs/test/test-strategy.md 5.1·9.2절
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. `test:e2e`에서 E2E-SYS-01이 통과한다.
    2. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    3. 이 TASK에서 생성·수정한 Test를 모두 통과한다.
    4. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-82020501/에 저장한다.
의존 : [TASK-10100401, TASK-10100402, TASK-82010401]

## 테스트 Platform (82-03)

### PLT-01 Android Emulator device Suite·App E2E
이름 : TASK-82030101
상태 : TODO
목표 : 
    - PLT-01 : integration_test 구성(`src/mobile/integration_test/`), Emulator 기동 Script, Fixture 사진 `adb push`, App E2E(APP-E2E-01 ~ 04, test-strategy.md 5.2절, 82-02-06을 이 TASK에 포함)를 sandbox API로 실행하고 Reporter에 연결한다.
    - 기준 문서 : docs/test/platform-hardware.md 5절, docs/test/test-strategy.md 5.2·9.2절
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. `device` Suite(Android Emulator API 36·30)에서 APP-E2E-01 ~ 04가 통과하고 Reporter 결과가 출력된다.
    2. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    3. 이 TASK에서 생성·수정한 Test를 모두 통과한다.
    4. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-82030101/에 저장한다.
의존 : [TASK-10010402, TASK-10020202, TASK-10020402, TASK-10030302, TASK-10030402, TASK-10040202, TASK-10040402, TASK-10050202, TASK-10050402, TASK-10060402, TASK-10080402, TASK-10100402, TASK-10120302, TASK-10120402, TASK-21010402, TASK-21020402, TASK-21030402, TASK-21040402, TASK-21050402, TASK-21070402, TASK-22010402, TASK-24030402, TASK-23010402, TASK-23020402, TASK-23030402, TASK-23040402, TASK-23050402, TASK-23060402, TASK-23070402, TASK-23080402, TASK-21080402, TASK-21120402, TASK-25010402, TASK-25020402, TASK-82010401, TASK-05020201]

### PLT-02 Android 실제 기기 확인
이름 : TASK-82030201
상태 : TODO
목표 : 
    - **[사용자 수행]** 사용자가 보유한 Android 기기로 HW-AND-01 ~ 12 확인표를 수행하고(WA-78), Agent는 확인표 작성·USB 연결 시 설치·Log 수집·기기 Fixture 수집(platform-hardware.md 3절)을 보조한다. App Links 실제 OS 검증(HW-AND-03)은 Pub Domain 준비 후 사용자가 확인한다 (WA-77, OQ-TEST-007).
    - 기준 문서 : docs/test/platform-hardware.md 4.1·5절
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. HW-AND-01 ~ 12 결과(통과/실패/보류+사유)가 TASKS/TASK-82030201/에 기록되어 있다.
    2. OQ-TEST-008(Q-91 실제 기기 보유) 상태를 갱신한다.
    3. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    4. 이 TASK에서 생성·수정한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-82030201/에 저장한다.
의존 : [TASK-82030101, TASK-80020201, TASK-80050101]

### PLT-03 iOS Simulator·Build 검증 (사용자 Mac)
이름 : TASK-82030301
상태 : TODO
목표 : 
    - **[사용자 수행]** 사용자가 Mac에서 `run.sh device -Platform ios`와 `build-ios.sh` 결과물 Build 검사를 실행하고 결과 JSON을 저장소로 반입한다 (WA-65, WA-80). Agent는 Script·절차 문서만 작성한다.
    - 기준 문서 : docs/test/platform-hardware.md 5절, docs/deploy/client-distribution.md 4절
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. iOS Simulator `device` 결과 JSON이 Reporter로 집계되어 report.md에 기록되어 있다.
    2. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    3. 이 TASK에서 생성·수정한 Test를 모두 통과한다.
    4. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-82030301/에 저장한다.
의존 : [TASK-10010402, TASK-10020202, TASK-10020402, TASK-10030302, TASK-10030402, TASK-10040202, TASK-10040402, TASK-10050202, TASK-10050402, TASK-10060402, TASK-10080402, TASK-10100402, TASK-10120302, TASK-10120402, TASK-21010402, TASK-21020402, TASK-21030402, TASK-21040402, TASK-21050402, TASK-21070402, TASK-22010402, TASK-24030402, TASK-23010402, TASK-23020402, TASK-23030402, TASK-23040402, TASK-23050402, TASK-23060402, TASK-23070402, TASK-23080402, TASK-21080402, TASK-21120402, TASK-25010402, TASK-25020402, TASK-05040101]

### PLT-04 iOS 실제 기기 확인
이름 : TASK-82030401
상태 : TODO
목표 : 
    - **[사용자 수행]** 사용자가 iOS 기기(iOS 15.8.6 포함)로 HW-IOS-01 ~ 12를 수행하고 HEIC Fixture를 수집한다 (WA-78). Universal Links 실제 확인은 Pub Domain 준비 후 (WA-77).
    - 기준 문서 : docs/test/platform-hardware.md 4.2·5절
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. HW-IOS-01 ~ 12 결과가 TASKS/TASK-82030401/에 기록되어 있다.
    2. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    3. 이 TASK에서 생성·수정한 Test를 모두 통과한다.
    4. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-82030401/에 저장한다.
의존 : [TASK-82030301, TASK-80020201, TASK-80050201]

### PLT-05 Web 안내 페이지 Browser 확인
이름 : TASK-82030501
상태 : TODO
목표 : 
    - **[사용자 수행]** 사용자가 Browser로 Test Host의 Web 안내 페이지 HW-WEB-01 ~ 03을 확인한다.
    - 기준 문서 : docs/test/platform-hardware.md 4.3·5절
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. HW-WEB-01 ~ 03 결과가 TASKS/TASK-82030501/에 기록되어 있다.
    2. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    3. 이 TASK에서 생성·수정한 Test를 모두 통과한다.
    4. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-82030501/에 저장한다.
의존 : [TASK-21050401, TASK-21110401, TASK-80020201]

## 테스트 통합보안 (82-04)

### SEC-INT-01 Route 전수·운영 기능 부재 검사
이름 : TASK-82040101
상태 : TODO
목표 : 
    - SEC-INT-01 : 모든 Route 열거 ↔ 인증 전 허용 목록(api-catalog.md 2절) 대조, 운영 기능 Route 없음 (TEST-SEC-001, 002, 024, 029 / CTRL-AUTH-001, 021).
    - 기준 문서 : docs/test/security-tests.md 3·4·6절
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. `ia` Suite에서 SEC-INT-01 검증이 모두 통과하고 대상 TEST-SEC·CTRL 연결이 Reporter에 출력된다.
    2. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    3. 이 TASK에서 생성·수정한 Test를 모두 통과한다.
    4. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-82040101/에 저장한다.
의존 : [TASK-10030301, TASK-10040301, TASK-10050301, TASK-10070301, TASK-10090301, TASK-10100301, TASK-21010301, TASK-21020301, TASK-21030301, TASK-21040301, TASK-21050301, TASK-21060301, TASK-21070301, TASK-21100301, TASK-22010301, TASK-22020301, TASK-24010301, TASK-24020301, TASK-24030301, TASK-23010301, TASK-23020301, TASK-23030301, TASK-23040301, TASK-23050301, TASK-23060301, TASK-23070301, TASK-23080301, TASK-23090301, TASK-24040301, TASK-21080301, TASK-21090301, TASK-21110301, TASK-21120301, TASK-25010301, TASK-25020301]

### SEC-INT-02 교차 Account E2E
이름 : TASK-82040201
상태 : TODO
목표 : 
    - SEC-INT-02 : User A·B로 모든 User Resource API 조회·수정·삭제·목록·집계·사진 → 동일 404, 0건 변경, Audit (TEST-SEC-025, 026, 027 / CTRL-AUTHZ-002, 003, 005, CTRL-APP-003).
    - 기준 문서 : docs/test/security-tests.md 3·4·6절
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. `e2e` Suite에서 SEC-INT-02 검증이 모두 통과하고 대상 TEST-SEC·CTRL 연결이 Reporter에 출력된다.
    2. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    3. 이 TASK에서 생성·수정한 Test를 모두 통과한다.
    4. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-82040201/에 저장한다.
의존 : [TASK-22010301, TASK-22010401, TASK-22020301, TASK-22020401, TASK-24010301, TASK-24010401, TASK-24020301, TASK-24020401, TASK-24030301, TASK-24030401, TASK-23010301, TASK-23010401, TASK-23020301, TASK-23020401, TASK-23030301, TASK-23030401, TASK-23040301, TASK-23040401, TASK-23050301, TASK-23050401, TASK-23060301, TASK-23060401, TASK-23070301, TASK-23070401, TASK-23080301, TASK-23080401, TASK-23090301, TASK-23090401, TASK-24040301, TASK-24040401, TASK-25010301, TASK-25010401, TASK-25020301, TASK-25020401, TASK-82010401]

### SEC-INT-03 Log·Audit 위생 E2E
이름 : TASK-82040301
상태 : TODO
목표 : 
    - SEC-INT-03 : 대표 Scenario(가입, 로그인 실패, 식사 기록, Account Deletion, Web SNS 삭제) 실행 후 Container Log·Audit·Runner 출력에서 금지 항목 Pattern 0건, SEC-UNLINK-08 Pattern 포함 (TEST-SEC-023, 041 / CTRL-LOG-003, 004, CTRL-SECRET-005).
    - 기준 문서 : docs/test/security-tests.md 3·4·6절
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. `e2e` Suite에서 SEC-INT-03 검증이 모두 통과하고 대상 TEST-SEC·CTRL 연결이 Reporter에 출력된다.
    2. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    3. 이 TASK에서 생성·수정한 Test를 모두 통과한다.
    4. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-82040301/에 저장한다.
의존 : [TASK-21010401, TASK-21010402, TASK-21020401, TASK-21020402, TASK-21030401, TASK-21030402, TASK-21040401, TASK-21040402, TASK-21050401, TASK-21050402, TASK-21060401, TASK-21060302, TASK-21070401, TASK-21070402, TASK-21100401, TASK-21100302, TASK-23010401, TASK-23010402, TASK-23020401, TASK-23020402, TASK-23030401, TASK-23030402, TASK-23040401, TASK-23040402, TASK-23050401, TASK-23050402, TASK-23060401, TASK-23060402, TASK-23070401, TASK-23070402, TASK-23080401, TASK-23080402, TASK-23090401, TASK-21080401, TASK-21080402, TASK-21090401, TASK-21110401, TASK-21120401, TASK-21120402, TASK-10020401, TASK-82010401]

### SEC-INT-04 Edge·Container 구성 E2E
이름 : TASK-82040401
상태 : TODO
목표 : 
    - SEC-INT-04 : `/docs`·`/openapi.json`·임의 경로 404, 6MB·64KB 초과 413, 보안 Header, 위조 `X-Forwarded-For` 무시, Container 안 파일 권한, edge→db 연결 실패 (TEST-SEC-034, 037, 053 / CTRL-NET-002, 007, 008, 009, CTRL-APP-014, 019).
    - 기준 문서 : docs/test/security-tests.md 3·4·6절
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. `e2e` Suite에서 SEC-INT-04 검증이 모두 통과하고 대상 TEST-SEC·CTRL 연결이 Reporter에 출력된다.
    2. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    3. 이 TASK에서 생성·수정한 Test를 모두 통과한다.
    4. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-82040401/에 저장한다.
의존 : [TASK-10060401, TASK-10100401, TASK-23010401, TASK-82010401]

### SEC-INT-05 정적 보안 검사
이름 : TASK-82040501
상태 : TODO
목표 : 
    - SEC-INT-05 : Compose `ports`·Network·`read_only`·`cap_drop`·Digest, Dockerfile 비 Root, `verify=False`·문자열 SQL 금지(Ruff `S`), ShellCheck·PSScriptAnalyzer, env 파일 규칙, 저장소 Secret Scan, Keystore 미포함, Table 정의 등급 주석 (TEST-SEC-031, 033, 039 / CTRL-NET-001, 002, 011, CTRL-SECRET-001, 002, 009, CTRL-SUPPLY-002, 005, CTRL-AUTH-023, CTRL-APP-004, 014, CTRL-DATA-001, CTRL-CLIENT-009). 기능 TASK 진행 중에도 `static` 단계로 계속 실행된다.
    - 기준 문서 : docs/test/security-tests.md 3·4·6절
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. `static` Suite에서 SEC-INT-05 검증이 모두 통과하고 대상 TEST-SEC·CTRL 연결이 Reporter에 출력된다.
    2. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    3. 이 TASK에서 생성·수정한 Test를 모두 통과한다.
    4. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-82040501/에 저장한다.
의존 : [TASK-82010301, TASK-82010401, TASK-01050201]

### SEC-INT-06 빌드 결과물 보안 검사
이름 : TASK-82040601
상태 : TODO
목표 : 
    - SEC-INT-06 : Release Package·Image Secret 0건·허용 목록·취약점 보고·Release Gate 통과 기록, AAB·IPA Secret·평문 통신 설정·권한 목록 (TEST-SEC-030, 031, 036, 065 / CTRL-SECRET-003, 004, CTRL-SUPPLY-001, 007, 009, CTRL-CLIENT-004, 005, CTRL-NET-006). IPA 검사는 사용자 Mac 결과물로 한다.
    - 기준 문서 : docs/test/security-tests.md 3·4·6절
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. `build_check` Suite에서 SEC-INT-06 검증이 모두 통과하고 대상 TEST-SEC·CTRL 연결이 Reporter에 출력된다.
    2. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    3. 이 TASK에서 생성·수정한 Test를 모두 통과한다.
    4. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-82040601/에 저장한다.
의존 : [TASK-80010101, TASK-80050101]

### SEC-INT-07 배포 후 보안 점검 (Test Host)
이름 : TASK-82040701
상태 : TODO
목표 : 
    - SEC-INT-07 : env.test Test Host에서 외부 Port 점검, edge→db·db Outbound 실패, `docker inspect`(비 Root·Capability·read_only), `sshd` 설정, DB 계정 권한, TLS off 예외 조건, Secret 파일 권한, 연결 파일 형식 (TEST-SEC-032, 034, 035, 036 / CTRL-NET-001 ~ 005, 010, 011, 013, CTRL-AUTH-022, 024, 025, CTRL-SECRET-002, 008, CTRL-DATA-002).
    - 기준 문서 : docs/test/security-tests.md 3·4·6절
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. `postdeploy (`deployed`, env.test)` Suite에서 SEC-INT-07 검증이 모두 통과하고 대상 TEST-SEC·CTRL 연결이 Reporter에 출력된다.
    2. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    3. 이 TASK에서 생성·수정한 Test를 모두 통과한다.
    4. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-82040701/에 저장한다.
의존 : [TASK-80020201]

### SEC-INT-08 배포·운영 Script 보안 테스트
이름 : TASK-82040801
상태 : TODO
목표 : 
    - SEC-INT-08 : 비대화형 pub 거부, `--dry-run` 출력 Secret 0건, 운영 기록 생성, 변조 Package·같은 버전·Verification Record 없음 거부, 동시 실행 잠금, 목적 인자 없는 데이터 조회 거부 (TEST-SEC-040, 041 / CTRL-SECRET-005, 011, CTRL-SUPPLY-003, 004, 005, 008, CTRL-AUTHZ-007, 008, CTRL-AUTH-005, CTRL-LOG-005, 006, 008).
    - 기준 문서 : docs/test/security-tests.md 3·4·6절
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. `ops` Suite에서 SEC-INT-08 검증이 모두 통과하고 대상 TEST-SEC·CTRL 연결이 Reporter에 출력된다.
    2. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    3. 이 TASK에서 생성·수정한 Test를 모두 통과한다.
    4. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-82040801/에 저장한다.
의존 : [TASK-82010301]

### SEC-INT-09 Account Deletion 완전 삭제 E2E
이름 : TASK-82040901
상태 : TODO
목표 : 
    - SEC-INT-09 : App·Web(Email·SNS) 삭제 후 Account ID 검색 0건(제외 : Deletion Record·Audit·미완료 Cleanup Task), 연결 해제 요청, AS-FEAT-021 SEC-UNLINK-07·08 (TEST-SEC-061, 070 / CTRL-DATA-005, 006, CTRL-AUTHZ-008).
    - 기준 문서 : docs/test/security-tests.md 3·4·6절
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. `e2e` Suite에서 SEC-INT-09 검증이 모두 통과하고 대상 TEST-SEC·CTRL 연결이 Reporter에 출력된다.
    2. OQ-DB-011·OQ-TEST-011 : TEST-SEC-061 / CTRL-DATA-005 제외 대상에 미완료 Cleanup Task를 추가하도록 보안 문서(security-traceability.md, security-controls.md)를 갱신한다.
    3. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    4. 이 TASK에서 생성·수정한 Test를 모두 통과한다.
    5. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-82040901/에 저장한다.
의존 : [TASK-21080401, TASK-21080402, TASK-21110401, TASK-22020401, TASK-23090401, TASK-24040401, TASK-82010401]

## 테스트 성능 (82-05)

### PERF-01 성능·규모 테스트
이름 : TASK-82050101
상태 : TODO
목표 : 
    - `seed_scale.py`(User 1,000명 × 90일 × 3식), `src/tests/perf/load.py`(asyncio + httpx), `perf` Suite를 작성하고 sandbox Compose에서 실행한다 (test-strategy.md 8.1절). Test Host 측정은 `perf -Env env.test -Profile read-write`(인식 제외)만 선택 실행한다.
    - 기준 문서 : docs/test/test-strategy.md 8.1절
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. `perf` 결과(p95·오류율·Argon2id 시간·동시 예약 정확성·크기)가 Reporter 형식으로 출력되고 판정 기준(8.1절)을 통과하거나 차이를 report.md에 기록한다 (OQ-TEST-013 참고 판정).
    2. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    3. 이 TASK에서 생성·수정한 Test를 모두 통과한다.
    4. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-82050101/에 저장한다.
의존 : [TASK-10010401, TASK-10020201, TASK-10020401, TASK-10030101, TASK-10030201, TASK-10030301, TASK-10030401, TASK-10040201, TASK-10040301, TASK-10040401, TASK-10050201, TASK-10050301, TASK-10050401, TASK-10060201, TASK-10060401, TASK-10070201, TASK-10070301, TASK-10070401, TASK-10080401, TASK-10090201, TASK-10090301, TASK-10090401, TASK-10100201, TASK-10100301, TASK-10100401, TASK-10110401, TASK-21010401, TASK-21020401, TASK-21030401, TASK-21040401, TASK-21050401, TASK-21060401, TASK-21070401, TASK-21100401, TASK-22010401, TASK-22020401, TASK-24010401, TASK-24020401, TASK-24030401, TASK-23010401, TASK-23020401, TASK-23030401, TASK-23040401, TASK-23050401, TASK-23060401, TASK-23070401, TASK-23080401, TASK-23090401, TASK-24040401, TASK-21080401, TASK-21090401, TASK-21110401, TASK-21120401, TASK-25010401, TASK-25020401, TASK-82010401]

### Stage 부하 Script
이름 : TASK-82050201
상태 : TODO
목표 : 
    - `load.py`의 `stage_load` Profile(72시간, 낮은 강도, 기본 `AI_PROVIDER=fake`)을 작성하고 `--dry-run`까지 확인한다. 실제 Stage 실행은 사용자 TASK-80020401에서 한다 (OQ-DEPLOY-010, OQ-TEST-014).
    - 기준 문서 : docs/test/test-strategy.md 8.1절, docs/deploy/stability-test.md
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. `stage_load` Profile `--dry-run`이 종료 코드 0이고 env.stage를 Agent가 읽지 않는다.
    2. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    3. 이 TASK에서 생성·수정한 Test를 모두 통과한다.
    4. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-82050201/에 저장한다.
의존 : [TASK-82050101]

## 테스트 배포확인 (82-06)

### 배포 후 대표 기능 확인 Script
이름 : TASK-82060101
상태 : TODO
목표 : 
    - `src/tests/smoke/deploy-smoke.sh`(S-01 ~ S-06, `--env`, `--version`, 종료 코드 0 = 통과), `deployed` Suite 구성, `ai-live` Suite(참조 사진 세트, 정확도는 기록만 — WA-79)를 작성한다. 첫 배포 TASK보다 먼저 수행한다 (verify.sh가 호출).
    - 기준 문서 : docs/deploy/verification.md 3절, docs/test/test-environment.md 5.3절
    - Test 코드 생성 및 테스트 시 .ai/templates/templates/app/TEST.md를 참조한다.
    - 결과(코드·문서·Log·report.md)에 Secret·실제 Host 주소·계정 ID·사용자 이름 경로를 남기지 않는다. env.stage·env.pub·*.local 내용은 결과에 옮기지 않는다.
완료 조건 :
    1. sandbox에서 `deploy-smoke.sh --env env.sandbox`(또는 동등 대상)가 통과하고 `--help`·문법 검사가 통과한다.
    2. OQ-TEST-004 : `TEST_ACCOUNT_EMAIL`, `TEST_ACCOUNT2_EMAIL`(env.test), `TEST_ACCOUNT_PASSWORD`, `TEST_ACCOUNT2_PASSWORD`(env.test.local) Key와 설명을 env.example에 추가한다 (값은 사용자).
    3. OQ-DEPLOY-010, OQ-TEST-005 상태를 갱신한다.
    4. 실행 중 Runbook·Script·설계와 다른 점이 발견되면 이 TASK에서 해당 Runbook·Script·설계 문서를 함께 수정하고 report.md에 차이와 수정 내용을 기록한다.
    5. 이 TASK에서 생성·수정한 Test를 모두 통과한다.
    6. 작업 내용에 대해서 1 ~ 3 장 분량의 설계 문서를 TASKS/TASK-82060101/에 저장한다.
의존 : [TASK-82010101, TASK-23040401, TASK-25010401, TASK-82010401]
