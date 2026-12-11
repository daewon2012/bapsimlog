# Security & Compliance Design 작업 지시서

## 1. 목적

현재 프로젝트의 **보안 정책과 Compliance 요구사항을 Architecture 설계 이전에 명시적으로 정의**한다.

보안은 구현 완료 후 추가하는 기능이 아니다.

다음 사항을 Architecture와 Implementation 이전에 결정하거나 최소한 명확한 정책과 요구사항으로 정의한다.

```text
누가 시스템에 접근할 수 있는가?

사용자와 Device를 어떻게 인증하는가?

인증된 주체가 어떤 Resource에 접근할 수 있는가?

Tenant와 사용자 간 데이터를 어떻게 격리하는가?

외부에 어떤 Network Interface와 Port를 노출할 수 있는가?

Client와 Server 간 통신을 어떻게 보호하는가?

입력값과 File Upload를 어떻게 검증하는가?

Secret과 Credential을 어디에 어떻게 보관하는가?

민감 데이터를 어떻게 보호하는가?

누가 어떤 중요한 행동을 수행했는지 어떻게 추적하는가?

Security Incident 발생 시 어떤 정보가 필요한가?

규제 또는 개인정보 보호 요구사항이 있는가?
```

Security Design은 이후 다음 단계의 상위 기준으로 사용한다.

```text
Use Case
    ↓
Scenario
    ↓
Requirements
    ↓
Domain & Data Model
    ↓
Security & Compliance Design     ← 현재 단계 (정책: 무엇을 지키는가)
    ↓
System Architecture              ← 보안 구조 개요 ({TEMPLATE}/docs/architecture.md 7단계)
    ↓
Functional Specification
    ↓
Security Architecture Design     ← 정책 → 통제 ({TEMPLATE}/docs/architecture-security.md)
    ↓
Database Design
    ↓
배포 / 운영 / 테스트 / 개발 환경 설계
    ↓
Implementation / Security Test / Deployment
```

이 단계의 결과(`docs/security/`)는 보안 아키텍처 설계에서 **재정의 없이 참조**된다. 따라서 정책, 자산, Actor, Matrix는 이 단계에서만 정의한다.

---

# 2. 핵심 원칙

다음 원칙을 반드시 따른다.

```text
Security by Design

Least Privilege

Default Deny

Defense in Depth

Secure by Default

Explicit Trust Boundary

Separation of Duties

Need-to-Know Access

Fail Securely

Traceability

Auditability
```

보안 정책은 단순히 다음과 같은 기술 이름 목록으로 작성하지 않는다.

```text
JWT
OAuth2
TLS
Firewall
Vault
```

반드시 다음을 함께 정의한다.

```text
왜 필요한가?

어디에 적용되는가?

누가 사용하는가?

어떤 위협을 방어하는가?

어떤 조건에서 허용되는가?

어떤 조건에서 거부되는가?

어떻게 검증할 것인가?
```

---

# 3. 작업 전 확인할 문서

작업 시작 전에 가능한 경우 다음 문서를 모두 검토한다.

```text
PLAN/reference/                # 초기 문서 분석 결과 (제품 목적, 범위, 기능 목록, 제약)
GLOSSARY.md                    # 공식 용어

docs/use-cases/

docs/scenarios/

docs/requirements/
    functional-requirements.md
    non-functional-requirements.md

docs/features/

docs/domain/
    domain-model.md
    business-rules.md
    state-transition.md

docs/database/              # 존재하는 경우 (Database 설계는 이후 단계)
    erd.md
    tables/
```

존재하는 경우 다음 문서도 확인한다.

```text
docs/requirements/
    assumptions.md
    open-questions.md

docs/features/
    feature-traceability.md
```

특히 다음 내용을 추출한다.

```text
Actor
User Type
Role
Tenant
Resource Ownership
Sensitive Data
External System
Device
Administrative Function
Authentication Requirement
Security NFR
Audit Requirement
Network Environment
Deployment Environment
```

---

# 4. 작업 범위

다음 영역을 반드시 검토한다.

```text
1. Security Context & Trust Boundary

2. Authentication

3. Authorization

4. Network Security

5. Application Security

6. Secret Management

7. Data Security

8. Audit Policy

9. Session / Token Security

10. Device Security

11. API Security

12. File / Content Security

13. Logging & Monitoring

14. Backup & Recovery Security

15. Compliance & Privacy

16. Security Operations

17. Security Testing

18. Security Traceability
```

프로젝트에 해당하지 않는 항목은 억지로 정의하지 않고 다음과 같이 표시할 수 있다.

```text
Not Applicable

Reason:
...
```

---

# 5. Security Requirement ID

주요 보안 정책 또는 요구사항에는 ID를 부여한다.

권장 형식:

```text
SEC-<CATEGORY>-<NUMBER>
```

예:

```text
SEC-AUTHN-001
SEC-AUTHZ-001
SEC-NET-001
SEC-APP-001
SEC-SECRET-001
SEC-DATA-001
SEC-AUDIT-001
SEC-DEVICE-001
SEC-API-001
```

기존 NFR Security ID가 존재한다면 연결한다.

예:

```text
NFR-SEC-001
    ↓
SEC-AUTHN-001
```

---

# 6. Security Policy 작성 형식

각 주요 정책은 가능한 경우 다음 형식으로 작성한다.

```markdown
## SEC-AUTHN-001 User Authentication

### Purpose

사용자의 Identity를 검증하고 인증되지 않은 사용자의 보호 Resource 접근을 방지한다.

### Applies To

- Web
- Mobile
- Backend

### Actors

- User
- Administrator

### Policy

보호된 사용자 기능에 접근하기 전에 사용자를 인증해야 한다.

### Allowed

- 유효한 Credential을 가진 사용자
- 활성 상태의 사용자

### Denied

- 인증되지 않은 사용자
- Disabled User
- 만료되거나 유효하지 않은 Credential

### Security Controls

- Credential Verification
- Authentication Failure Handling
- Session / Token Expiration
- Brute Force Protection

### Related Requirements

- NFR-SEC-001
- FR-AUTH-001

### Related Features

- FEAT-BE-AUTH-001

### Verification

- 인증되지 않은 요청이 거부되는지 테스트
- 만료 Credential이 거부되는지 테스트

### Status

Draft
```

---

# 7. Security Context 정의

먼저 시스템에서 보호해야 할 대상을 식별한다.

## Assets

예:

```text
User Account

User Personal Data

Device Credential

Device Configuration

Content

Playlist

Schedule

API Credential

Database

Backup

Audit Log

Certificate

Administrative Function
```

---

# 8. Security Actors

Security 관점의 Actor를 식별한다.

예:

```text
Anonymous User

Authenticated User

Owner

Installer

Administrator

Device

Backend Service

Worker

Scheduler

External System

Operator
```

Glossary와 기존 Actor 정의를 우선 사용한다.

---

