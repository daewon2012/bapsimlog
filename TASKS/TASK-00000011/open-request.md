# TASK-00000011 추가 질문 (배포 설계)

배포 절차와 Script를 설계하면서 새로 생긴 질문입니다. 답변 전에는 "상태"의 가정으로 설계했고, 다르게 답변하시면 해당 문서·Script만 고칩니다.
질문 번호는 동시에 진행 중인 TASK-00000010(데이터베이스 설계)과 겹치지 않도록 Q-70부터 사용합니다.

상세 배경 : `docs/deploy/open-questions.md`

70. (Q-70) 운영 서버(Pub Host)에 SSH로 접속하는 **개발 PC의 인터넷 주소(출처 IP)가 고정**되어 있습니까?
    - 고정이면 방화벽에서 그 주소만 SSH를 허용합니다 (가장 안전).
    - 고정이 아니면(집·카페 등 이동) SSH Key 로그인만 허용하고, 접속 시도 횟수 제한(fail2ban)을 추가로 설치합니다.
    - 선택지: ① 고정 IP 있음 ② 고정 IP 없음 ③ VPN·Bastion 등 다른 방식 사용 (방식을 적어 주세요)
    - 관련: OQ-DEPLOY-001, OQ-SECARCH-001, first-time-setup.md Step 9
    - 상태: ① 고정 IP 있음으로 가정
답변 : 

71. (Q-71) 배포 패키지에 넣을 **LICENSE / NOTICE 파일**이 필요합니까?
    - 밥심로그는 비공개 앱이라 LICENSE 파일이 없어도 동작에는 문제가 없습니다. 다만 사용한 오픈소스(Caddy, PostgreSQL, Python Library 등)의 License 고지(NOTICE)를 함께 보관하는 것이 일반적입니다.
    - 선택지: ① 둘 다 필요 없음 (지금처럼 없으면 경고만) ② NOTICE(오픈소스 고지)만 자동 생성 TASK 추가 ③ LICENSE 문구를 직접 주겠다
    - 관련: OQ-DEPLOY-006, artifacts.md 2절
    - 상태: ① 필요 없음으로 가정
답변 : 

72. (Q-72) 배포 테스트 서버(Test Host)와 Stage Host에 **SSH Key 로그인**을 설정해도 됩니까? 최초 준비 때 **sudo**(관리자 권한)를 쓸 수 있습니까?
    - 배포 Script는 자동 실행을 위해 비밀번호 입력 없이 SSH Key로만 접속합니다. `Tools/setup-ssh/make-ssh.ps1`이 Key를 등록합니다.
    - 최초 준비에서 한 번만 sudo가 필요합니다 : 배포 계정을 docker 그룹에 추가, `/opt/bapsimlog` 생성, 데이터 폴더 소유자 지정, 방화벽(ufw) 설정.
    - 선택지: ① 둘 다 가능 ② Key 로그인 불가 (비밀번호만 가능) ③ sudo 불가 (관리자에게 요청해야 함)
    - 관련: OQ-DEPLOY-008, environment.md 5절, first-time-setup.md Step 1·4·5·9
    - 상태: ① 둘 다 가능으로 가정
답변 : 

73. (Q-73) 패키지를 만들 때 **Docker Image 보안 취약점 검사 도구(Trivy)** 를 개발 PC에 설치해도 됩니까?
    - 보안 설계(CTRL-SUPPLY-001)는 배포 전에 Image의 심각한 취약점을 검사하도록 정했습니다. Trivy는 무료 오픈소스 도구입니다. 같은 이유로 Script 검사 도구(ShellCheck)도 함께 설치합니다.
    - 도구가 없으면 `build-package.ps1`이 패키지를 만들지 않고 멈춥니다.
    - 선택지: ① 설치 동의 (개발 환경 TASK에서 설치) ② 다른 도구 사용 (이름을 적어 주세요) ③ 검사 없이 진행 (위험 수용 — 비권장)
    - 관련: OQ-DEPLOY-003, OQ-SECARCH-004, supply-chain-controls.md 1절
    - 상태: ① 설치 동의로 가정
답변 : 
