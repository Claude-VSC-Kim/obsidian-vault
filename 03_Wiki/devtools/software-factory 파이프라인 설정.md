---
created: 2026-11-25
status: 승인 대기
security: 일반
status_updated: 2026-12-22
tags: [devtools, hermes, kanban, wsl2]
---

# software-factory 파이프라인 설정 (setup_factory.sh 분해)

- 상위 카테고리: [[devtools]]
- 템플릿: [[일반 노트 템플릿]] (보관: [[99_Templates]])
- 상태·보안 규칙: [[옵시디언 볼트|볼트 운영 규칙]]
- 실행 파일: `assets/setup_factory.sh` (원본: `~/hermes-workspace/setup_factory.sh`) — **Docker/컨테이너 모드 레거시**
- 관련: [[Hermes 게이트웨이 운영]], [[Docker-제거-검토]], [[WSL2 서비스 인벤토리]]

## 개요

`hermes` 컨테이너/호스트 Docker 환경에서 PM 리드 + 온디맨드 Designer/Architect/Dev/QA 파이프라인을 구축/갱신하는 bash 스크립트. 프로필 5개, SOUL.md, 공용 템플릿 스킬, Kanban 보드/권한 설정을 처리한다. 2026-12-11에 라이트/표준/복잡 모드와 PM 직접 작업 허용으로 갱신했고, 2026-12-15에 실행 환경 자동 감지(컨테이너 직접/호스트 `docker exec`)와 `--check`/`--profile-pr`를 지원했다.

> **2026-12-22 현재:** Hermes는 WSL2 네이티브(`hermes-gateway.service`, `~/.hermes`)로 전환됐다. 이 스크립트의 자동 감지는 컨테이너/호스트 Docker 모드용이라 네이티브에서는 실행되지 않는다(에러 종료). 과거 적용 기록/레거시로 보고, 현재 환경에서 재실행하지 않는다.

실행: 컨테이너/호스트 Docker 모드에서 `./setup_factory.sh` (컨테이너 이름 변경 시 `CONTAINER=이름 ./setup_factory.sh`)
전제: 실행 중인 `hermes` 컨테이너 또는 접근 가능한 Docker 데몬. 없으면 즉시 에러 종료(`set -euo pipefail`).
재실행: 기존 프로필은 설명만 갱신되고 SOUL.md·스킬은 덮어쓰인다(파괴적 재실행 가능). 백업 후 실행 권장.

## 현재 네이티브 환경 확인 (2026-12-22)

```bash
hermes profile list
ls ~/.hermes/profiles
ls ~/.hermes/profiles/pm/SOUL.md
hermes kanban boards list
hermes config get kanban.orchestrator_profile
```

- 프로필/SOUL/스킬/Kanban은 이미 네이티브 `~/.hermes/profiles`와 `~/.hermes/config.yaml`에 적용돼 있다.
- 갱신이 필요하면 이 스크립트를 실행하지 말고, 스크립트의 heredoc 내용을 `~/.hermes/profiles/<이름>/SOUL.md`에 반영하거나 네이티브 지원 버전으로 별도 작성/테스트한다.
- `setup_factory.sh`는 Docker 소켓/컨테이너 전제라 네이티브에서 `MODE`를 잡을 수 없다. 억지로 `MODE=host`로 실행하면 실패한다.

## 1단계 — 프로필 생성

`create_profile()` 함수로 5개 프로필을 생성. 기존 프로필은 설명만 갱신(`profile describe --text`),
없으면 `hermes profile create <이름> --clone --description`으로 클론 생성.

| 프로필 | 역할 | 추가 설정 |
|---|---|---|
| pm | 리드/오케스트레이터. 라이트 작업은 직접, 복잡/전문 영역은 필요시에만 dev/designer/architect/qa 호출. PRD/AC/통합/최종 판정 소유 | `delegation.max_concurrent_children 4` |
| designer | PRD/AC 기반 유저 플로우/UX/디자인 토큰/상태별 화면을 `DESIGN_SPEC.md`로 설계. 앱 코드는 명시적 위임 시 최소 수정 | - |
| architect | 복잡한 설계/트레이드오프에서 기술 스택/시스템 구조/작업 분해 제안. 단순 작업에서는 생략 가능 | - |
| dev | 위임된 범위의 구현, 테스트/빌드 증거 남김. 범위 확장 금지 | `delegation.max_concurrent_children 3` |
| qa | pm이 모든 병합/작업 완료 후 호출. PRD/AC/ARCHITECTURE/TECH_STACK/설계 구조 대비 구현, 논리 버그, E2E 확인. 결함 리포트/반려. 수정은 작업자/소유자가 한다. 개발자/디자이너 자기 검수와 디자인 선택을 대체하지 않는다. | - |