# 9. Trust Boundary

시스템 내부와 외부의 Trust Boundary를 정의한다.

예:

```text
Internet
    ↓
Public Entry Point
    ↓
Application Network
    ↓
Backend Services
    ↓
Data Network
    ↓
Database
```

또는:

```text
Mobile Application
    ↓
Public Network
    ↓
Backend

Device
    ↓
Public / Private Network
    ↓
Device Gateway / Backend
```

---

# 10. Trust Boundary 작성

다음 항목을 식별한다.

```text
Public Network

Private Network

User Device

Managed Device

Application Network

Database Network

Management Network

External Provider

Cloud Boundary

Tenant Boundary
```

각 경계마다 다음을 확인한다.

```text
어떤 Traffic이 통과하는가?

어떤 인증이 필요한가?

암호화가 필요한가?

어떤 Source에서 접근할 수 있는가?

어떤 Port가 필요한가?
```

---

# 11. Threat Model 간단 검토

최소한 다음 위협을 검토한다.

```text
Credential Theft

Account Takeover

Privilege Escalation

Unauthorized Resource Access

Tenant Data Leakage

Session Hijacking

Token Theft

Brute Force

Injection

XSS

CSRF

Malicious File Upload

Path Traversal

Unauthorized API Call

Replay Attack

Device Impersonation

Secret Leakage

Network Eavesdropping

Data Tampering

Backup Leakage

Audit Log Tampering

Denial of Service
```

프로젝트 특성에 따라 추가한다.

---

# 12. Authentication

다음을 정의한다.

```text
Login Method

Password Authentication

OAuth2 / OIDC

JWT

Session

Access Token

Refresh Token

API Key

Service Credential

Device Credential

Certificate Authentication
```

Architecture에서 기술이 아직 결정되지 않았다면 특정 방식으로 무리하게 확정하지 않는다.

---

# 13. Authentication 대상 분리

다음 Identity를 별도로 검토한다.

```text
Human User

Administrator

Device

Service-to-Service

External API Consumer
```

동일한 Authentication Method를 모든 주체에게 적용하지 않는다.

---

# 14. Human Authentication

다음을 정의한다.

```text
Login Identifier

Credential Type

Password Policy

MFA 필요 여부

Failed Login Policy

Account Lock Policy

Password Reset

Account Recovery

Login Session Lifetime

Logout Behavior
```

---

# 15. Login Method

예:

```text
User

Authentication:
Email + Password

MFA:
TBD

Account Recovery:
Email Verification 기반

Session:
Architecture에서 결정
```

기존 Product Requirement에서 Social Login 등이 요구되지 않았다면 임의로 추가하지 않는다.

---

# 16. Password Policy

Password 기반 Authentication을 사용하는 경우 다음을 검토한다.

```text
Minimum Length

Maximum Length

Weak Password Prevention

Password Reuse

Password Storage

Password Reset

Temporary Password

Initial Password

Password Change
```

구체적인 Hash Algorithm은 Architecture 또는 Security Implementation 단계에서 결정할 수 있다.

단, 다음 원칙은 요구사항으로 정의할 수 있다.

```text
Password는 평문으로 저장해서는 안 된다.
```

---

# 17. Authentication Failure

다음을 정의한다.

```text
잘못된 Credential

Disabled Account

Expired Account

Expired Token

Invalid Token

Revoked Credential

Repeated Failed Login
```

오류 응답이 User Enumeration을 유발하지 않도록 검토한다.

---

# 18. MFA

관리자 또는 중요 기능에 MFA가 필요한지 검토한다.

예:

```text
Administrator:
MFA Required Candidate

Normal User:
TBD
```

근거가 없다면 임의로 필수화하지 않는다.

---

# 19. Session Policy

Session 방식이 필요한 경우 다음을 정의한다.

```text
Session Creation

Session Expiration

Idle Timeout

Absolute Timeout

Logout

Session Revocation

Concurrent Session

Device Binding 필요 여부
```

---

# 20. Token Policy

Token 기반 인증이 필요한 경우 다음을 검토한다.

```text
Access Token Lifetime

Refresh Token Lifetime

Token Rotation

Token Revocation

Token Storage

Token Audience

Token Issuer

Token Scope

Replay Protection
```

구체적인 시간 값이 결정되지 않았다면:

```text
Access Token Lifetime: TBD
```

로 기록한다.

---

# 21. Device Authentication

Device가 존재하는 시스템에서는 사용자 Authentication과 별도로 정의한다.

검토 항목:

```text
Device Identity

Device Credential

Provisioning

Initial Credential

Credential Rotation

Credential Revocation

Device Replacement

Factory Reset

Re-Provisioning

Offline Behavior
```

---

# 22. Device Credential Policy

예:

```markdown
## SEC-DEVICE-001 Device Authentication

### Policy

각 Device는 개별 Identity와 Credential을 가져야 한다.

### Requirements

- Device Credential은 Device별로 고유해야 한다.
- 하나의 공통 Credential을 전체 Device가 공유해서는 안 된다.
- Credential 폐기 기능이 있어야 한다.
- Device 재등록 시 Credential 갱신 정책이 필요하다.

### Open Questions

- Credential Rotation 주기
- Hardware-bound Credential 사용 여부
```

---

# 23. Service-to-Service Authentication

Backend / Worker / Scheduler 등 내부 Application 간 통신이 존재하면 다음을 정의한다.

```text
Service Identity

Authentication Required 여부

Credential Type

Credential Rotation

Least Privilege

Network Restriction
```

내부 Network라는 이유만으로 무조건 신뢰하지 않는다.

---

# 24. Authorization

Authentication과 Authorization을 명확히 구분한다.

```text
Authentication
    당신은 누구인가?

Authorization
    당신은 무엇을 할 수 있는가?
```

---

# 25. Authorization Model

다음을 검토한다.

```text
RBAC

ABAC

Resource Ownership

Tenant Isolation

Relationship-Based Access

Permission Scope
```

필요에 따라 혼합할 수 있다.

---

# 26. RBAC

Role이 존재하는 경우 명시한다.

예:

```text
Owner
Installer
Administrator
```

Role 이름은 기존 Product / Glossary와 일치시킨다.

---

# 27. Permission Matrix

다음과 같은 Matrix를 작성한다.

| Resource / Action |   Owner | Installer | Administrator |
| ----------------- | ------: | --------: | ------------: |
| Device 조회         |     Own | Installed |           All |
| Device 등록         |  No/TBD |       Yes |           Yes |
| Owner 변경          | Own/TBD |   Limited |           Yes |
| Content 업로드       |     Yes |    No/TBD |           Yes |
| Schedule 생성       |     Yes |        No |           Yes |

실제 Requirement가 확인되지 않은 항목은 TBD로 표시한다.

---

# 28. Action 단위 Permission

단순히 다음처럼 작성하지 않는다.

```text
Owner can access Device.
```

