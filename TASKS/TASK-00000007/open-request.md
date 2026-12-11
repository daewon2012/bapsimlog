# TASK-00000007 추가 질문 (시스템 Architecture 설계)

Architecture를 정하면서 새로 생긴 질문입니다. 답변 전에는 각 항목의 "상태" 기준으로 설계했고, 다르게 답변하시면 설정값과 해당 ADR만 바꿉니다 (구조는 바뀌지 않음).

상세 배경 : `docs/architecture/open-questions.md`

53. (Q-53) Test·Stage·Pub 서버의 **CPU 종류**는 무엇입니까? (`src/env.test`, `src/env.pub`의 `IMAGE_PLATFORM` 값이 비어 있습니다)
    - 선택지: ① 일반 Intel/AMD 64bit (`linux/amd64`) ② ARM 64bit (`linux/arm64`)
    - 관련: ADR-014, OQ-ARCH-001
    - 상태: ① 가정
답변 : 

54. (Q-54) 사진에서 음식·칼로리를 인식할 **AI 서비스와 모델**을 무엇으로 정합니까?
    - 선택지: ① Anthropic `claude-opus-5-5` (정확도 우선, 100만 Token당 입력 $4 / 출력 $20) ② Anthropic `claude-sonnet-5-5` (약 절반 비용, $2 / $10) ③ Anthropic `claude-haiku-5-5` (최저 비용·가장 빠름, $0.10 / $0.50) ④ 다른 제공자 (OpenAI, Google 등)
    - 이유: 서버 설정값(`AI_PROVIDER`, `AI_MODEL`)만 바꾸면 교체되도록 설계했습니다. 출시 전 사진 몇십 장으로 정확도·비용을 비교해 고르는 것을 권장합니다. 선택한 제공자가 API 입력을 학습에 쓰지 않는 조건인지(WA-54)와 개인정보 처리 방침의 국외 이전 고지도 함께 확인이 필요합니다.
    - 관련: ADR-010, OQ-ARCH-002, OQ-SEC-004, WA-38
    - 상태: ① 기본값 적용
답변 : 

55. (Q-55) 인증·비밀번호 재설정 메일을 보낼 **메일 발송 서비스**는 무엇을 씁니까?
    - 선택지: ① 국내 Cloud 메일 발송 서비스 ② 해외 Transactional 메일 서비스 ③ 기존 메일 계정의 SMTP (발송량 제한·스팸 분류 위험)
    - 이유: 서버는 표준 SMTP로 보내므로 어느 서비스든 설정값만 바꾸면 됩니다. 발송 도메인(WA-56)에 SPF·DKIM·DMARC 설정이 필요하고, 개인정보 처리 방침에 위탁 업체로 적어야 합니다.
    - 관련: ADR-012, OQ-ARCH-003, SEC-AUTHN-020
    - 상태: 미정 (개발·테스트는 sandbox의 Mailpit으로 진행)
답변 : 
