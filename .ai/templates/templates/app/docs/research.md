# Product Research & Competitive Analysis

## 작업 목적

제품 정의 단계(TASK-00000000, `{TEMPLATE}/docs/product.md`)에서 작성된 문서를 분석하여 **조사 범위와 조사 질문을 정하고**, 이미 시장에 출시된 유사 제품, 경쟁 제품, 대체 제품을 조사한다.

조사의 목적은 경쟁 제품을 그대로 복제하는 것이 아니다.

다음 사항을 파악하여 **Use Case, Scenario, 요구사항 정의의 근거 자료**로 사용하고, 제품 정의를 보완할 제안을 만든다.

* 시장에서 일반적으로 제공되는 기능
* 주요 경쟁 제품의 핵심 기능
* 제품별 기능 차이
* 사용자 유형과 사용 방식
* 업계에서 사실상 표준처럼 제공되는 기능
* 제품별 강점과 약점
* 차별화 가능한 영역
* 반드시 제공해야 할 가능성이 높은 기능
* 선택적으로 제공할 기능
* 현재 제품 범위에서 제외할 수 있는 기능
* 외부 시스템 또는 기술 의존성
* 가격 및 라이선스 구조
* 운영 방식
* 서비스 제공 형태

최종 결과는 Use Case(TASK-00000002), Scenario(TASK-00000003), 요구사항(TASK-00000004) 작성의 입력 자료로 사용한다.
제품 정의 문서는 이 단계에서 직접 수정하지 않고, 보완 제안을 `market-findings.md`에 기록한다. (26절)

---

# 0. 제품 정의 문서 분석

조사를 시작하기 전에 제품 정의 단계의 결과를 분석하여 조사의 **범위, 대상, 질문**을 정한다.

## 0.1 입력 문서

```text
PLAN/reference/
    product-definition.md     # Target User, Problem, Value Proposition, Core Capability
    scope.md                  # 포함 범위, 제외 범위, 제약
    (그 밖의 발췌 문서)
GLOSSARY.md                   # 공식 용어
PLAN/                         # 원본 문서 (부족한 내용 확인용)
```

## 0.2 분석 항목과 조사 반영

| 제품 정의 항목 | 조사에 반영하는 방식 |
|---|---|
| Target User | 조사 대상 제품 선정 기준 (같은 사용자를 대상으로 하는 제품) |
| Problem Statement | 경쟁 제품이 이 문제를 어떻게 해결하는지 조사 |
| Value Proposition | 차별화 후보 검증 (경쟁 제품이 이미 제공하는지) |
| Core Capability | 기능 조사·정규화의 기준 목록, Feature Matrix의 행 |
| Scope (포함) | 조사 범위. 범위 안의 기능을 우선 깊게 조사 |
| Scope (제외) | 조사하더라도 "제외 유지 / 재검토 제안"으로만 분류 |
| 제약 (Platform, 배포, 기술) | Platform, Deployment, Integration 비교 기준 |
| GLOSSARY 용어 | 기능 명칭 정규화 기준 (8절) |

## 0.3 조사 계획

`product-research.md`의 Research Objective와 Research Scope에 다음을 먼저 작성한다.

* 제품 정의에서 도출한 **조사 질문** 목록 (예: "Core Capability X를 경쟁 제품은 어떤 방식으로 제공하는가?")
* 조사 범위와 제외 범위 (scope.md 근거)
* 조사 대상 선정 기준 (Target User, Core Capability 근거)

제품 정의 문서에 없는 영역으로 조사 범위를 넓혀야 하면 이유를 기록하고 `market-findings.md`의 Open Questions에 남긴다.

---

# 1. 조사 원칙

제품 조사는 반드시 실제 공개 자료를 기반으로 수행한다.

가능하면 다음 순서로 신뢰도가 높은 자료를 사용한다.

1. 제품 공식 홈페이지
2. 공식 Documentation
3. 공식 Feature 문서
4. 공식 Pricing 문서
5. 공식 API Documentation
6. 공식 Release Note
7. 공식 GitHub Repository
8. 공식 Demo 또는 Tutorial
9. 신뢰할 수 있는 기술 문서
10. 전문 Review 및 비교 자료
11. 사용자 Community
12. 기타 공개 자료

검색 결과의 요약문만 보고 기능을 확정하지 않는다.

가능한 경우 원문을 확인한다.