가능하면 Action 수준으로 분리한다.

```text
Read Device

Create Device

Update Device

Delete Device

Assign Owner

Change Device Status

Send Device Command
```

---

# 29. Resource Ownership

User가 소유한 Resource가 존재한다면 Ownership 정책을 명시한다.

예:

```text
User는 자신의 Device만 조회할 수 있다.

User는 자신의 Playlist만 수정할 수 있다.

User는 다른 Tenant의 Schedule을 조회할 수 없다.
```

---

# 30. Server-Side Authorization

Client가 전달한 ID 또는 화면 제어만 신뢰하지 않는다.

정책:

```text
모든 보호 Resource 접근 권한은 Server Side에서 검증해야 한다.
```

예:

```text
GET device?id=123
```

에서 User가 123을 알고 있다는 이유만으로 접근을 허용해서는 안 된다.

---

# 31. Tenant Isolation

Multi-Tenant 시스템인 경우 반드시 정의한다.

검토:

```text
Tenant Identity

Tenant Data Ownership

Cross-Tenant Access

Administrator Scope

Tenant Context Validation

Tenant Data Query Filtering

Background Job Tenant Context
```

---

# 32. Tenant Isolation 기본 정책

예:

```text
Tenant A 사용자는 Tenant B Resource를 조회하거나 수정할 수 없어야 한다.

Tenant Context는 Client 입력만으로 신뢰해서는 안 된다.

모든 Tenant-owned Resource 접근 시 Tenant Ownership을 검증해야 한다.
```

---

# 33. Privileged Role

Administrator와 같은 높은 권한 Role에 대해 별도 정책을 정의한다.

검토:

```text
누가 Admin이 될 수 있는가?

Admin을 누가 생성할 수 있는가?

Admin 권한 변경을 누가 할 수 있는가?

Admin Action은 Audit되는가?

Admin 계정에 MFA가 필요한가?
```

---

# 34. Authorization Deny Principle

명시적으로 허용되지 않은 접근은 기본적으로 거부한다.

```text
Default = Deny

Explicit Permission = Allow
```

---

# 35. Network Security

다음을 정의한다.

```text
Firewall

Public Network

Private Network

VPN

TLS

Reverse Proxy

Port Exposure

Administrative Access

Database Access

Internal Service Communication
```

---

# 36. Network Zone

가능한 경우 Network Zone을 논리적으로 정의한다.

예:

```text
Public Zone

Application Zone

Data Zone

Management Zone

Device Network

External Integration Zone
```

실제 VLAN이나 Subnet은 Architecture 단계에서 결정할 수 있다.

---

# 37. Public Exposure

외부에 공개해야 하는 Service만 공개한다.

예:

```text
Public

HTTPS Application Entry Point
Device Connection Endpoint
```

가능하면 비공개:

```text
Database
Cache
Internal Message Broker
Management Interface
Monitoring Backend
```

실제 Architecture에 따라 조정한다.

---

# 38. Port Exposure Policy

정책:

```text
필요한 Port만 공개한다.

Database Port는 특별한 요구사항이 없는 한 Internet에 직접 노출하지 않는다.

관리용 Port는 일반 사용자 Network에서 접근할 수 없도록 설계한다.
```

구체적인 Port 번호는 Architecture에서 결정할 수 있다.

---

# 39. Firewall Policy

기본 원칙:

```text
Default Deny

Explicit Allow

Source Restriction

Destination Restriction

Required Port Only
```

방화벽 제품은 이 단계에서 결정하지 않는다.

---

# 40. Private Network

다음 Component가 Private Network에 있어야 하는지 검토한다.

```text
Database

Cache

Message Broker

Internal Backend

Worker

Scheduler

Monitoring System

Backup Storage
```

---

# 41. VPN / Management Access

운영 또는 관리 Interface 접근 정책을 정의한다.

예:

```text
Production Server SSH는 일반 Internet에 공개하지 않는다.

관리 접근은 VPN 또는 제한된 관리 Network를 통해 수행한다.
```

필요 여부는 실제 운영 환경을 기준으로 결정한다.

---

# 42. TLS

다음을 검토한다.

```text
User ↔ Backend

Mobile ↔ Backend

Device ↔ Backend

Service ↔ Service

Backend ↔ External Service
```

민감한 Credential이나 User Data가 전달되는 통신은 암호화되어야 한다.

---

# 43. Reverse Proxy

Reverse Proxy가 필요한 경우 기능적 보안 역할을 정의할 수 있다.

예:

```text
TLS Termination

Request Filtering

Rate Limiting

Security Header

Public Endpoint 제한
```

구체적인 제품은 Architecture에서 선정한다.

---

# 44. Application Security

다음을 반드시 검토한다.

```text
Input Validation

Output Encoding

SQL Injection

XSS

CSRF

Command Injection

Path Traversal

SSRF

Mass Assignment

Rate Limiting

File Upload Validation

Error Handling

Security Header
```

---

# 45. Input Validation

모든 외부 입력을 신뢰하지 않는다.

외부 입력 예:

```text
HTTP Request

Mobile Input

Web Form

Device Message

File Upload

External API Response

Message Queue Payload

Configuration Input
```

다음을 검증한다.

```text
Type

Length

Range

Format

Allowed Value

Required Field

Relationship

Business Rule
```

---

# 46. SQL Injection

정책:

```text
사용자 입력을 문자열 결합으로 SQL에 직접 포함해서는 안 된다.

Parameter Binding 또는 안전한 Data Access 방식을 사용해야 한다.
```

구체적인 ORM은 Architecture에서 결정한다.

---

# 47. XSS

Web Application이 존재하면 다음을 검토한다.

```text
Stored XSS

Reflected XSS

DOM-based XSS
```

정책:

```text
사용자 제공 Data를 HTML로 출력할 경우 적절한 Encoding 또는 Sanitization이 필요하다.
```

---

# 48. CSRF

Cookie 기반 인증 또는 Session을 사용하는 Web Application에서는 CSRF Risk를 검토한다.

Architecture에서 인증 방식을 결정한 후 적용 여부를 확정할 수 있다.

현재 단계에서는:

```text
CSRF Protection Required:
Conditional on authentication architecture
```

와 같이 기록할 수 있다.

---

# 49. Rate Limiting

다음 Endpoint / Operation을 우선 검토한다.

```text
Login

Password Reset

OTP

Public API

File Upload

Device Registration

Device Command

Search

Expensive Query
```

구체적인 요청 횟수 제한은 요구사항이 없으면 TBD로 둔다.

---

# 50. Brute Force Protection

Authentication 기능에 대해 다음을 검토한다.

```text
Rate Limit

Progressive Delay

Temporary Lock

Monitoring

Alert
```

Account Lock이 DoS 공격에 악용될 가능성도 고려한다.

---

# 51. File Upload Security

File Upload 기능이 존재하면 반드시 다음을 정의한다.