## 2~3단계 — SOUL.md 작성

각 프로필의 SOUL.md를 heredoc으로 직접 적기. 컨테이너 기준 `/opt/data/profiles/<이름>/SOUL.md`, 네이티브 기준 `~/.hermes/profiles/<이름>/SOUL.md`. 공통 구조:

```
# Role: <역할명>
## Workflow   — 단계별 작업 절차 (문서 경로·kanban 도구 호출 순서·작업 모드 명시)
## Constraints — 금지사항/경계 (범위 확장, 프로덕션/비밀, 독립 검증 등)
```

핵심 제약 요약:
- **pm**: 기본은 리드/검증. 작은/저위험/단일 파일 작업은 직접 가능. 대규모 구현/전문 영역은 위임. 프로덕션/비밀/되돌리기 어려운 작업 직접 변경 금지. 리서치는 필요할 때만 2~3개 병렬.
- **designer**: 기본적으로 앱 코드 수정 금지. 명시적 위임이 있는 최소 설정/문서 수정만. 범위 확장/구현 범위 침범 금지.
- **architect**: 복잡한 설계/트레이드오프에 참여, 단순 작업에서는 생략 가능. 오버엔지니어링/비즈니스 로직 전체 구현 금지.
- **dev**: 위임된 범위만 구현. 범위 밖 수정 금지. 테스트/빌드 증거 없이 완료 보고 금지. 비밀키 하드코딩 금지.
- **qa**: pm이 모든 병합/작업 완료 후 호출하는 독립 검증 프로필. PRD/AC/ARCHITECTURE/TECH_STACK/설계 구조 대비 구현, 논리 버그, E2E를 확인한다. 수정은 작업자/소유자가 한다. 개발자/디자이너 자기 검수와 디자인 선택을 대체하지 않는다. 실패 시 반려.
- 검증 프로필/에이전트 시점: 작업 중 테스트는 구현 확인용이고 검증 프로필/에이전트 호출이 아니다. 검증 프로필/에이전트는 pm이 모든 병합/작업 완료 후 호출한다. 저위험은 생략 가능해도 최종 diff/AC/핵심 회귀 확인은 남긴다.
- 각 SOUL.md에 Kanban 규칙 포함: `kanban_show` → 진행 `kanban_comment` → 완료 `kanban_complete`, 확인 필요 `kanban_block`, 결함 시(qa) `kanban_request_changes`.
- 작업 모드: 카드에 `light`/`standard`/`complex` 표시가 있으면 따르고, 없으면 pm이 판단한다. 병렬은 독립적일 때만, 파일 소유권/워크트리를 분리한다.

## 4단계 — 공용 템플릿 스킬 배포

`software-factory-templates` 스킬을 pm 프로필에 생성하고 designer/architect/dev/qa에 복사.
스킬 내용 = 표준 문서 양식 5종:

1. `docs/PRD.md` — 목표, 리서치 요약, MVP 기능(F1, F2) + 테스트 가능한 완료 기준(AC), 제외 범위
2. `docs/DESIGN_SPEC.md` — 유저 플로우, 디자인 토큰, 4상태 정의, CLI UX 규칙
3. `docs/TECH_STACK.md` — 후보 A vs B 비교표 + 최종 선택 이유, 트레이드오프
4. `docs/ARCHITECTURE.md` — 데이터 흐름, 디렉터리 구조(필요한 수준), DB/API 명세, 작업 분해 목록
5. `docs/QA_REPORT.md` — PASS/FAIL 판정, 실행 검증 명령어, AC 대조 결과, 결함 리포트

## 5단계 — Kanban 보드 및 권한 설정

```bash
hermes kanban init
hermes kanban boards create software-factory --name "Software Factory" \
  --description "PM 리드 + 온디맨드 Designer/Architect/Dev/QA (라이트/표준/복잡)" --switch
# (이미 있으면 switch만)

hermes config set kanban.orchestrator_profile pm      # 오케스트레이터 = pm
hermes config set kanban.default_assignee dev         # 구현 카드 기본 담당
hermes config set kanban.max_in_progress 2            # 동시 진행 카드 최대 2
hermes config set kanban.max_in_progress_per_profile 1 # 프로필당 1
hermes config set kanban.failure_limit 2              # 실패 2회면 중단
```