---

# 2. 최신 정보 확인

현재 판매 또는 서비스되고 있는 제품을 조사할 때는 최신 정보를 확인한다.

특히 다음 항목은 현재 정보를 기준으로 조사한다.

* 제공 기능
* 지원 Platform
* 가격
* Subscription Plan
* API 제공 여부
* Integration
* 지원 OS
* 지원 Device
* Cloud / On-Premise 제공 여부
* 라이선스
* 서비스 종료 여부
* 제품 Edition
* 최근 추가 또는 삭제된 기능

오래된 Blog나 Review의 정보를 현재 기능으로 단정하지 않는다.

정보의 기준 날짜를 가능한 경우 기록한다.

예:

```text
Research Date:
2026-09-06

Information Verified:
2026-09-06 기준
```

---

# 3. 조사 대상 분류

조사 대상 제품을 다음과 같이 분류한다.

## Direct Competitor

만들려는 제품과 주요 목적과 사용자층이 거의 동일한 제품.

## Indirect Competitor

목적은 비슷하지만 사용자층, 제공 방식 또는 구현 방식이 다른 제품.

## Alternative Solution

동일한 문제를 다른 방식으로 해결하는 제품 또는 서비스.

## Reference Product

직접 경쟁 제품은 아니지만 특정 기능이나 UX, Architecture, 운영 방식 등을 참고할 가치가 있는 제품.

각 제품에 반드시 분류를 표시한다.

---

# 4. 조사 대상 선정

0.3절의 선정 기준(Target User, Core Capability)에 맞는 제품을 선정한다. 최소한 다음 범주에서 제품을 선정한다.

```text
Direct Competitors:
3~5개

Indirect Competitors:
2~3개

Alternative / Reference Products:
필요한 경우 1~3개
```

제품 수를 기계적으로 맞추기 위해 관련성이 낮은 제품을 포함하지 않는다.

시장에 제품이 적으면 실제 존재하는 관련 제품만 조사한다.

---

# 5. 제품 기본 정보 조사

각 제품에 대해 다음을 조사한다.

```text
Product Name:
Company:
Product Type:

Category:
Direct / Indirect / Alternative / Reference

Target Users:

Primary Use Case:

Deployment Type:
Cloud / SaaS / On-Premise / Hybrid / Device / Desktop

Supported Platforms:
Web / Mobile / Desktop / Device

Pricing Model:

License:

Official Website:

Documentation:

Research Date:
```

정보를 확인할 수 없는 경우:

```text
Unknown
```

또는:

```text
Not publicly available
```

로 작성한다.

추측하지 않는다.

---

# 6. 사용자 유형 조사

각 제품이 어떤 사용자를 대상으로 하는지 조사한다.

예:

```text
Administrator
Operator
Owner
Installer
End User
Developer
Partner
```

제품에서 실제 사용하는 역할 이름이 존재하면 해당 용어도 기록한다.

예:

```text
Product terminology:
Tenant Administrator
Customer User
Device Owner
```

단, 경쟁 제품의 용어를 우리 제품의 공식 용어로 바로 사용하지 않는다.

Glossary 작성 시 별도로 검토한다.

---

# 7. 기능 조사

제품의 기능을 기능 Domain 단위로 분류한다.

가능하면 단순 기능 나열보다 기능 Hierarchy를 만든다.

예:

```text
Device Management
    Device Registration
    Device Provisioning
    Device Group
    Device Monitoring
    Remote Control

Content Management
    Content Upload
    Content Library
    Playlist
    Content Distribution

Schedule Management
    Schedule Creation
    Recurring Schedule
    Priority Schedule

User Management
    User Registration
    Role
    Permission
```

제품마다 다른 이름을 사용하는 기능도 동일한 목적이면 공통 Capability 기준으로 정규화한다.

---

# 8. 기능 정규화

경쟁 제품의 마케팅 용어를 그대로 비교하지 않는다.

예를 들어:

```text
Smart Playlist
Dynamic Playlist
Automated Playlist
Rule-Based Playlist
```

가 실제로 유사한 기능이라면 공통 Capability를 정의한다.

예:

```text
Normalized Capability:
Rule-Based Playlist
```

그리고 제품별 명칭을 별도로 기록한다.

```text
Product A:
Smart Playlist

Product B:
Dynamic Playlist
```