```text
Allowed File Type

Maximum File Size

Filename Validation

Extension Validation

Content Type Validation

Magic Number / Signature Validation

Virus / Malware Scan 필요 여부

Storage Location

Execution Permission

Path Traversal Protection
```

---

# 52. Uploaded File 실행 금지

일반 Content Upload의 경우 다음 정책을 검토한다.

```text
사용자가 업로드한 File은 Application Server에서 임의 Code로 실행되어서는 안 된다.
```

---

# 53. Error Handling

Security-sensitive Error에서 내부 정보를 과도하게 노출하지 않는다.

노출 금지 후보:

```text
Stack Trace

SQL Query

Database Name

Internal File Path

Server Credential

Token

Secret

Internal IP
```

---

# 54. Secret Management

다음 Secret을 식별한다.

```text
Database Password

API Key

JWT Secret

OAuth Client Secret

Device Provisioning Secret

Certificate Private Key

Encryption Key

Backup Credential

External System Credential
```

---

# 55. Secret 기본 정책

정책:

```text
Secret을 Source Code에 직접 작성해서는 안 된다.

Secret을 Repository에 Commit해서는 안 된다.

Secret은 환경별로 분리해야 한다.

개발용 Secret과 운영 Secret을 공유해서는 안 된다.

Secret 접근 권한은 최소화해야 한다.

Secret Rotation이 가능해야 한다.
```

---

# 56. Environment Variable

환경 변수를 사용할 경우 다음을 검토한다.

```text
Process Environment 노출 위험

Log 출력 위험

Container Metadata 노출

Deployment System Secret Injection
```

환경 변수 자체를 Secret Management 전체로 간주하지 않는다.

---

# 57. Secret Storage

가능한 전략:

```text
Deployment Secret Store

Cloud Secret Manager

Vault

Encrypted Configuration

Hardware-backed Secret
```

어떤 제품을 사용할지는 Architecture에서 결정한다.

---

# 58. Secret Rotation

다음을 분류한다.

```text
Rotatable

Non-Rotatable

Rotation Requires Restart

Rotation Without Downtime
```

특히 다음은 Rotation 필요성을 검토한다.

```text
API Key
Database Password
JWT Signing Key
Device Credential
Certificate
```

---

# 59. Secret Logging 금지

다음 값이 Log에 기록되지 않도록 정책을 정의한다.

```text
Password

Access Token

Refresh Token

API Key

Private Key

Authorization Header

Device Secret

Session ID
```

필요하면 Masking Rule을 정의한다.

---

# 60. Data Security

다음을 검토한다.

```text
Encryption in Transit

Encryption at Rest

Sensitive Data Classification

Data Masking

Backup Encryption

Key Management

Data Access

Data Export

Data Deletion
```

---

# 61. Data Classification

프로젝트 데이터의 민감도를 분류한다.

예:

```text
Public

Internal

Confidential

Sensitive
```

또는 프로젝트에 맞는 체계를 사용할 수 있다.

---

# 62. Sensitive Data 후보

예:

```text
Password

Authentication Credential

Personal Information

Device Credential

API Key

Administrator Activity

Private Content

Access Token

Backup
```

실제 프로젝트 데이터를 기준으로 분류한다.

---

# 63. Encryption in Transit

정책:

```text
민감 데이터가 Network를 통해 전달될 경우 암호화된 통신을 사용해야 한다.
```

적용 대상 예:

```text
Web ↔ Backend

Mobile ↔ Backend

Device ↔ Backend

Backend ↔ External Service
```

---

# 64. Encryption at Rest

다음을 검토한다.

```text
Database

Object Storage

File Storage

Backup

Log

Secret Storage
```

모든 Data를 Application Level에서 직접 암호화해야 한다고 가정하지 않는다.

보호 수준과 Architecture에 따라 적절한 계층을 결정한다.

---

# 65. Sensitive Data Masking

다음 위치에서 Masking이 필요한지 검토한다.

```text
Application Log

Admin UI

Support Tool

Audit Export

Error Report

Monitoring
```

예:

```text
Email:
kim***@example.com

API Key:
****ABCD
```

구체적인 Masking Rule은 데이터 유형별로 정의한다.

---

# 66. Data Export

개인정보 또는 민감 데이터 Export 기능이 있다면 다음을 검토한다.

```text
누가 Export할 수 있는가?

어떤 Data를 Export할 수 있는가?

Export Action을 Audit하는가?

Export File을 암호화해야 하는가?

Export File의 Retention은 얼마인가?
```

---

# 67. Backup Security

Backup도 운영 Data와 동일하게 보호해야 한다.

정책 후보:

```text
Backup Access 제한

Backup Encryption

Backup Integrity Verification

Backup Storage Isolation

Backup Retention

Backup Deletion

Restore Authorization
```

---

# 68. Audit Policy

보안상 중요한 Action을 추적할 수 있도록 Audit Policy를 정의한다.

최소한 다음을 검토한다.

```text
Login

Login Failure

Logout

Password Change

Permission Change

Role Change

Administrator Action

Data Modification

Sensitive Data Access

Device Registration

Device Ownership Change

Device Command

Security Configuration Change

Secret Change

Data Export
```

---

# 69. Audit Event 형식

각 Event에 대해 가능한 경우 다음을 기록한다.

```text
Timestamp

Actor ID

Actor Type

Action

Resource Type

Resource ID

Result

Source

Tenant ID

Request / Correlation ID
```

---

# 70. Audit Log 작성 예

```markdown
## AUDIT-DEVICE-COMMAND

### Event

Device Command 실행

### Record

- Timestamp
- User ID
- Tenant ID
- Device ID
- Command Type
- Result
- Request ID

### Purpose

보안 사고 조사 및 사용자 행동 추적

### Retention

TBD
```

---

# 71. Audit와 Application Log 구분

다음을 혼동하지 않는다.

```text
Application Log
    시스템 동작 및 오류 추적

Audit Log
    누가 어떤 중요한 행동을 했는지 추적
```

Audit Event가 일반 Debug Log에만 의존해서는 안 된다.

---

# 72. Audit Log 보호

다음을 검토한다.

```text
무단 수정 방지

무단 삭제 방지

Access Control

Retention

Backup

Sensitive Data Masking

Clock Consistency
```

---

# 73. Audit Log에서 Secret 제외

Audit가 상세하더라도 다음은 기록하지 않는다.

```text
Password

Raw Token

API Secret

Private Key

Device Secret
```

---

# 74. API Security

API가 존재하면 다음을 정의한다.

```text
Authentication

Authorization

Input Validation

Rate Limiting

Request Size Limit

Content Type Restriction

CORS

Error Handling

Replay Protection 필요 여부

Idempotency 필요 여부
```

---

# 75. API Resource Authorization

특히 ID 기반 Resource 접근을 검토한다.

예:

```text
/api/devices/{deviceId}
```

정책:

