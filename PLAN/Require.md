# 프로젝트
- 이름 : SnapCaroie
- 용도 : 
    - 식사 때마다 음식 사진을 찍어서 하루의 식사량을 Caroie로 관리한다.
    - 앱을 분석한 결과에 따라서 여러가지 Style의 앱을 개발한다.
        - 여러가지 상의한 concept을 섞어서 개발하지 않고 하나의 style을 앱 전체에 일관되게 적용한다.
        - 2가지 이상의 style이 분석되었다면 style을 섞지 않고 2가지 앱을 개발한다.

# 목표
- AI로 사진을 인식해서 자동으로 calorie를 자동 계산한다.
- 사용자가 한달 동안 자신의 식생활 습관을 확인한다.
- Flutter 를 최대한 활용한다.
- 시스템은 Docker를 사용한다.
- Deploy는 Docker compose를 사용한다.
- Google Play와 Apple AppStore 결제를 기본제공한다.

# 개발 시스템
- Flutter 3.32.0
- Android
    - Android 16, API 36
- iOS
    - 15.8.6

# UI Info
- 기존 앱을 분석한 결과를 기준으로 디자인한다.
- 실제 UI의 이미지 디자인은 추가 작업한다.

# Database Info
- Postgres 사용

# Login 화면
- 여러가지 SNS와 email 시스템으로 로그인 한다.

# depoly 방식
- 개발 서버에서 Docker 이미지 빌드
- ssh로 스크립트를 실행해서 배포한다.
  - scp로 docker 이미지 복사
  - docker compose로 container 생성 및 시작