이를 통해 같은 기능을 다른 기능으로 잘못 비교하는 것을 방지한다.

---

# 9. Feature Matrix 작성

조사한 제품의 기능을 비교 Matrix로 작성한다.

예:

| Capability          | Product A | Product B | Product C | Product D |
| ------------------- | --------- | --------- | --------- | --------- |
| Device Registration | Yes       | Yes       | Yes       | Yes       |
| Remote Control      | Yes       | Yes       | Limited   | No        |
| Content Management  | Yes       | Yes       | Yes       | Yes       |
| Playlist            | Yes       | Yes       | Limited   | Yes       |
| Schedule            | Yes       | Yes       | Yes       | No        |
| Mobile App          | Yes       | No        | Yes       | Yes       |
| API                 | Yes       | Yes       | Limited   | Unknown   |

다음 상태를 사용한다.

```text
Yes
No
Limited
Optional
Paid
Unknown
```

가능하면 단순 Yes/No보다 기능의 범위를 함께 조사한다.

---

# 10. 기능 상세 비교

중요 기능은 단순 제공 여부뿐만 아니라 동작 방식도 비교한다.

예:

```text
Capability:
Device Registration

Product A:
- QR Registration
- Serial Number Registration
- Bulk Registration

Product B:
- Activation Code
- Manual Registration

Product C:
- API Provisioning
```

특히 주요 기능은 다음 관점으로 비교한다.

* 사용자 시작 방식
* 처리 흐름
* 자동화 여부
* 대량 처리 가능 여부
* 권한 구조
* Web 지원 여부
* Mobile 지원 여부
* API 지원 여부
* 외부 연동 가능 여부
* 제한사항

---

# 11. 공통 기능 식별

조사한 여러 제품에서 반복적으로 제공되는 기능을 식별한다.

다음 기준으로 분류한다.

## Common Capability

대부분의 제품에서 제공하는 기능.

## Common Advanced Capability

주요 상위 제품에서 제공하는 고급 기능.

## Product-Specific Capability

특정 제품만 제공하는 기능.

## Emerging Capability

최근 제품에서 새롭게 등장하는 기능.

예:

```text
Common:
- Device Registration
- Content Upload
- Schedule Management

Advanced:
- Rule-Based Scheduling
- Device Group Management

Product-Specific:
- AI Content Generation

Emerging:
- AI-assisted Operations
```

---

# 12. Must / Should / Could 후보 도출

시장 조사 결과를 기반으로 제품 기능 후보를 다음과 같이 분류한다.

## Must Have Candidate

제품의 핵심 목적을 달성하기 위해 필요하며 대부분의 경쟁 제품에서도 제공하는 기능.

## Should Have Candidate

제품 경쟁력을 위해 제공하는 것이 유리한 기능.

## Could Have Candidate

차별화 또는 향후 확장을 위해 고려할 수 있는 기능.

## Not Planned Candidate

현재 제품의 목적이나 Scope와 맞지 않는 기능.

이 단계에서 최종 Requirement로 확정하지 않는다.

반드시 `Candidate`로 표현한다.

---

# 13. 경쟁 제품의 강점 분석

각 제품에서 특히 잘 구현된 부분을 식별한다.

예:

```text
Product A Strengths

- Device Provisioning 과정이 단순함
- 대량 Device 관리 기능이 강함
- API 제공 범위가 넓음
```

단순한 마케팅 문구를 강점으로 기록하지 않는다.

가능한 경우 실제 기능 또는 운영 방식에 근거한다.

---

# 14. 경쟁 제품의 약점 및 제한사항 분석

공식 자료나 신뢰할 수 있는 자료에서 확인 가능한 제한사항을 조사한다.

예:

```text
- Mobile 지원 없음
- 특정 기능은 Enterprise Plan에서만 제공
- Cloud에서만 사용 가능
- Device 수 제한 존재
```

사용자 Review를 이용하는 경우 사실과 의견을 구분한다.

예:

```text
Observed Limitation:
공식적으로 Mobile App 미지원

User Feedback:
일부 사용자들이 UI가 복잡하다고 평가함
```

사용자 의견을 객관적 사실처럼 작성하지 않는다.

---

# 15. 가격 및 Plan 분석

가격이 공개되어 있는 경우 다음을 조사한다.