```text
deviceId가 존재하는지 확인하는 것뿐 아니라
현재 Actor가 해당 Device에 접근할 권한이 있는지 확인해야 한다.
```

---

# 76. CORS

Web API를 Browser에서 사용하는 경우 CORS 정책을 정의한다.

원칙:

```text
필요한 Origin만 허용한다.

Wildcard Origin 사용은 Authentication 구조와 보안 요구사항을 검토한 후 결정한다.
```

구체적인 Origin은 Deployment 단계에서 확정할 수 있다.

---

# 77. Device Command Security

Device에 명령을 보내는 기능이 존재한다면 중요 기능으로 취급한다.

예:

```text
Play

Stop

Restart

Update

Configuration Change

Firmware Update
```

다음을 검토한다.

```text
누가 Command를 실행할 수 있는가?

대상 Device Ownership을 확인하는가?

Command에 Audit가 필요한가?

Command Replay를 방지해야 하는가?

Offline Device에 대한 정책은 무엇인가?
```

---

# 78. Device Provisioning Security

Device 등록 및 초기 Provisioning 과정에 대해 정의한다.

검토:

```text
누가 Device를 Provision할 수 있는가?

Initial Secret은 어떻게 전달되는가?

한 번 사용한 Provisioning Credential을 재사용할 수 있는가?

Provisioning 완료 후 Credential을 변경하는가?

잘못 등록된 Device를 해제할 수 있는가?
```

---

# 79. Device Physical Risk

필요한 경우 다음도 고려한다.

```text
Device Storage에 Credential 저장

Device Theft

SD Card / Storage Extraction

Factory Reset

Credential Extraction

Local Debug Interface
```

Hardware 보안이 Scope 밖이라면 명확히 기록한다.

---

# 80. Security Logging & Monitoring

다음 Event를 Monitoring 대상으로 검토한다.

```text
Repeated Login Failure

Privilege Change

Unauthorized Access Attempt

Repeated 403

Unusual API Traffic

Large Data Export

Device Authentication Failure

Secret Access Failure

Unexpected Admin Action
```

---

# 81. Security Alert

중요 Event는 Alert 후보로 정의한다.

예:

```text
다수의 Login Failure

관리자 권한 변경

대량 데이터 삭제

Cross-Tenant Access Attempt

Secret Rotation Failure

Device Credential Abuse
```

Alert Tool은 Architecture에서 결정한다.

---

# 82. Compliance & Privacy

서비스에 적용 가능한 법률, 계약 또는 규정이 있는지 확인한다.

예:

```text
개인정보 보호

Data Retention

Data Deletion

User Consent

Access Logging

Data Export

Data Residency

Third-party Processor
```

적용 법규가 명확하지 않으면 임의로 특정 법령 준수를 선언하지 않는다.

---

# 83. Personal Data Identification

개인정보를 처리하는 경우 다음을 식별한다.

```text
어떤 개인정보를 수집하는가?

왜 수집하는가?

어디에 저장하는가?

얼마 동안 보관하는가?

누가 접근하는가?

외부 시스템으로 전달하는가?
```

---

# 84. Data Minimization

정책:

```text
서비스 제공에 필요하지 않은 개인정보는 수집하지 않는다.
```

각 개인정보 필드가 실제 Requirement와 연결되어 있는지 검토한다.

---

# 85. Data Deletion

사용자 또는 Tenant 삭제 시 다음을 정의한다.

```text
즉시 삭제

Soft Delete

Retention 후 삭제

법적 보존

Backup 내 잔존 기간
```

Domain/Data Model의 Retention Policy와 일치해야 한다.

---

# 86. Third-Party Security

외부 시스템과 연동하는 경우 다음을 확인한다.

```text
Authentication

Credential Storage

Data Sent

Data Received

Sensitive Data

Timeout

Failure Handling

Audit

Webhook Verification
```

---

# 87. Webhook Security

Webhook이 있다면 다음을 검토한다.

```text
Signature Verification

Secret

Replay Protection

Timestamp

Source Validation

Idempotency
```

---

# 88. Security Configuration

보안 설정은 Environment별로 관리되어야 한다.

예:

```text
Development

Test

Staging

Production
```

Production Security를 개발 환경과 동일하게 단순화하지 않는다.

---

# 89. Default Account

다음을 금지한다.

```text
공용 Administrator 계정

변경되지 않는 Default Password

Repository에 포함된 운영 Credential
```

Default Credential이 필요한 Device라면 초기 변경 절차를 정의한다.

---

# 90. Security Headers

Web Service가 존재하면 다음 적용 여부를 검토한다.

```text
Content-Security-Policy

Strict-Transport-Security

X-Content-Type-Options

Frame Protection

Referrer Policy
```

구체적인 값은 Web Architecture에 따라 결정한다.

---

# 91. Dependency Security

Application Dependency에 대해 다음 정책을 검토한다.

```text
Known Vulnerability 확인

Unsupported Version 금지

Dependency Update

Package Integrity

Lock File

Software Supply Chain
```

---

# 92. Build / CI Security

CI/CD가 이후 구성될 경우 다음을 Security Requirement로 넘길 수 있다.

```text
Secret이 Build Log에 노출되어서는 안 된다.

Production Credential을 일반 Developer Build에서 사용할 수 없어야 한다.

Dependency Vulnerability 검사가 필요하다.

Source Repository 접근 권한을 제한한다.
```

---

# 93. Security Testing 요구사항

Security Policy가 실제로 적용되었는지 검증할 수 있어야 한다.

다음을 검토한다.

```text
Authentication Test

Authorization Test

Cross-Tenant Test

Ownership Test

Input Validation Test

Injection Test

XSS Test

CSRF Test

File Upload Test

Rate Limit Test

Secret Exposure Test

Audit Test
```

---

# 94. Negative Security Test

정상 동작뿐 아니라 잘못된 접근을 반드시 테스트한다.

예:

```text
인증 없이 보호 API 호출

다른 User의 Device ID 사용

다른 Tenant의 Resource ID 사용

만료 Token 사용

변조된 Token 사용

허용되지 않은 File Upload

SQL Injection Payload

XSS Payload

반복 Login Attempt
```

---

# 95. Security Acceptance Criteria

주요 정책은 검증 가능한 Acceptance Criteria를 가져야 한다.

예:

```text
SEC-AUTHZ-DEVICE-001

Acceptance Criteria:

- User A는 User A Device를 조회할 수 있다.
- User A는 User B Device를 조회할 수 없다.
- 직접 Device ID를 변경하여 요청해도 접근할 수 없다.
- 거부된 요청은 적절한 Security Log를 남긴다.
```

---

# 96. Security Traceability

다음 관계를 유지한다.

```text
Security NFR
    ↓
Security Policy
    ↓
Feature / Domain
    ↓
Architecture Control
    ↓
Implementation
    ↓
Security Test
```

예:

