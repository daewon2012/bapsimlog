# 용량 (Capacity)

- 작성 : TASK-00000012 (2026-12-12)
- 입력 : WA-34 (가입 1,000명, 동시 50명, Host 1대), WA-36 (사진 긴 변 1,600px JPEG, 최대 5MB), deployment-architecture.md (권장 시작값 2 vCPU / 4GB RAM / 데이터 Disk 100GB 이상), NFR-SCALE-001·002, NFR-OBS-004
- `compose.yaml`은 Compose v1 호환 때문에 `deploy.resources`(CPU·Memory 상한)를 쓰지 않는다. 자원은 Host 단위로 본다.

## 1. 자원별 확인 방법과 기준

| 자원 | 확인 방법 | 정상 | 경고 | 위험 | 판단 |
|---|---|---|---|---|---|
| Host Disk (`DEPLOY_DIR`) | `status.sh` `disk (DEPLOY_DIR)`, `healthcheck` `disk.deploy` | 70% 미만 | 70% 이상 | 80% 이상 | 2절 정리 → 3절 증설 |
| Backup Disk (`OPS_BACKUP_DIR`) | `disk.backup` | 70% 미만 | 70% 이상 | 80% 이상 | 같음 |
| Container Memory | `status.sh` (`docker stats` MemPerc, Host 전체 대비) | 합계 70% 미만 | 합계 70% 이상 (주간 확인 2회 연속) | OOM 발생 (`OOMKilled=true`) | 3절 |
| Container CPU | `status.sh` CPUPerc (`docker stats`는 순간값) | 평소 50% 미만 | 주간 확인에서 80% 이상 2회 | 응답 지연 경고와 동시 | 3절 |
| Host Memory·Swap | Host `free -m` | Swap 사용 0 ~ 100MB | Swap 500MB 이상 | Swap 증가 지속 + OOM | 3절 |
| Database 크기 | `status.sh` `database_size_mb` | - | 직전 달 대비 2배 | - | 원인 확인 (Audit·Job 정리 동작 여부) |
| Meal Photo 크기 | `status.sh` `meal_photos_mb` | - | 4절 예상의 150% 초과 | - | 4절 재계산 |
| Database 연결 | [incident-response.md](incident-response.md) 4절 연결 수 Query | 30 미만 | 80 이상 (`max_connections` 100 기본) | `too many connections` | Pool 설정 TASK |

## 2. 정리 (증설 전에 먼저)

| 순서 | 대상 | 명령 | 회수 예상 |
|---|---|---|---|
| 1 | 오래된 Backup·`*.partial` | `$OPS/cleanup.sh --env "$ENV_FILE" --backups` | 보관 14일 초과분 |
| 2 | dangling Image | `$OPS/cleanup.sh --env "$ENV_FILE" --images` | 수백 MB ~ 수 GB |
| 3 | 오래된 Release (`KEEP_RELEASES` 초과) | `./src/deploy/cleanup.sh --env "$ENV_FILE"` | Release당 약 300MB |
| 4 | 운영 Log 회전 | `$OPS/cleanup.sh --env "$ENV_FILE" --logs` | 수십 MB |
| 5 | 행 없는 사진 파일 | `$OPS/ops.sh --env "$ENV_FILE" photo-reconcile --delete-orphan-files` (**데이터 변경**) | 실측 |
| 6 | Docker Build Cache (Host에서 Build하지 않으므로 보통 0) | Host `docker builder prune -f` | - |

- Backup 보관 기간(14일, WA-35)과 사진 Backup 포함 여부(Q-80)는 용량 때문에 임의로 줄이지 않는다. 줄여야 하면 사용자 결정으로 바꾼다.

## 3. 증설 판단

| 조건 | 판단 | 조치 (사용자 결정) |
|---|---|---|
| 정리 후에도 Disk 70% 이상, 또는 4절 예상으로 3개월 안에 80% 도달 | Disk 증설 | Host Disk 확장 또는 Backup 디렉터리를 별도 Disk로 (`OPS_BACKUP_DIR` 변경, [runbook-config-change.md](runbook-config-change.md) 3절) |
| Memory 경고 2주 연속 또는 OOM 1회 | Memory 증설 | Host 사양 상향 (재부팅 포함 → [runbook-start-stop.md](runbook-start-stop.md) 5절) |
| CPU 경고 2주 연속, `health.public` 지연 경고가 같은 시간대에 반복 | CPU 증설 또는 api Worker 수 조정 TASK | 사양 상향 |
| 가입 User 1,000명 초과 또는 동시 50명 초과 예상 | 규모 재검토 (WA-34 범위 밖) | 성능 측정 TASK ([docs/deploy/stability-test.md](../deploy/stability-test.md)) |

## 4. 데이터 증가 추정과 Disk 산정

추정 입력 (가정, 실측으로 매월 갱신) :

| 항목 | 가정값 | 근거 |
|---|---|---|
| 사진 1장 크기 | 평균 0.4MB (긴 변 1,600px JPEG) | WA-36 (최대 5MB) |
| 하루 사진 수 | 활동 User 200명 × 2장 = 400장 | WA-34 가입 1,000명 중 20% 매일 사용 (가정) |
| 하루 사진 증가 | 약 160MB → **월 약 5GB, 연 약 58GB** | 위 곱 |
| Database | 연 1 ~ 3GB (식사 기록·Audit 1년) | 행 수 추정, 실측으로 갱신 |
| Image·Release·Log | 약 10GB 고정 | Release 3개 + Container Log 50MB × 4 |

Backup Disk 산정 (사진 포함, 7일 전체 + 증분, 보관 14일) :

- 보관 중인 사진 Backup ≈ 전체 2 ~ 3개 + 증분 ≈ **사진 용량 P × 3**
- Database Backup ≈ 압축 Dump D' × 14 (custom 형식은 압축, 보통 원본의 20 ~ 40%)
- 같은 Disk에 둘 때 필요 Disk ≈ **P × 4 + D + D' × 14 + 10GB**, 이 값이 Disk의 70% 이하가 되어야 한다

| 시점 (가정) | P | D | 필요 Disk (같은 Disk) |
|---|---|---|---|
| 3개월 | 15GB | 0.5GB | 약 72GB |
| 6개월 | 30GB | 1GB | 약 135GB |
| 12개월 | 58GB | 2GB | 약 252GB |

- 권장 시작값 100GB Disk는 **약 3개월** 안에 70%(70GB)에 도달할 수 있다 (가정 기준). 첫 달 실측 후 증설 시점을 다시 계산한다. Backup을 별도 Disk·Host 밖 저장소로 옮기면 운영 Disk는 P + D + 10GB만 필요하다.

## 5. 추세 기록 (월 1회)

| Step | 실행 위치 | 명령 | 예상 결과 / 판정 | 실패 시 |
|---|---|---|---|---|
| 1 | 개발 PC | `$OPS/status.sh --env "$ENV_FILE"` | `disk`, `database_size_mb`, `meal_photos_mb`, `docker stats` 값 | - |
| 2 | 개발 PC | `$OPS/ops.sh --env "$ENV_FILE" record capacity "disk=<%> backup_disk=<%> db=<MB> photos=<MB> mem=<%>"` | `기록 : capacity` | - |
| 3 | 개발 PC | 직전 달 기록과 비교 (`grep capacity src/.ops-log/operations-<환경>.jsonl`) → 4절 표의 가정값 갱신 | 3개월 안 80% 도달 예상이 없음 | 3절 증설 판단 |