```text
Free Plan:
Basic Plan:
Professional Plan:
Enterprise Plan:

Pricing Unit:
Per User / Per Device / Usage / Flat Fee

Free Trial:

Feature Restrictions:

Device Limit:

Storage Limit:

API Limit:
```

가격은 변경 가능성이 있으므로 반드시 조사 날짜를 기록한다.

가격이 공개되지 않은 경우:

```text
Contact Sales
```

또는:

```text
Pricing not publicly available
```

로 기록한다.

---

# 16. Deployment 및 운영 방식 비교

다음 항목을 가능한 범위에서 조사한다.

```text
SaaS
Cloud
On-Premise
Hybrid
Self-hosted
Desktop
Embedded Device
```

추가적으로 확인 가능한 경우 다음을 조사한다.

```text
Multi Tenant
Single Tenant
High Availability
Backup
Monitoring
Offline Support
Edge Support
```

Architecture를 추측하지 않는다.

공개적으로 확인되는 정보만 기록한다.

---

# 17. 외부 시스템 및 Integration 조사

각 제품에서 지원하는 주요 Integration을 조사한다.

예:

```text
REST API
Webhook
MQTT
OAuth
SSO
Cloud Storage
AWS
Azure
Google Cloud
Slack
Teams
Email
SMS
```

Integration 수 자체보다 우리 제품에 관련 있는 연동을 중심으로 분석한다.

---

# 18. API 및 확장성 조사

공식 API가 제공되는 경우 다음을 조사한다.

```text
API Availability:
Public / Partner / Enterprise / None

API Type:
REST / GraphQL / MQTT / WebSocket / SDK

Authentication:

Webhook:

SDK:

Rate Limit:
```

이 단계에서는 API Endpoint 전체를 조사할 필요는 없다.

제품 확장 가능성과 외부 시스템 연동 수준을 파악할 정도로 조사한다.

---

# 19. 사용 흐름 비교

핵심 Use Case에 대해서는 경쟁 제품의 사용자 흐름도 조사한다.

예:

```text
Device Registration

Product A
1. Login
2. Device menu
3. Add Device
4. QR Scan
5. Owner Assignment
6. Complete

Product B
1. Login
2. Activation Code
3. Device automatically registered
4. Complete
```

이 비교 결과는 이후 Use Case와 Scenario 작성 시 참고 자료로 사용한다.

경쟁 제품의 Flow를 그대로 우리 제품의 Use Case로 복사하지 않는다.

---

# 20. Feature Gap 분석

비교 결과를 바탕으로 기능 Gap을 분석한다.

다음 형태로 작성한다.

```text
Capability:
Bulk Device Registration

Market Observation:
주요 경쟁 제품 4개 중 3개가 제공.

Our Product:
현재 정의 없음.

Importance:
Medium

Recommendation:
Requirement 후보로 검토.

Reason:
Device 수가 증가할 경우 운영 효율에 영향을 줄 가능성이 높음.
```

`Recommendation`과 `Requirement`를 구분한다.

조사 결과만으로 Requirement를 자동 확정하지 않는다.

---

# 21. Product Opportunity 분석

시장 제품들이 충분히 해결하지 못하고 있는 영역을 찾는다.

다음 관점에서 조사한다.

* 복잡한 Workflow
* 높은 가격
* 특정 Platform 미지원
* 과도한 기능
* 설치 어려움
* 운영 복잡성
* API 제한
* Device 제한
* 특정 사용자층 미지원
* Offline 환경 미지원
* 사용자별 권한 부족

Opportunity는 근거와 함께 작성한다.

예:

```text
Opportunity:
현장 설치자를 위한 간단한 Mobile Provisioning

Evidence:
조사 제품 5개 중 4개가 Desktop/Web 기반 등록 중심.

Potential Value:
현장 설치 작업 시간을 줄일 가능성이 있음.

Status:
Product Definition에서 검토 필요
```

---

# 22. 차별화 후보 분석

경쟁 제품과 동일한 기능만 만들지 않도록 차별화 가능성을 조사한다.

다음 형태를 사용한다.

```text
Differentiation Candidate:
Offline Schedule Execution

Competitor Coverage:
2 / 6

Potential User Value:
네트워크 불안정 환경에서도 Device 운영 가능

Complexity:
TBD

Decision:
Product Definition 단계에서 검토
```

차별화 후보 역시 자동으로 Scope에 포함하지 않는다.

---

# 23. Evidence 관리

