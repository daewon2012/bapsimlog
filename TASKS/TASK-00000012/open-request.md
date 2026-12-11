# TASK-00000012 추가 질문 (운영 설계)

운영 절차와 Script를 설계하면서 새로 생긴 질문입니다. 답변 전에는 "상태"의 가정으로 설계했고, 다르게 답변하시면 해당 설정·문서만 고칩니다.
질문 번호는 앞 TASK와 겹치지 않도록 Q-80부터 사용합니다.

상세 배경 : `docs/operation/open-questions.md`

80. (Q-80) 음식 사진(Meal Photo)도 **매일 Backup**에 포함할까요?
    - 지금 요구사항은 Database Backup(하루 1회, 14일 보관)만 정하고, 사진 Backup은 정하지 않았습니다 (NFR-BACKUP-002).
    - 포함하면 서버가 고장 나도 사진까지 복구됩니다. 대신 Backup 저장 공간이 사진 용량의 약 3배 더 필요합니다 (7일마다 전체 + 매일 바뀐 사진만, 14일 보관, 암호화).
    - 제외하면 복구 후 사진이 없는 식사 기록이 생길 수 있고, App은 "사진 없음"으로 표시합니다. 칼로리 등 기록 값은 Database에 있어 그대로 복구됩니다.
    - 선택지: ① 포함 ② 제외 (Database만)
    - 관련: OQ-OPS-001, OQ-OPS-020(Disk 크기), docs/operation/backup-restore.md 1절, capacity.md 4절
    - 상태: ① 포함으로 가정 (`OPS_BACKUP_PHOTOS=yes`)
답변 : 

81. (Q-81) 서비스가 **밖에서 접속되는지(가용성)** 어떤 방법으로 확인할까요?
    - 서버 안의 감시는 서버 자체가 멈추면 경보를 보낼 수 없어, 서버 밖에서 5분마다 `https://<도메인>/health`와 인증서 만료일을 확인해야 합니다 (MON-17, MON-12). 월 가용성 99% 측정에도 씁니다.
    - ① 외부 무료 Uptime 확인 서비스 사용 (예: UptimeRobot, Better Stack 등 — 가입·주소 등록은 사용자가 직접, Secret 없음). 개발 PC가 꺼져 있어도 확인됩니다.
    - ② 개발 PC Windows 작업 스케줄러로 `external-check.sh --record`를 5분마다 실행. 추가 가입이 없지만 PC가 꺼진 시간은 확인·측정이 빠집니다.
    - 선택지: ① 외부 Uptime 서비스 ② 개발 PC 작업 스케줄러 ③ 둘 다
    - 관련: OQ-OPS-009, docs/operation/monitoring.md 5절
    - 상태: 답변 전에는 ② 개발 PC 방식으로 문서화 (① 권장)
답변 : 
