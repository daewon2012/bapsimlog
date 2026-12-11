# TASK-00000015 추가 질문

## Q-110. 첫 Release Package Build에서 env.pub 사용

AGENTS.md는 "패키지는 Release마다 `build-package.ps1 -Release $release -Env env.test,env.pub`로 한 번 만든다"와 "Agent는 env.stage, env.pub를 사용하지 않는다"를 함께 정하고 있습니다. TASK-80010101(첫 Release Package Build)에서 어떻게 할까요?

- ① Agent가 `-Env env.test,env.pub`로 Build한다. env.pub는 Secret이 없는 설정 파일이며 Build Script가 읽기만 하고 Agent는 env.pub로 접속·배포하지 않는다. (권장 — Test에서 검증한 같은 패키지를 Pub에 쓸 수 있음)
- ② Agent는 `-Env env.test`로만 Build하고, Pub 릴리즈 때 사용자가 `-Env env.test,env.pub`로 다시 Build한다. (Pub 패키지가 Test 검증본과 달라짐)
- ③ 첫 Build부터 사용자가 직접 실행한다.

답이 없으면 ①로 진행하고, env.pub 값이 비어 Build가 거부되면 `-Env env.test`로 Build한 뒤 report.md에 기록합니다.

답변 : 

## Q-111. Test Host에서 sudo가 필요한 단계의 수행 주체

TASK-80020101(최초 준비 Step 4 배포 계정·`DEPLOY_DIR`, Step 9 방화벽), TASK-81030101(Host age 설치), TASK-81010101(Host 재부팅)은 Test Host에서 sudo가 필요합니다. WA-72는 배포 계정이 필요한 sudo 권한을 가진다고 정했고, WA-81은 개발 PC 관리자 작업만 사용자로 정했습니다.

- ① Agent가 단계마다 명령을 보여 주고 사용자 확인을 받은 뒤 배포 계정의 sudo로 실행한다. (권장)
- ② sudo 단계는 사용자가 직접 실행하고 결과만 회신한다.

답이 없으면 ①로 진행합니다.

답변 : 