```text
NFR-SEC-001
    ↓
SEC-AUTHN-001
    ↓
FEAT-BE-AUTH-001
    ↓
Architecture Authentication Component
    ↓
Implementation
    ↓
TEST-SEC-AUTHN-001
```

---

# 97. Authorization Traceability

예:

```text
FR-DEVICE-002
    ↓
FEAT-BE-DEVICE-QUERY
    ↓
Device Ownership
    ↓
SEC-AUTHZ-DEVICE-001
    ↓
Authorization Control
```

---

# 98. Data Security Traceability

예:

```text
NFR-SEC-DATA-001
    ↓
SEC-DATA-001
    ↓
User / Device Credential
    ↓
Database / Storage Architecture
```

---

# 99. Security Decision vs Architecture Decision

이 단계에서는 **보안 요구사항과 정책을 정의**한다.

예:

```text
모든 사용자 API는 인증되어야 한다.

User는 자신의 Resource만 수정할 수 있다.

Database는 Internet에 직접 노출되어서는 안 된다.

민감한 Network Traffic은 암호화되어야 한다.

Secret은 Source Code에 저장해서는 안 된다.
```

다음은 Architecture 단계에서 결정할 수 있다.

```text
Keycloak을 사용할 것인가?

JWT를 어떤 Library로 검증할 것인가?

NGINX 또는 HAProxy를 사용할 것인가?

Vault를 사용할 것인가?

AWS Secrets Manager를 사용할 것인가?

WireGuard를 사용할 것인가?

어떤 Firewall 제품을 사용할 것인가?
```

---

# 100. 확정 기술과 미확정 기술 구분

이미 Product Constraint 또는 기술 표준으로 확정된 사항은 사용할 수 있다.

예:

```text
Architecture Constraint:
Device Authentication은 프로젝트 표준 Device Credential 방식을 사용한다.
```

확정되지 않았다면:

```text
Authentication Mechanism:
TBD during Architecture Design
```

로 기록한다.

---

# 101. Security Policy Conflict

정책 간 충돌을 확인한다.

예:

```text
Policy A:
모든 API는 Authentication 필요

Policy B:
Device 상태 조회 API는 Public
```

이 경우:

```text
Security Policy Conflict

Affected:
SEC-AUTHN-001
FR-DEVICE-PUBLIC-001

Decision Required:
Public Device Status API 허용 여부
```

---

# 102. Requirement Gap

Security 설계 중 새로운 요구사항이 필요한 경우 임의로 Product Requirement처럼 확정하지 않는다.

예:

```text
Potential Missing Requirement:

Administrator에게 MFA가 필요한지 정의되지 않음.

Recommended:
Security Requirement 검토 필요.
```

---

# 103. Open Question

예:

```markdown
## OQ-SEC-001

### Question

Administrator 계정에 MFA를 필수로 적용할 것인가?

### Impact

- Authentication
- Administrator Security
- Account Recovery

### Status

Open
```

---

# 104. Assumption

예:

```markdown
## ASSUMPTION-SEC-001

Device Credential은 각 Device마다 고유하게 발급된다고 가정한다.

### Reason

기존 Requirement에서 Credential 구조가 완전히 정의되지 않음.

### Status

Needs Validation
```

Assumption을 확정 정책과 혼합하지 않는다.

---

# 105. Security Risk 관리

중요 위험을 별도 표로 정리할 수 있다.

| Risk                | Asset        | Threat           | Impact   | Control           | Status |
| ------------------- | ------------ | ---------------- | -------- | ----------------- | ------ |
| Credential Theft    | User Account | Token 탈취         | High     | Token Policy      | Open   |
| Cross-Tenant Access | Tenant Data  | Authorization 오류 | Critical | Tenant Isolation  | Draft  |
| File Upload Attack  | Server       | Malicious Upload | High     | Upload Validation | Draft  |

Risk Level을 근거 없이 지나치게 세밀하게 계산하지 않는다.

---

# 106. Deliverables

반드시 다음 문서를 생성 또는 수정한다.

```text
docs/security/
    security-policy.md
    authentication.md
    authorization.md
    network-security.md
    secrets-management.md
```

---

# 107. 권장 추가 Deliverables

프로젝트 규모가 크거나 보안 요구사항이 중요한 경우 다음 파일도 작성한다.

```text
docs/security/
    application-security.md
    data-security.md
    device-security.md
    api-security.md
    audit-policy.md
    compliance.md
    threat-model.md
    security-traceability.md
    assumptions.md
    open-questions.md
```

---

# 108. security-policy.md 권장 구조

```markdown
# Security Policy

## 1. Purpose

## 2. Scope

## 3. Security Principles

## 4. Protected Assets

## 5. Actors

## 6. Trust Boundaries

## 7. Authentication Policy

## 8. Authorization Policy

## 9. Network Security Policy

## 10. Application Security Policy

## 11. Secret Management Policy

## 12. Data Security Policy

## 13. Device Security Policy

## 14. Audit Policy

## 15. Logging & Monitoring

## 16. Backup Security

## 17. Compliance & Privacy

## 18. Security Testing

## 19. Exceptions

## 20. Open Questions
```

---

# 109. authentication.md 권장 구조

```markdown
# Authentication

## 1. Overview

## 2. Identity Types

### Human User
### Administrator
### Device
### Internal Service
### External System

## 3. Login Method

## 4. Credential Policy

## 5. Password Policy

## 6. MFA

## 7. Session Policy

## 8. Token Policy

## 9. Device Authentication

## 10. Service Authentication

## 11. Credential Revocation

## 12. Account Recovery

## 13. Security Tests

## 14. Open Questions
```

---

# 110. authorization.md 권장 구조

```markdown
# Authorization

## 1. Overview

## 2. Authorization Model

## 3. Roles

## 4. Permissions

## 5. Permission Matrix

## 6. Resource Ownership

## 7. Tenant Isolation

## 8. Administrator Permissions

## 9. Device Permissions

## 10. Service Permissions

## 11. Default Deny Policy

## 12. Authorization Tests

## 13. Open Questions
```

---

# 111. network-security.md 권장 구조

```markdown
# Network Security

## 1. Overview

## 2. Trust Boundaries

## 3. Network Zones

## 4. Public Exposure

## 5. Private Network

## 6. Firewall Policy

## 7. Port Exposure Policy

## 8. TLS Policy

## 9. VPN / Management Access

## 10. Database Network Access

## 11. Internal Service Traffic

## 12. Device Connectivity

## 13. External Integration

## 14. Open Questions
```

---

# 112. secrets-management.md 권장 구조

```markdown
# Secrets Management

## 1. Overview

## 2. Secret Types

## 3. Secret Storage

## 4. Secret Distribution

## 5. Environment Separation

## 6. Access Control

## 7. Rotation Policy

## 8. Revocation

## 9. Secret Logging Protection

## 10. Certificate Management

## 11. Device Credential Management

## 12. Backup Credential

## 13. Incident Response

## 14. Open Questions
```

