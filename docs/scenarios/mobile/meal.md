# Mobile Scenario — MEAL (Android / iOS)

- 작성 : TASK-00000003 (2026-12-12)
- Platform : Mobile = S1 App (Android, iOS). Android·iOS는 같은 업무 흐름을 제공하고 차이만 기록한다 (CR-07).
- S1 Camera-first Minimal : 식사 기록(촬영)이 홈의 핵심 동작이다 (D-02, overview.md 2.1).

---

## SCN-MOBILE-MEAL-001 카메라로 Meal Photo 촬영

| 항목 | 내용 |
|---|---|
| Common Scenario | [SCN-COM-MEAL-001](../common/meal.md#scn-com-meal-001-meal-photo로-식사-기록) 1~4번 |
| Related Use Case | UC-MEAL-001 (Main Flow 2~5, A7, A8, E1) |
| Platform | Mobile (Android, iOS) |
| Actors | User, OS 권한 관리, 카메라, S1 App |
| Entry Point | 홈의 식사 기록(촬영) 동작 |
| Platform Preconditions | 기기에 카메라가 있다. 로그인 상태. |

**Platform Flow**
1. User가 홈에서 식사 기록을 시작한다.
2. S1 App이 카메라 권한 상태를 확인한다.
3. 권한을 아직 요청한 적이 없으면 OS 권한 요청을 띄운다 (아래 표).
4. 권한이 있으면 카메라 미리보기를 연다.
5. User가 촬영하면 S1 App이 촬영본을 확인용으로 보여 준다. User는 다시 촬영하거나 사용을 확정한다 (다시 촬영은 Recognition Limit에 포함하지 않음).
6. 확정한 사진을 업로드에 적합한 크기·형식으로 변환한다 (크기·형식 기준 TBD, 설계 단계).
7. S1 App이 Meal Photo를 Server System에 보내고 인식 진행 상태를 보여 준다 (Common 4번 이후).

**Platform 차이 — 카메라 권한**
| 구분 | Android | iOS |
|---|---|---|
| 요청 시점 | 처음 촬영을 시작할 때 Runtime 권한 요청 | 처음 촬영을 시작할 때 OS 권한 요청. 사용 목적 문구(Info.plist 카메라 사용 설명)가 반드시 필요 |
| 거부 후 재요청 | 1회 거부 후 다시 요청 가능. 두 번 거부하면 OS가 더 이상 묻지 않음 → 설정 앱 이동 안내 | 한 번 거부하면 다시 묻지 않음 → 설정 앱 이동 안내 |
| 일회성 허용 | "이번만 허용" 선택 시 다음 실행에서 다시 요청 | 해당 없음 (허용 / 거부) |
| 설정에서 권한 변경 | 권한을 끄면 App Process가 재시작될 수 있음 → 진행 중 기록은 사라짐 | 권한을 끄면 App이 종료될 수 있음 → 진행 중 기록은 사라짐 |

**Navigation**
- Android 시스템 뒤로 가기 / iOS 화면 닫기·Swipe Back: 촬영 확인 단계에서는 다시 촬영, 카메라 화면에서는 홈으로 돌아간다. 인식 결과 확인 단계의 이탈은 [SCN-MOBILE-MEAL-003](#scn-mobile-meal-003-식사-기록-중-background-전환이탈).

**Platform Validation** : 촬영본이 비어 있거나 변환에 실패하면 다시 촬영을 안내한다.

**Platform Result** : 확정한 Meal Photo가 Server System에 전송되고 Food Recognition이 시작된다.

**Platform Constraints**
- 사진 촬영 위치 정보(위치 메타데이터)는 업무에 필요하지 않으므로 전송 전 제거 여부를 보안 정책에서 정한다 (TASK-00000006).
- 카메라 권한이 없어도 Manual Entry([SCN-COM-MEAL-003](../common/meal.md#scn-com-meal-003-manual-entry로-식사-기록))와 앨범 선택([SCN-MOBILE-MEAL-002](#scn-mobile-meal-002-앨범에서-meal-photo-선택))은 사용할 수 있다.

**Failure Scenario References** : [SCN-ERR-AUTHZ-002](../error/authorization.md) 카메라 권한 거부, [SCN-ERR-MEAL-005](../error/meal.md) 형식·크기 거부, [SCN-ERR-NETWORK-003](../error/network.md) 업로드 중단

---

## SCN-MOBILE-MEAL-002 앨범에서 Meal Photo 선택

| 항목 | 내용 |
|---|---|
| Common Scenario | [SCN-COM-MEAL-001](../common/meal.md#scn-com-meal-001-meal-photo로-식사-기록) 2번 (기기 저장 사진 선택, WA-21) |
| Related Use Case | UC-MEAL-001 A1 |
| Platform | Mobile (Android, iOS) |
| Actors | User, OS 사진 선택기, S1 App |
| Entry Point | 식사 기록 시작 후 앨범 선택 |

**Platform Flow**
1. User가 앨범에서 선택을 요청한다.
2. S1 App이 OS 사진 선택기를 연다 (한 장 선택).
3. User가 사진을 선택한다. 취소하면 이전 단계로 돌아간다.
4. S1 App이 선택한 사진을 확인용으로 보여 주고 User가 확정한다.
5. 식사 일시 기본값을 정한다 — 사진의 촬영 일시(EXIF)가 있으면 그 값, 없으면 등록 시각 (WA-29). User는 식사 일시를 바꿀 수 있다 (WA-21).
6. Common 4번 이후와 같다.

**Platform 차이 — 사진 접근**
| 구분 | Android | iOS |
|---|---|---|
| 선택 방식 | OS Photo Picker 사용 시 사진 전체 접근 권한 없이 선택한 사진만 전달 | OS 사진 선택기(PHPicker) 사용 시 사진 라이브러리 권한 없이 선택한 사진만 전달 |
| 권한 요청 | Photo Picker 사용 시 불필요 (Picker를 쓰지 않는 구현이면 사진 읽기 권한 필요) | 선택기 사용 시 불필요. 라이브러리 직접 접근 구현이면 권한 요청과 "선택한 사진만 허용(제한된 접근)" 상태 처리 필요 |
| 사진 형식 | JPEG 등 | HEIC가 기본일 수 있음 → 업로드 가능한 형식으로 변환 |
| 클라우드 사진 | 기기에 원본이 없으면 다운로드 대기 | iCloud 사진이면 다운로드 대기 |

**Platform Validation** : 지원하지 않는 형식·크기는 변환하거나 거부한다 ([SCN-ERR-MEAL-005](../error/meal.md)).

**Platform Constraints** : 선택 방식(Picker 사용)은 Architecture 단계에서 확정한다. Picker를 쓰면 사진 권한 요청이 필요 없어 [SCN-ERR-AUTHZ-003](../error/authorization.md)은 직접 접근 구현에만 해당한다.

**Failure Scenario References** : [SCN-ERR-AUTHZ-003](../error/authorization.md), [SCN-ERR-MEAL-005](../error/meal.md), [SCN-ERR-NETWORK-003](../error/network.md)

---

## SCN-MOBILE-MEAL-003 식사 기록 중 Background 전환·이탈

| 항목 | 내용 |
|---|---|
| Common Scenario | [SCN-COM-MEAL-001](../common/meal.md#scn-com-meal-001-meal-photo로-식사-기록) 4~9번, [SCN-COM-MEAL-003](../common/meal.md#scn-com-meal-003-manual-entry로-식사-기록) |
| Related Use Case | UC-MEAL-001 A6 (저장 전 취소), E4 |
| Platform | Mobile (Android, iOS) |
| Actors | User, OS, S1 App, Server System |
| Entry Point | 업로드·인식 대기 중 또는 Recognition Result 확인 중 |

**Platform Flow**
1. 업로드·인식 대기 또는 결과 확인 중 User가 홈 버튼·앱 전환·전화 수신 등으로 S1 App을 Background로 보낸다.
2. 짧은 시간 안에 돌아오면 S1 App은 진행 중이던 상태를 그대로 보여 준다.
   - 대기 중이던 요청이 이미 끝났으면 결과를 보여 준다.
   - 요청이 중단되었으면 다시 시도를 안내한다 (같은 Meal Photo 재전송, [SCN-ERR-NETWORK-002](../error/network.md)).
3. OS가 S1 App을 종료한 뒤 다시 실행하면 저장 전 기록은 남아 있지 않다 (Offline 저장 없음, WA-05). 홈부터 다시 시작한다.
4. 결과 확인 중 뒤로 가기(Android 시스템 뒤로 가기 / iOS 닫기·Swipe Back)를 하면 기록 취소 여부를 확인하고, 취소하면 Meal Record를 만들지 않는다 ([SCN-ERR-MEAL-012](../error/meal.md)).

**Platform 차이**
| 구분 | Android | iOS |
|---|---|---|
| Background 중 Network 요청 | 짧은 시간 계속될 수 있으나 Process 종료 시 중단 | 수 초 후 Suspend되어 요청이 중단될 수 있음 (Background 작업 연장은 설계 단계 판단) |
| 시스템 뒤로 가기 | 하드웨어·제스처 뒤로 가기 있음 → 취소 확인 | 시스템 뒤로 가기 없음 → 화면 닫기·Swipe Back에 같은 확인 적용 |

**Platform Result** : Meal Record는 User가 저장을 요청해 Server System이 저장 완료를 응답한 경우에만 존재한다.

**Platform Constraints** : 저장하지 않은 Recognition Result는 App 종료 시 버리고 기기에 임시 저장하지 않는다 (WA-24). 이미 AI가 응답한 인식 요청은 Recognition Limit 사용 수에 남는다 (WA-25).

**Failure Scenario References** : [SCN-ERR-NETWORK-002](../error/network.md), [SCN-ERR-NETWORK-003](../error/network.md), [SCN-ERR-MEAL-007](../error/meal.md) (저장 요청 후 응답 전 종료), [SCN-ERR-MEAL-012](../error/meal.md)
