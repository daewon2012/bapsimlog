# 보안 Architecture 다이어그램

- 작성 : TASK-00000009 (2026-12-12)
- 지침서 16절의 Top-down 순서. Application·저장소·외부 시스템 이름은 [docs/architecture/diagrams/](../../diagrams/README.md)와 같다. 2번의 Zone 이름·배치는 `07-security-boundary.mmd`와 같다 (Zone 구성 변경 없음).
- Secret 값, 실제 IP·Host 주소, 계정 이름은 넣지 않는다.

| 순서 | 파일 | 설명 | 관련 문서 |
|---|---|---|---|
| 1 | [01-security-context.mmd](01-security-context.mmd) | 위협 주체, 최상위 Trust Boundary, 진입점 | [threat-analysis.md](../threat-analysis.md) |
| 2 | [02-security-zones.mmd](02-security-zones.mmd) | Zone별 경계 통제, 게시 Port, CTRL | [zone-design.md](../zone-design.md) |
| 3 | [03-data-flow.mmd](03-data-flow.mmd) | 데이터 흐름(DF), 자산 등급, 통과 경계 | [data-flow.md](../data-flow.md) |
| 4 | [04-identity-access.mmd](04-identity-access.mmd) | 인증·인가 검사 위치 FD → IA → ABR → Repository, Operator 경로 | [identity-access-design.md](../identity-access-design.md) |
| 5 | [05-sequence-authn-user-sns.mmd](05-sequence-authn-user-sns.mmd) | User SNS 로그인·가입 (ID Token 검증, Ticket) | [identity-access-design.md](../identity-access-design.md) |
| 5 | [05-sequence-authn-user-email.mmd](05-sequence-authn-user-email.mmd) | User Email 로그인 (실패 제한, Argon2id, 존재 비노출) | [identity-access-design.md](../identity-access-design.md) |
| 5 | [05-sequence-authn-session-refresh.mmd](05-sequence-authn-session-refresh.mmd) | Login Session 갱신 Rotation·재사용 감지·폐기 | [identity-access-design.md](../identity-access-design.md) |
| 5 | [05-sequence-authn-operator.mmd](05-sequence-authn-operator.mmd) | Operator SSH 관리 접근과 운영 명령 | [identity-access-design.md](../identity-access-design.md) |
| 6 | [06-sequence-authz-meal-record.mmd](06-sequence-authz-meal-record.mmd) | Meal Record·Meal Photo 소유 확인 (THR-011 IDOR) | [identity-access-design.md](../identity-access-design.md) |
| 6 | [06-sequence-authz-food-recognition.mmd](06-sequence-authz-food-recognition.mmd) | Food Recognition 한도 예약·멱등 (THR-013, 043) | [identity-access-design.md](../identity-access-design.md) |
| 6 | [06-sequence-authz-account-deletion.mmd](06-sequence-authz-account-deletion.mmd) | 재인증 → Account Deletion → 파기·SNS 연결 해제 (THR-035, 036, 045) | [data-protection-design.md](../data-protection-design.md) |
| 7 | [07-data-protection.mmd](07-data-protection.mmd) | 전송·저장 보호 구간, Key·Secret 위치, Backup 암호화 | [data-protection-design.md](../data-protection-design.md) |
| 8 | [08-monitoring.mmd](08-monitoring.mmd) | Audit·Log 흐름, MON 탐지, 경보, 대응 | [monitoring-design.md](../monitoring-design.md) |
| 9 | [09-supply-chain.mmd](09-supply-chain.mmd) | 의존성 → 빌드 → Package → 배포, App 빌드 | [supply-chain-controls.md](../supply-chain-controls.md) |
