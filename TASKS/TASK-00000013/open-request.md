# TASK-00000013 추가 질문 (테스트 설계)

테스트 방식을 설계하면서 새로 생긴 질문입니다. 답변 전에는 "상태"의 가정으로 설계했고, 다르게 답변하시면 해당 테스트 계획만 고칩니다.
질문 번호는 앞 TASK와 겹치지 않도록 Q-90부터 사용합니다.

상세 배경 : `docs/test/open-questions.md`

90. (Q-90) 메일 Link를 누르면 **App이 바로 열리는지(App Links / Universal Links)** 를 실제 기기에서 어디서 확인할까요?
    - 이 기능은 Android·iOS가 "공인 인증서가 있는 HTTPS 주소(Domain)"에서 연결 파일을 내려받아 확인해야 동작합니다. Test Host는 내부망 HTTP라 끝까지 확인할 수 없습니다.
    - 자동 테스트로는 Link 주소 해석, 연결 파일 형식, Emulator에서의 화면 이동까지만 확인합니다.
    - ① Pub 도메인이 준비된 뒤 사용자가 실제 기기로 Pub에서 확인 (조회만, 데이터 변경 없음)
    - ② Test Host에도 공인 Domain·인증서를 붙여 Test Host에서 확인 (설정 추가 필요)
    - ③ 출시 전 확인은 생략하고 자동 테스트 범위만 사용
    - 관련: OQ-TEST-007, docs/test/platform-hardware.md HW-AND-03·HW-IOS-03, TEST-SEC-038
    - 상태: ① 로 가정
답변 : 

91. (Q-91) 실제 기기 테스트에 쓸 **Android 폰**과 **iOS 15.8.6 iPhone**이 있으신가요?
    - 카메라 촬영, SNS 로그인(Google·Kakao·Apple), 기기 보안 저장, iPhone 사진 형식(HEIC) 변환은 실제 기기에서만 확인할 수 있습니다 (확인표 HW-AND-01 ~ 12, HW-IOS-01 ~ 12).
    - Android는 개발 PC Emulator로 자동 테스트를 하고, 실제 기기 확인은 사용자가 확인표대로 진행합니다 (USB로 연결하면 설치·Log 수집은 Agent가 돕습니다).
    - iOS는 사용자 Mac(WA-65)과 기기로 사용자가 진행합니다.
    - 선택지: ① 둘 다 있음 ② Android만 있음 ③ iPhone만 있음 ④ 없음 (Emulator·Simulator만 사용, 실제 기기 확인은 내부 테스트 배포 후 테스터가 수행)
    - 관련: OQ-TEST-008, docs/test/platform-hardware.md 1절
    - 상태: ① 로 가정
답변 : 

92. (Q-92) 실제 AI 인식 품질 확인에 쓸 **음식 사진 10장**을 준비해 주실 수 있나요? 그리고 정확도를 **합격 기준**으로 쓸까요?
    - 실제 AI 확인(`ai-live`)은 AI 설정·모델 변경 때만 Test Host에서 최대 20회 호출합니다. 이때 같은 사진 세트로 결과를 비교하면 모델 선택(Q-54)에 도움이 됩니다.
    - 사진 조건: 직접 찍은 음식 사진, 사람·위치·개인정보가 보이지 않을 것, 사진마다 음식 이름과 대략의 양을 메모로 알려 주시면 됩니다.
    - 정확도 기준 선택지: ① 기록만 함 (Schema 오류·응답 시간 15초 초과만 실패) ② 합격 기준 사용 (예: 음식 이름 일치 70% 이상, Calorie 오차 ±30% 이내)
    - 관련: OQ-TEST-005, docs/test/test-environment.md 5.3절
    - 상태: 사진은 사용자 제공, 정확도는 ① 기록만으로 가정
답변 : 