중요한 조사 결과에는 근거를 남긴다.

각 제품 문서에는 가능하면 다음을 기록한다.

```text
Source:
Source Type:
Official / Documentation / Review / Community

Verified Date:

Evidence:
```

가능하면 URL 또는 Citation을 함께 기록한다.

---

# 24. 사실 / 해석 / 제안 구분

조사 문서에서는 다음 세 가지를 반드시 구분한다.

## Fact

확인된 사실.

```text
Fact:
Product A provides REST API.
```

## Analysis

조사 결과에 대한 분석.

```text
Analysis:
REST API 제공으로 외부 시스템 연동성이 높은 것으로 판단된다.
```

## Recommendation

우리 제품에 대한 제안.

```text
Recommendation:
우리 제품에서도 API 제공 여부를 Product Definition에서 검토할 필요가 있다.
```

이 세 가지를 혼합하지 않는다.

---

# 25. 조사 결과를 제품 정의·요구사항에 직접 복사하지 않는다

경쟁 제품에서 기능을 제공한다는 이유만으로 우리 제품에 포함하지 않는다.

잘못된 판단:

```text
Competitor has Feature X
→ Our Product must have Feature X
```

올바른 판단:

```text
Competitor Feature
        ↓
Market Need 확인
        ↓
우리 Target User와 관련성 확인
        ↓
우리 Problem Statement와 관련성 확인
        ↓
Product Value 확인
        ↓
Scope 검토
        ↓
Requirement Candidate
```

---

# 26. 제품 정의 보완 제안과 요구사항 후보

조사 결과를 다음 두 가지로 나누어 `market-findings.md`에 정리한다.

1. **제품 정의 보완 제안**: 제품 정의(`product-definition.md`, `scope.md`)와 조사 결과가 다르거나 빠진 부분. 제품 정의 문서는 이 단계에서 직접 수정하지 않고, 제안과 근거를 `Recommendations for Product Definition`에 기록한다. 반영 여부는 사용자가 결정하며, 결정이 필요한 항목은 TASK 폴더의 `open-request.md`에 기록한다.
2. **요구사항 후보**: Use Case, Scenario, 요구사항 정의 단계에서 검토할 기능·품질·제약 후보.

후보는 다음 항목으로 분류한다.

다음 항목으로 분류한다.

```text
Target User Candidate
Problem Candidate
Value Proposition Candidate
Core Capability Candidate
Scope Candidate
Out-of-Scope Candidate
External Integration Candidate
Business Constraint Candidate
Glossary Candidate
```

각 후보에는 반드시 근거를 포함한다.

---

# 27. Product Definition Decision Matrix

최종적으로 기능 후보별 판단표를 생성한다.

| Capability          | Market Coverage | User Value | Product Fit | Differentiation | Decision |
| ------------------- | --------------: | ---------: | ----------: | --------------: | -------- |
| Device Registration |            High |       High |        High |             Low | Include  |
| Bulk Registration   |          Medium |       High |        High |          Medium | Consider |
| AI Recommendation   |             Low |        Low |         Low |            High | Exclude  |
| Offline Operation   |             Low |       High |        High |            High | Consider |

Decision 값:

```text
Include
Consider
Future
Exclude
TBD
```

`Include`라고 판단하더라도 요구사항 정의(TASK-00000004) 또는 제품 정의 보완 결정에서 최종 확인하도록 한다.

Product Fit 판단은 0.2절의 제품 정의 항목(Target User, Problem, Scope)을 근거로 한다.

---

# 28. 조사 Deliverables

다음 구조로 문서를 생성한다.

```text
PLAN/reference/
└── research/
    ├── product-research.md
    ├── competitor-matrix.md
    ├── feature-analysis.md
    ├── market-findings.md
    └── sources.md
```

필요하면 제품별 상세 문서를 추가한다.

```text
PLAN/reference/research/products/
    product-a.md
    product-b.md
    product-c.md
```

---

# 29. product-research.md

다음 구조로 작성한다.

```text
# Product Research

## Research Objective

## Research Scope

## Research Date

## Product Selection Criteria

## Products

### Product A
### Product B
### Product C

## Summary Findings
```

---

# 30. competitor-matrix.md

다음 내용을 포함한다.

```text
# Competitor Matrix

## Product Overview Matrix

## Platform Matrix

## Feature Matrix

## Deployment Matrix

## Integration Matrix

## Pricing Matrix
```

