# 배포 Checklist

- 작성 : TASK-00000011 (2026-12-12)
- 지침서 : deploy.md 12.2절
- 배포마다 복사해서 TASK report 또는 배포 기록에 체크 결과를 남긴다.

## 1. 배포 전

- [ ] 배포 대상 env 파일(`ENV_FILE`)을 정했고, `release.sh --dry-run` 출력의 `DEPLOY_ENV`·`DEPLOY_HOST`·`DEPLOY_DIR`이 의도한 환경이다
- [ ] Agent 작업이면 `ENV_FILE`이 `env.test`이다 (`env.stage`·`env.pub`는 사용자만)
- [ ] 회귀 테스트(`test:integration` 이상, `test:regression`) 통과 — `build-package.ps1`이 확인
- [ ] `env.pub`·`env.stage`이면 같은 패키지의 `env.test` 실제 설치 검증 통과 (`src/dist/<APP_VERSION>/verification-test.txt` 존재)
- [ ] 버전(`APP_VERSION`)을 정했고 기존 버전과 겹치지 않는다
- [ ] 변경 사항(Release Note)을 정리했다
- [ ] **이번 버전에 Database Migration이 필요한가?** 필요하면 운영 `runbook-schema-migration.md`를 이 환경에 먼저 수행했다 (운영 적용 전 Test Host에도 먼저)
- [ ] Migration이 직전 Release와 호환되지 않으면 Build 때 `-RollbackIncompatible`을 붙였고, Rollback 불가 시 대책(Fix Forward / Backup 복구)을 정했다
- [ ] 설정·Secret 변경이 있으면 `src/env.<환경>`·`.local`을 갱신했다 (Secret은 환경마다 다른 값)
- [ ] Host Disk 여유 공간 (`preflight.sh`가 `MIN_FREE_DISK_MB` 확인)
- [ ] (Pub, 서비스 중단 있음) 배포 시간을 공지했다 (예상 중단 1분 이내, 최대 5분)
- [ ] (App 동반 배포) Server 먼저, App 나중 순서를 지킨다 ([client-distribution.md](client-distribution.md) 5절)

## 2. 배포 중

- [ ] 각 Step의 예상 결과를 확인했다 ([release-runbook.md](release-runbook.md))
- [ ] 확인 지점에서 대상·버전(`<이전> → <APP_VERSION>`)을 확인하고 승인했다
- [ ] `env.pub`·`env.stage`는 환경 이름을 직접 입력했다 (또는 `--yes --confirm-env <이름>`)
- [ ] 오류가 나면 종료 코드와 메시지로 [troubleshooting.md](troubleshooting.md)를 확인했다

## 3. 배포 후

- [ ] [verification.md](verification.md) 전 항목 통과 (V-01 ~ V-09, Pub은 조회 위주)
- [ ] `env.test`이면 `verify.sh --record`로 Verification Record를 남겼다
- [ ] `status.sh --history`에 `SUCCEEDED` 기록이 있다
- [ ] 운영 담당(사용자)에게 환경·버전·결과·다음 단계를 공유했다
- [ ] 다음 릴리즈 단계(`env.test` → `env.pub` → 필요 시 `env.stage`)를 진행하거나 요청했다
