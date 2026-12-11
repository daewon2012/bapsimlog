# 밥심로그 Architecture Open Questions

- 작성 : TASK-00000007 (2026-12-12)
- 지침서 : `.ai/templates/templates/app/docs/architecture.md` 18절
- 사용자에게 묻는 질문은 `TASKS/TASK-00000007/open-request.md`(Q-53 ~ Q-55)에 '답변 : ' 칸과 함께 있다. 답변 전에는 아래 "현재 기준"으로 설계했다.

## 요약

| OQ | 질문 | 결정 주체 | 사용자 질문 | 현재 기준 | Status |
|---|---|---|---|---|---|
| OQ-ARCH-001 | Host CPU Architecture | 사용자 | Q-53 | linux/amd64 | Open |
| OQ-ARCH-002 | AI 제공자·모델 확정 | 사용자 | Q-54 | Anthropic, `claude-opus-5-5` (설정값) | Open |
| OQ-ARCH-003 | 메일 발송 서비스 제공자 | 사용자 | Q-55 | SMTP 표준, 제공자 미정 | Open |
| OQ-ARCH-004 | Meal Photo Backup 포함 여부 | 운영 설계 (TASK-00000012) | 기존 NFR-BACKUP-002 | 미정 | Open |
| OQ-ARCH-005 | Pub Host Disk 암호화 가능 여부 | 배포 설계 (TASK-00000011) | 기존 OQ-SEC-006 | 불가 시 위험 수용 (RISK-SEC-007) | Open |
| OQ-ARCH-006 | App 무결성 확인 도입 시점 | Architecture | - (OQ-SEC-008) | 초기 미도입 | Closed |

---

## OQ-ARCH-001

### Question
Test·Stage·Pub Host의 CPU Architecture는 무엇입니까? (`src/env.test`·`env.pub`의 `IMAGE_PLATFORM` 값이 비어 있음)

### Options
① linux/amd64 (일반 x86_64 Server) ② linux/arm64 (ARM Server)

### Impact
backend Image Cross Build 대상, `caddy`·`postgres` Image Platform, Release Package 이름. env.test와 env.pub는 같아야 한다 (deploy.md 6.1절).

### Status
Open (linux/amd64 가정)

답변 :

## OQ-ARCH-002

### Question
AI Food Recognition Service 제공자와 모델을 무엇으로 확정합니까?

### Options
① Anthropic `claude-opus-5-5` (기본값, 정확도 우선) ② Anthropic `claude-sonnet-5-5` (비용 약 1/2) ③ Anthropic `claude-haiku-5-5` (비용 최저, 지연 최소) ④ 다른 제공자 (OpenAI, Google 등 — Gateway 추가)

### Impact
AI 비용(BC-04, WA-38), 응답 시간(QA-001), 처리위탁·국외 이전 고지 대상(SEC-PRIV-004, WA-54). 구조는 바뀌지 않으며(ADR-010) 설정값 `AI_PROVIDER`, `AI_MODEL`만 바뀐다. 소량 검증 사진으로 정확도·비용을 비교한 뒤 정하는 것을 권장한다.

### Status
Open (① 적용, 설정값으로 변경 가능)

답변 :

## OQ-ARCH-003

### Question
인증·비밀번호 재설정 메일을 보낼 메일 발송 서비스(SMTP 제공)는 무엇을 씁니까?

### Options
① 국내 Cloud 메일 발송 서비스 ② 해외 Transactional 메일 서비스 ③ 이미 쓰고 있는 메일 계정의 SMTP (발송량 제한·Spam 위험)

### Impact
처리위탁 고지, 발송 Domain DNS(SPF·DKIM·DMARC) 설정, `SMTP_*` 설정값. 구조는 SMTP 표준이라 바뀌지 않는다 (ADR-012).

### Status
Open

답변 :

## OQ-ARCH-004

### Question
Meal Photo 파일을 Database와 함께 Backup합니까? (용량이 크고 개인 식생활 정보 — 기존 NFR-BACKUP-002 TBD)

### Options
① Database와 같은 주기·보관 기간으로 암호화 Backup ② Backup하지 않음 (Host 장애 시 사진 유실 허용, Meal Record 값은 보존)

### Impact
Backup 용량·시간, 복구 후 사진 누락 처리. 운영 설계(TASK-00000012)에서 사용자 확인과 함께 결정한다.

### Status
Open (TASK-00000012)

답변 :

## OQ-ARCH-005

### Question
Pub Host에서 Database·Meal Photo Volume Disk 암호화가 가능한가? (SEC-DATA-003 ②)

### Options
① Host Disk 암호화 사용 ② 불가 → 위험 수용 기록

### Impact
Host 준비 절차. Pub Host 정보(WA-17, WA-56) 확인 후 배포 설계에서 결정.

### Status
Open (TASK-00000011)

답변 :

## OQ-ARCH-006

### Question
App 무결성 확인(Play Integrity, App Attest)을 언제 도입하는가? (OQ-SEC-008)

### Options
① 초기 도입 ② 남용 징후 발생 시 도입

### Impact
AI 비용 남용 방지 강도, App·Server 구현량.

### Status
Closed — ② 채택. Recognition Limit(WA-14)·Daily AI Call Cap(WA-38)·Rate Limit을 1차 통제로 두고, Cap 도달이 반복되면 새 ADR로 도입한다 (security-overview.md 5절).

답변 :