---

# 31. feature-analysis.md

다음 구조로 작성한다.

```text
# Feature Analysis

## Common Capabilities

## Advanced Capabilities

## Product-Specific Capabilities

## Emerging Capabilities

## Feature Gaps

## Differentiation Candidates

## Must Have Candidates

## Should Have Candidates

## Could Have Candidates

## Not Planned Candidates
```

---

# 32. market-findings.md

Product Definition에서 바로 참고할 수 있도록 조사 결론을 요약한다.

```text
# Market Findings

## Target User Findings

## Problem Findings

## Value Proposition Findings

## Core Capability Candidates

## Scope Candidates

## Out-of-Scope Candidates

## Integration Candidates

## Business Model Findings

## Differentiation Opportunities

## Risks

## Open Questions

## Recommendations for Product Definition
```

---

# 33. sources.md

조사에 사용한 자료를 정리한다.

```text
# Research Sources

## Product A

- Official Website
- Documentation
- Pricing
- API Documentation
- Release Notes

## Product B

...
```

각 Source에는 가능한 경우 다음 정보를 기록한다.

```text
Title:
URL:
Source Type:
Accessed:
Notes:
```

---

# 34. 제품별 상세 문서

제품별 상세 분석이 필요한 경우 다음 Template을 사용한다.

```text
# Product Name

## Overview

## Company

## Product Category

## Target Users

## Primary Use Cases

## Core Features

## Advanced Features

## Platforms

## Deployment

## Integrations

## API

## Pricing

## Strengths

## Limitations

## Relevant Features for Our Product

## Sources
```

---

# 35. 조사 품질 검증

조사를 완료한 후 다음 사항을 검증한다.

### Source Quality

주요 기능이 공식 자료에서 확인되었는가?

### Current Information

오래된 정보와 현재 정보를 구분했는가?

### Coverage

주요 경쟁 제품을 충분히 조사했는가?

### Feature Normalization

제품마다 다른 기능명을 공통 Capability로 정규화했는가?

### Fact vs Opinion

사실과 분석과 제안을 구분했는가?

### Product Relevance

우리 제품과 관련 없는 기능을 과도하게 포함하지 않았는가?

### Evidence

중요한 결론에 근거가 존재하는가?

### Scope Control

경쟁 제품의 기능을 자동으로 우리 Scope에 포함하지 않았는가?

---

# 36. 조사 금지 사항

다음 방식으로 조사하지 않는다.

* 검색 결과 제목만 보고 기능 확정
* AI의 기존 지식만으로 현재 제품 기능 확정
* 오래된 Review만 이용
* 경쟁 제품 Marketing 문구를 사실 그대로 해석
* Product A의 기능명을 Product B의 기능과 단순 문자열 비교
* 가격을 조사 날짜 없이 기록
* 사용자 Review를 객관적 사실로 기록
* 경쟁 제품 기능을 자동으로 우리 Requirement로 추가
* 확인되지 않은 내부 Architecture 추측
* 공개되지 않은 사용자 수나 매출 등을 임의로 추정
* 제품의 장단점을 근거 없이 작성

---

# 37. 제품 정의 및 이후 단계와의 연결

```text
Product Definition (TASK-00000000)
    PLAN/reference/product-definition.md, scope.md, GLOSSARY.md
        ↓  0절: 조사 범위·대상·질문 도출
Product Research (현재 단계)
        ↓
Market / Competitor Findings
        ├──→ 제품 정의 보완 제안 (market-findings.md → 사용자 결정)
        └──→ 요구사항 후보 → Use Case / Scenario / 요구사항 정의 (TASK-00000002 ~ 04)
```

Research 문서가 Product Definition을 대체하지 않는다.

Research는 의사결정을 위한 근거 자료이다.

새로 확인된 용어는 `GLOSSARY.md`에 추가한다. (기존 내용 유지)

---

# 38. Exit Criteria

다음 질문에 답할 수 있어야 조사 완료로 판단한다.

