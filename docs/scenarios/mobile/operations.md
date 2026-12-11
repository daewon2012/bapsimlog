# Mobile Scenario — OPS (Android / iOS 내부 테스트 배포)

- 작성 : TASK-00000003 (2026-12-12)
- 범위 : Server System 배포와 Mobile App 내부 테스트 배포까지. 정식 스토어 출시 절차는 사용자가 수행한다 (WA-10).

---

## SCN-MOBILE-OPS-001 Android / iOS 내부 테스트 빌드 배포

| 항목 | 내용 |
|---|---|
| Common Scenario | [SCN-COM-OPS-005](../common/operations.md#scn-com-ops-005-mobile-app-internal-test-distribution) Mobile App Internal Test Distribution |
| Related Use Case | UC-OPS-005 (A1 Android, A2 iOS) |
| Platform | Android (Google Play Console 내부 테스트 트랙), iOS (TestFlight) |
| Actors | Operator, 빌드 환경, App Distribution Platform, 내부 테스터 |
| Entry Point | Operator의 빌드·업로드 작업 |

**Platform Flow**

| 단계 | Android | iOS |
|---|---|---|
| 빌드 환경 | 개발 PC(Windows)에서 빌드 가능 | macOS·Xcode 환경 필요 (constraints.md 2절, 개발 환경 설계에서 확정) |
| 서명 | Android 업로드 Key로 서명 (Key는 문서·저장소에 남기지 않음) | Apple 배포 인증서·Provisioning Profile로 서명 |
| 연결 환경 | 빌드 설정으로 연결할 Server System 환경(Test Host / Pub Host) 지정 | 같음 |
| 업로드 | 내부 테스트 트랙에 App Bundle 업로드 | App Store Connect에 업로드 → TestFlight |
| 처리 | Play Console 처리 후 내부 테스터 설치 가능 | 빌드 처리 후 내부 테스터 설치 가능. 외부 테스터 배포는 Beta 심사 필요 (TBD) |
| 버전 규칙 | 빌드 번호(versionCode)는 매번 증가 | 빌드 번호는 같은 버전 안에서 매번 증가 |
| 테스터 설치 | Play 스토어 내부 테스트 Link | TestFlight 앱 |

**Platform Validation** : 연결 환경과 Server System 버전 호환을 업로드 전에 확인한다 (Common 2번).

**Platform Result** : 플랫폼별로 내부 테스터가 새 빌드를 설치할 수 있다. 한 플랫폼의 실패는 다른 플랫폼 결과에 영향을 주지 않는다.

**Platform Constraints** : iOS Privacy 설명(카메라·사진 사용 목적)과 App 개인정보 항목 신고가 없으면 처리·심사에서 거절될 수 있다 (TBD, TASK-00000006).

**Failure Scenario References** : [SCN-ERR-OPS-011](../error/operations.md), [SCN-ERR-SYSTEM-004](../error/system.md)
