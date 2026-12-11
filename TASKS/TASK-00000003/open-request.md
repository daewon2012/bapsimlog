# TASK-00000003 추가 질문 (Scenario 정의)

Scenario 정의 중 새로 생긴 질문입니다. 답변 전까지 각 Scenario에는 TBD 또는 아래 "잠정 처리"로 작성했습니다. 기존 질문(Q-07, Q-16 ~ Q-22 등)은 `PLAN/reference/decisions.md`의 WA로 계속 진행합니다.

23. (Q-23) 식사 기록 저장 전(인식 결과를 확인·수정하는 중)에 App이 종료되거나 OS가 App을 종료하면, 다시 열었을 때 그 결과를 **복원**해야 합니까, **버려도** 됩니까?
    - 잠정 처리: 버린다 (WA-05 Offline 저장 없음). 관련: SCN-MOBILE-MEAL-003, SCN-ERR-MEAL-012
    - 상태: 작업 가정 WA-24로 처리됨 (`PLAN/reference/decisions.md`), 답변 대기
답변 : 

24. (Q-24) 하루 인식 횟수 제한(기본 30회, WA-14)에 **어떤 요청을 포함**합니까? ① 음식을 찾지 못한 요청 ② AI 서비스 오류로 실패한 요청 ③ 텍스트 입력(Manual Entry) 추정 ④ 인식 결과의 음식 종류 수정 시 재계산
    - 잠정 처리: ①③④ 포함 여부 TBD, ② 실패 요청은 제외를 제안. 관련: SCN-BACKEND-MEAL-001, SCN-ERR-MEAL-001 ~ 003
    - 상태: 작업 가정 WA-25로 처리됨 (`PLAN/reference/decisions.md`), 답변 대기
답변 : 

25. (Q-25) Email 인증·비밀번호 재설정 메일의 Link를 **밥심로그 App이 설치되지 않은 기기**(예: PC 메일)에서 열면 어떻게 처리합니까? (Web Client는 범위 밖)
    - 선택지: ① Link 대신 App에 입력하는 인증 코드 방식 ② 결과만 보여 주는 최소 Web 페이지(재설정 입력 포함) 제공 ③ "휴대폰에서 열어 주세요" 안내만
    - 관련: SCN-MOBILE-AUTH-002, SCN-COM-AUTH-002·004
    - 상태: 작업 가정 WA-26로 처리됨 (`PLAN/reference/decisions.md`), 답변 대기
답변 : 

26. (Q-26) **Android**에서도 Apple 로그인을 제공합니까? (iOS는 제공, WA-02)
    - 관련: SCN-MOBILE-AUTH-001
    - 상태: 작업 가정 WA-27로 처리됨 (`PLAN/reference/decisions.md`), 답변 대기
답변 : 

27. (Q-27) 같은 Account로 **여러 기기에서 동시에 로그인**하는 것을 허용합니까? (허용하면 기기 간 수정 충돌·현황 갱신 처리가 필요)
    - 잠정 처리: 허용하는 것으로 보고 충돌 처리(SCN-ERR-MEAL-009, SCN-ERR-INTAKE-001)를 작성
    - 상태: 작업 가정 WA-28로 처리됨 (`PLAN/reference/decisions.md`), 답변 대기
답변 : 

28. (Q-28) 앨범에서 사진을 골라 기록할 때 식사 일시의 **기본값**은 사진을 찍은 시각입니까, 기록(등록)하는 시각입니까? (WA-21은 "촬영·등록 시각"으로만 정의, User는 변경 가능)
    - 관련: SCN-COM-MEAL-001 2a, SCN-MOBILE-MEAL-002
    - 상태: 작업 가정 WA-29로 처리됨 (`PLAN/reference/decisions.md`), 답변 대기
답변 : 

29. (Q-29) 계정 삭제 중 일부 데이터 삭제가 실패하면 ① Account를 다시 사용할 수 있게 되돌립니까, ② 삭제 진행 중 상태로 두고 삭제가 끝날 때까지 재시도합니까?
    - 잠정 처리: ② (이미 삭제한 데이터는 복구 불가). 관련: SCN-COM-USER-002, SCN-ERR-USER-002
    - 상태: 작업 가정 WA-30로 처리됨 (`PLAN/reference/decisions.md`), 답변 대기
답변 : 