```text
제품 정의에서 도출한 조사 질문에 모두 답했는가?

제품 정의의 Target User, Core Capability, Scope가 시장 상황과 맞는가?

시장에는 어떤 유사 제품이 존재하는가?

각 제품은 누구를 대상으로 하는가?

각 제품의 핵심 기능은 무엇인가?

대부분의 제품이 공통적으로 제공하는 기능은 무엇인가?

제품별 차이는 무엇인가?

우리 제품과 직접 관련 있는 기능은 무엇인가?

우리 제품이 반드시 검토해야 할 기능은 무엇인가?

경쟁 제품이 충분히 해결하지 못하는 문제는 무엇인가?

차별화할 수 있는 영역은 무엇인가?

어떤 기능은 현재 Scope에서 제외해도 되는가?
```

---

# 39. 완료 조건

다음 조건을 모두 만족하면 작업을 완료한 것으로 판단한다.

* 제품 정의 문서 분석 결과(조사 질문, 조사 범위, 선정 기준)가 `product-research.md`에 기록되어 있다.
* 조사 대상 제품이 선정되어 있다.
* 제품 선정 이유가 기록되어 있다.
* Direct / Indirect / Alternative 제품이 구분되어 있다.
* 각 제품의 Target User가 조사되어 있다.
* 각 제품의 핵심 기능이 조사되어 있다.
* 기능 명칭이 공통 Capability 기준으로 정규화되어 있다.
* Feature Matrix가 작성되어 있다.
* Platform이 비교되어 있다.
* Deployment 방식이 비교되어 있다.
* Integration이 비교되어 있다.
* 공개된 경우 Pricing이 비교되어 있다.
* 주요 공통 기능이 식별되어 있다.
* Advanced 기능이 식별되어 있다.
* Feature Gap이 분석되어 있다.
* Product Opportunity가 분석되어 있다.
* Differentiation Candidate가 작성되어 있다.
* 제품 정의 보완 제안과 요구사항 후보가 구분되어 정리되어 있다.
* 사실 / 분석 / 제안이 구분되어 있다.
* 주요 내용에 Source가 기록되어 있다.
* 조사 날짜가 기록되어 있다.
* 확인되지 않은 내용을 임의로 확정하지 않았다.

---

# 40. 작업 결과 보고

작업 완료 후 다음 형식으로 보고한다.

```text
Product Research & Competitive Analysis 완료

Research Date:
YYYY-MM-DD

조사 제품:
- Product A — Direct Competitor
- Product B — Direct Competitor
- Product C — Indirect Competitor
- Product D — Reference Product

생성/수정 문서:
- PLAN/reference/research/product-research.md
- PLAN/reference/research/competitor-matrix.md
- PLAN/reference/research/feature-analysis.md
- PLAN/reference/research/market-findings.md
- PLAN/reference/research/sources.md

주요 Common Capabilities:
- ...
- ...

주요 Advanced Capabilities:
- ...
- ...

제품 정의 보완 제안:
- ...

요구사항 후보:
- ...
- ...

Differentiation Candidates:
- ...
- ...

제외 검토 기능:
- ...

추가 조사 필요:
- ...

확인 필요 사항:
- ...

Research Exit Criteria:
PASS / PARTIAL / FAIL
```

`PARTIAL` 또는 `FAIL`인 경우 부족한 조사 영역을 명확하게 기록한다.

---

# 핵심 작업 원칙

전체 작업은 다음 순서를 따른다.

```text
Product Definition 분석 (조사 질문·범위·선정 기준)
        ↓
Product / Market Search
        ↓
Product Classification
        ↓
Source Verification
        ↓
Feature Extraction
        ↓
Capability Normalization
        ↓
Feature Matrix
        ↓
Common / Advanced / Unique 분석
        ↓
Feature Gap 분석
        ↓
Opportunity 분석
        ↓
Product Fit 판단
        ↓
제품 정의 보완 제안 / 요구사항 후보 생성
```

가장 중요한 원칙은 다음과 같다.

```text
경쟁 제품의 기능
≠
우리 제품의 요구사항
```

반드시 다음 과정을 거친다.

```text
Competitor Feature
        ↓
왜 제공하는가?
        ↓
어떤 사용자 문제를 해결하는가?
        ↓
우리 Target User에게 필요한가?
        ↓
우리 Product Purpose에 맞는가?
        ↓
우리 Scope에 포함해야 하는가?
```

조사의 최종 목적은 경쟁 제품의 기능을 많이 수집하는 것이 아니라,

**우리 제품이 누구를 위해 어떤 문제를 어떤 범위에서 해결해야 하는지 더 정확하게 결정하는 것**이다.