---

# 113. Security Policy Summary Table

`security-policy.md` 상단에 다음 형태의 Summary를 작성한다.

| ID            | Category       | Policy                | Priority | Related Requirement | Status |
| ------------- | -------------- | --------------------- | -------- | ------------------- | ------ |
| SEC-AUTHN-001 | Authentication | 보호 API는 인증 필요         | Must     | NFR-SEC-001         | Draft  |
| SEC-AUTHZ-001 | Authorization  | Resource Ownership 검증 | Must     | NFR-SEC-002         | Draft  |
| SEC-NET-001   | Network        | DB Internet 직접 노출 금지  | Must     | NFR-SEC-003         | Draft  |
| SEC-DATA-001  | Data           | 민감 통신 암호화             | Must     | NFR-SEC-004         | Draft  |

---

# 114. Authentication Matrix

가능하면 다음 표를 작성한다.

| Actor            | Authentication Required | Credential Type    | Session/Token | MFA |
| ---------------- | ----------------------- | ------------------ | ------------- | --- |
| User             | Yes                     | TBD                | TBD           | TBD |
| Administrator    | Yes                     | TBD                | TBD           | TBD |
| Device           | Yes                     | Device Credential  | N/A/TBD       | N/A |
| Internal Service | Yes/TBD                 | Service Credential | TBD           | N/A |

---

# 115. Authorization Matrix

예:

| Actor         | Resource         | Read | Create |  Update | Delete | Special Action |
| ------------- | ---------------- | ---: | -----: | ------: | -----: | -------------: |
| Owner         | Own Device       |  Yes |    TBD |     Yes |    TBD |        Command |
| Installer     | Installed Device |  Yes |    Yes | Limited | No/TBD |      Provision |
| Administrator | All Device       |  Yes |    Yes |     Yes |    Yes |            All |

미확정 권한은 임의로 채우지 않고 TBD로 둔다.

---

# 116. Network Exposure Matrix

예:

| Component          |  Public | Private | Management Only | TLS Required |
| ------------------ | ------: | ------: | --------------: | -----------: |
| Web Entry Point    |     Yes |      No |              No |          Yes |
| Backend Public API | Yes/TBD |     Yes |              No |          Yes |
| Database           |      No |     Yes |              No | Internal/TBD |
| Monitoring         |      No |     Yes |             Yes |          TBD |

---

# 117. Secret Inventory

예:

| Secret            | Owner       | Used By        | Storage | Rotation | Logging |
| ----------------- | ----------- | -------------- | ------- | -------- | ------- |
| DB Password       | Backend     | Backend        | TBD     | TBD      | Never   |
| JWT Signing Key   | Auth        | Backend        | TBD     | TBD      | Never   |
| Device Credential | Device      | Device/Backend | TBD     | TBD      | Never   |
| API Key           | Integration | Backend        | TBD     | TBD      | Mask    |

---

# 118. Audit Matrix

예:

| Event             | Actor      | Resource | Result       |           Audit Required |
| ----------------- | ---------- | -------- | ------------ | -----------------------: |
| Login             | User       | Account  | Success/Fail |                      Yes |
| Permission Change | Admin      | User     | Success/Fail |                      Yes |
| Device Command    | User/Admin | Device   | Success/Fail |                      Yes |
| Data Modification | User       | Resource | Success/Fail | Depending on sensitivity |
| Secret Change     | Operator   | Secret   | Success/Fail |                      Yes |

---

# 119. 작업 순서

다음 순서로 작업한다.

```text
Step 1
Product / Use Case / Scenario / Requirement / Feature / Domain 문서를 분석한다.

Step 2
보호 대상 Asset을 식별한다.

Step 3
Actor와 Identity Type을 식별한다.

Step 4
Trust Boundary를 정의한다.

Step 5
주요 Threat를 식별한다.

Step 6
Authentication 정책을 정의한다.

Step 7
Authorization Model과 Permission을 정의한다.

Step 8
Resource Ownership과 Tenant Isolation을 정의한다.

Step 9
Network Exposure와 Trust Zone을 정의한다.

Step 10
Application Security 정책을 정의한다.

Step 11
Secret Inventory와 Secret Management 정책을 정의한다.

Step 12
Sensitive Data를 식별하고 Data Protection 정책을 정의한다.

Step 13
Device Security 정책을 정의한다.

Step 14
Audit Event와 Retention Requirement를 정의한다.

Step 15
Logging / Monitoring / Alert 요구사항을 정의한다.

Step 16
Compliance / Privacy 요구사항을 확인한다.

Step 17
Security Test Requirement를 정의한다.

Step 18
Security Policy와 기존 Requirements / Features / Domain을 연결한다.

Step 19
Architecture에서 결정해야 할 Security Decision을 분리한다.

Step 20
Open Question / Assumption / Risk를 보고한다.
```

---

# 120. Definition of Done

다음 조건을 모두 검토해야 Security & Compliance Design을 완료할 수 있다.

```text
[ ] Product Definition을 검토했다.
[ ] Scope를 검토했다.
[ ] Glossary를 검토했다.
[ ] Use Cases를 검토했다.
[ ] Scenarios를 검토했다.
[ ] Functional Requirements를 검토했다.
[ ] Non-Functional Requirements를 검토했다.
[ ] Functional Specification을 검토했다.
[ ] Domain Model을 검토했다.
[ ] Database Model을 검토했다.

[ ] 보호해야 할 Asset을 식별했다.
[ ] Security Actor를 식별했다.
[ ] Trust Boundary를 정의했다.
[ ] 주요 Threat를 검토했다.

[ ] Human Authentication을 정의했다.
[ ] Administrator Authentication을 검토했다.
[ ] Device Authentication을 정의했다.
[ ] Service Authentication을 검토했다.

[ ] Credential 정책을 정의했다.
[ ] Password 정책을 검토했다.
[ ] MFA 필요 여부를 검토했다.
[ ] Session 정책을 검토했다.
[ ] Token 정책을 검토했다.
[ ] Credential Rotation / Revocation을 검토했다.

[ ] Authorization Model을 정의했다.
[ ] Role을 정의했다.
[ ] Permission Matrix를 작성했다.
[ ] Resource Ownership을 정의했다.
[ ] Tenant Isolation을 검토했다.
[ ] Default Deny 원칙을 적용했다.

[ ] Public Exposure를 정의했다.
[ ] Private Network 대상을 정의했다.
[ ] Firewall 정책을 정의했다.
[ ] Port Exposure 정책을 정의했다.
[ ] TLS 요구사항을 정의했다.
[ ] Management Access를 검토했다.

[ ] Input Validation 정책을 정의했다.
[ ] SQL Injection Protection을 검토했다.
[ ] XSS Protection을 검토했다.
[ ] CSRF Protection을 검토했다.
[ ] Rate Limiting을 검토했다.
[ ] File Upload Validation을 검토했다.
[ ] Error Information Exposure를 검토했다.

[ ] Secret Inventory를 작성했다.
[ ] Source Code Secret 금지 정책을 정의했다.
[ ] Secret Storage 요구사항을 정의했다.
[ ] Rotation 정책을 검토했다.
[ ] Secret Logging 방지 정책을 정의했다.

[ ] Sensitive Data를 식별했다.
[ ] Encryption in Transit을 정의했다.
[ ] Encryption at Rest 필요성을 검토했다.
[ ] Sensitive Data Masking을 검토했다.
[ ] Backup Encryption을 검토했다.

[ ] Audit 대상 Event를 정의했다.
[ ] Login Audit를 정의했다.
[ ] Permission Change Audit를 정의했다.
[ ] Admin Action Audit를 정의했다.
[ ] Data Modification Audit를 검토했다.
[ ] Device Command Audit를 정의했다.

[ ] Audit Log 보호 정책을 검토했다.
[ ] Audit Retention을 검토했다.

[ ] Security Monitoring 대상 Event를 정의했다.
[ ] Security Alert 후보를 정의했다.

[ ] Privacy / Compliance Requirement를 검토했다.
[ ] Data Retention과 보안 정책이 일치하는지 확인했다.
[ ] Data Deletion 정책을 검토했다.

[ ] Security Test Requirement를 정의했다.
[ ] Negative Test Case를 정의했다.

[ ] Security NFR과 Security Policy를 연결했다.
[ ] Security Policy와 Feature를 연결했다.
[ ] Security Policy와 Domain / Data Model을 연결했다.

[ ] Architecture Decision과 Security Requirement를 구분했다.
[ ] 특정 제품을 근거 없이 선택하지 않았다.
[ ] 불명확한 정책을 임의로 확정하지 않았다.

[ ] TBD를 기록했다.
[ ] Open Question을 기록했다.
[ ] Assumption을 기록했다.
[ ] 주요 Security Risk를 기록했다.
```