라이트 카드는 pm이 직접 처리/라우팅할 수 있다. `default_assignee dev`는 구현 카드 기준이며, 단순 카드는 pm이 판단/완료한다. 완료 후 `hermes profile list`로 생성 결과 출력.

## 작업 모드

| 모드 | 판단 기준 | 흐름 |
|---|---|---|
| 라이트 | 단일 파일/저위험/명확한 AC/빠른 피드백 | pm 직접 → 문서 확인 → 구현 → 브랜치에서 구현 확인용 좁은 테스트/린트/타입체크/코드 감사 → 통과 전 PR/보고(실패 시 같은 브랜치 재작업/재푸시). 검증은 모든 병합/작업 완료 후 필요시 전체/지정 영역 검증; 저위험이면 생략 가능해도 최종 diff/AC/핵심 회귀 확인은 유지 |
| 표준 | 여러 파일/기능/일부 설계 | pm 계획 → (필요 시) designer/architect → dev → pm 통합 → 병합/검증 → qa(필요시) |
| 복잡 | 다중 모듈/데이터/보안/마이그레이션/독립 병렬 | pm 계획 → architect/designer → dev 독립 워크스트림/워크트리 → pm 통합 → 병합/검증 → qa/리뷰(필요시) |

- 라우팅: 카드 라벨/설명에 모드가 있으면 따르고, 없으면 pm이 위험/경계/모호성/독립성/검증 난이도로 판단한다.
- 병렬은 독립적일 때만. 같은 파일 동시 수정 금지; 파일 소유권 분리 또는 워크트리 사용. 에이전트 팀은 워커 간 토론/조정이 필요할 때만.
- pm이 main을 소유하고 각 작업의 작업자(에이전트/페르소나/프로필)의 브랜치/worktree를 분리한다. 같은 파일/공유 상태는 순차/소유권 조정. PR 생성/갱신/리뷰 조정/병합/충돌 해결/롤백은 위임 상위 에이전트(통합 리드/디스패처)가 처리하고, 작업자는 코드/수정/재푸시/보고까지. 교차 통합/충돌/릴리스/보호 main/보안만 pm/리드/전담 integrator가 한다. pm이 디스패처면 일상 PR/병합을 매번 호출하지 말고, 작업자는 `merge-ready`/원장을 남긴다. PR 오류/버그로 병합 불가하면 상위 에이전트가 작업자에게 PR 반환 패킷을 보내고 작업자가 수정/재푸시한다. worktree는 정리한다. 지원/기본값: [[하네스와-워크트리-지원-매트릭스]].

## 주의사항

- 이 스크립트는 컨테이너 내부 경로를 `docker exec`으로 직접 적는다(Docker/호스트 Docker 모드). 네이티브 `~/.hermes/profiles`에는 그대로 맞지 않는다.
- 재실행 시 기존 프로필은 설명 갱신만 되고 SOUL.md·스킬은 덮어쓰인다(파괴적 재실행 가능).
- 파이프라인 운영 시 각 단계 완료 후 개발자님 리뷰 게이트 적용 권장
  ([[04_Archive/레슨런드/kanban-파이프라인-리뷰게이트-누락]]).
- PM 직접 작업도 구현 확인 테스트/증거와 검증 프로필/에이전트 호출을 구분한다. 브랜치/비밀·프로덕션 금지 규칙을 따른다.
- 2026-12-11 적용: 프로필 5개 SOUL/profile.yaml, setup_factory.sh/노트 갱신. 빈 보드 백업 후 보드 설명 새 문구로 재생성/확인.
- 2026-12-15: `setup_factory.sh`가 실행 환경 자동 감지(컨테이너 직접/호스트 docker exec), `--check`/`--profile-pr` 지원. `profile-pr` 스킬/스크립트를 각 프로필에 설치.
- 2026-12-22: 네이티브 전환. 이 스크립트는 Docker 모드 레거시로 표시. 네이티브 프로필은 `~/.hermes/profiles`에 유지.

## 관련 노트

- [[04_Archive/레슨런드/kanban-파이프라인-리뷰게이트-누락]] — 리뷰 게이트 누락 교훈
- [[Hermes 게이트웨이 운영]] — 네이티브 게이트웨이/경로
- [[에이전트 위임과 검증]] — 위임/검증 기준
- [[병합-소유자-컨텍스트-핸드오프]] — 병합 호출 주체/컨텍스트 핸드오프 교훈
- 데일리 기록: `01_Daily/2026-11-25.md` (포모도로 타이머 파이프라인 실행 사례)
