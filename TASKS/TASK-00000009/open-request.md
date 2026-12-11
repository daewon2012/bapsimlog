# TASK-00000009 추가 질문 (보안 Architecture 설계)

보안 통제를 설계하면서 새로 생긴 질문입니다. 답변 전에는 "상태" 기준으로 설계했고, 다르게 답변하시면 해당 통제(CTRL)만 고칩니다.

상세 배경 : `docs/architecture/security/open-questions.md` (OQ-SECARCH-008), `docs/architecture/security/threat-analysis.md` 4절

61. (Q-61) 다음 **남는 보안 위험**을 이번 출시 범위에서 받아들입니까?
    - ① 다른 서비스에서 유출된 같은 비밀번호로 로그인하는 경우 : 2단계 인증(MFA) 없이 실패 횟수 제한·흔한 비밀번호 거부·급증 경보로만 줄입니다.
    - ② 여러 Account를 만들어 AI 음식 인식을 많이 쓰는 경우 : 정품 App 확인(Play Integrity·App Attest) 없이 Account별 하루 한도 + 서비스 전체 하루 AI 상한으로만 막습니다. 상한 도달이 최근 7일 중 3일이면 도입을 다시 검토합니다.
    - ③ 대량 요청 : 입구(edge)에서 막지 않고 Server(api) 안에서 요청 수를 제한합니다.
    - ④ 운영 Server Disk 암호화를 할 수 없는 경우 : Server를 통째로 가져가면 Database 내용이 보일 수 있습니다 (비밀번호·로그인 값은 Hash라 안전).
    - 선택지: ① 모두 수용 ② 일부 수용 (수용하지 않는 번호를 적어 주세요 → 해당 기능 추가 설계·비용 발생)
    - 관련: OQ-SECARCH-008, OQ-SECARCH-002, THR-001, 013, 028, 024, SEC-AUTHN-016, SEC-DEVICE-006
    - 상태: ① 모두 수용 가정
답변 : 