---

# 121. 금지 사항

Security & Compliance Design 단계에서는 별도 지시가 없는 한 다음을 수행하지 않는다.

```text
Authentication Library 구현

JWT Code 작성

OAuth Provider 설치

Firewall 실제 설정

iptables / nftables 설정

VPN 설치

Reverse Proxy 설치

Certificate 발급

Vault 설치

Secret 생성

Database Encryption 실제 구성

Source Code 수정

API 구현

CI/CD 설정

Production Server 변경

Penetration Test 실행
```

현재 단계는 **정책과 요구사항을 정의하는 단계**이다.

---

# 122. 특히 금지할 설계 방식

다음과 같이 단순히 기술 이름만 나열하고 작업을 완료하지 않는다.

잘못된 예:

```text
Authentication: JWT
Authorization: RBAC
Network: TLS
Secret: Vault
```

대신 최소한 다음을 설명해야 한다.

```text
어떤 Actor에게 적용되는가?

어떤 Resource를 보호하는가?

어떤 행동을 허용하는가?

언제 Credential이 만료되는가?

권한은 어디에서 검증해야 하는가?

어떤 Network 경계를 보호하는가?

어떤 Secret을 관리하는가?

어떤 Action을 Audit해야 하는가?
```

---

# 123. 핵심 작성 원칙

항상 다음 원칙을 따른다.

```text
보안은 Architecture보다 먼저 정의한다.

Authentication과 Authorization을 구분한다.

사용자와 Device Authentication을 구분한다.

내부 Network도 자동으로 신뢰하지 않는다.

기본 정책은 Default Deny이다.

권한은 Server Side에서 검증한다.

Resource Ownership을 명시한다.

Multi-Tenant 시스템에서는 Tenant Isolation을 명시한다.

Secret은 Source Code에 저장하지 않는다.

Secret은 Log에 기록하지 않는다.

민감 데이터의 Network 전송은 보호한다.

Backup도 운영 Data와 동일하게 보호한다.

Audit Log와 일반 Application Log를 구분한다.

관리자 행동과 권한 변경은 Audit 대상으로 검토한다.

Device Command는 보안상 중요한 Operation으로 취급한다.

Client가 보내는 Resource ID를 권한의 근거로 신뢰하지 않는다.

Input은 항상 외부 입력으로 간주하고 검증한다.

File Upload는 별도의 공격면으로 취급한다.

보안 정책은 측정 및 테스트 가능해야 한다.

보안 요구사항과 Architecture 기술 선택을 혼합하지 않는다.

확정되지 않은 기술은 TBD로 남긴다.

근거 없는 Token Lifetime이나 Password 정책 값을 생성하지 않는다.

기존 Requirements와 모순되는 정책을 임의로 만들지 않는다.

NFR → Security Policy → Architecture → Test의 추적성을 유지한다.
```

---

# 124. 작업 완료 보고

작업 완료 후 다음 형식으로 보고한다.

```text
Security & Compliance Design 완료

Security Context
- Protected Assets:
- Security Actors:
- Trust Boundaries:
- Identified Risks:

Authentication
- Human Authentication:
- Administrator Authentication:
- Device Authentication:
- Service Authentication:
- MFA:
- Session Policy:
- Token Policy:

Authorization
- Roles:
- Permissions:
- Resource Ownership:
- Tenant Isolation:
- Privileged Roles:

Network Security
- Public Components:
- Private Components:
- Firewall Policies:
- TLS Requirements:
- Management Access:
- Port Exposure:

Application Security
- Input Validation:
- Injection Protection:
- XSS:
- CSRF:
- Rate Limiting:
- File Upload Security:
- Error Handling:

Secrets
- Secret Types:
- Storage Policy:
- Rotation:
- Revocation:
- Logging Protection:

Data Security
- Sensitive Data:
- Encryption in Transit:
- Encryption at Rest:
- Masking:
- Backup Security:

Audit
- Login:
- Permission Change:
- Admin Action:
- Data Modification:
- Device Command:
- Audit Retention:

Security Monitoring
- Monitoring Events:
- Alert Candidates:

Compliance
- Privacy Requirements:
- Data Retention:
- Data Deletion:
- External Compliance:

Security Testing
- Authentication Tests:
- Authorization Tests:
- Tenant Isolation Tests:
- Application Security Tests:
- Negative Tests:

Traceability
- Security NFR Coverage:
- Feature Coverage:
- Domain/Data Coverage:
- Missing Security Requirements:

Open Questions
- 총 개수:

Assumptions
- 총 개수:

Security Risks
- Critical:
- High:
- Medium:
- Low/TBD:

생성/수정 파일
- docs/security/security-policy.md
- docs/security/authentication.md
- docs/security/authorization.md
- docs/security/network-security.md
- docs/security/secrets-management.md
- ...
```

Security 정책이 충분히 정의되지 않아 Architecture 설계를 진행할 경우 보안 결정이 추측에 의존하게 되는 항목이 있다면 이를 명확하게 보고한다.