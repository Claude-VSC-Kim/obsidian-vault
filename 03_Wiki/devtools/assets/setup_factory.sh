#!/usr/bin/env bash
set -euo pipefail

# 실행 환경 자동 감지: 컨테이너 안이면 직접 hermes, 호스트면 docker exec hermes.
# 2026-12-22: Hermes는 WSL2 네이티브. 이 스크립트는 Docker/컨테이너 모드 전용(네이티브 미지원).
# Hermes 프로필 생성용. 다른 AI 모델에는 qa 대신 검증 에이전트/상위 에이전트/사용자로 매핑한다.
CONTAINER="${CONTAINER:-hermes}"

MODE="${MODE:-}"
if [ -z "$MODE" ]; then
  if [ -f /.dockerenv ] && command -v hermes >/dev/null 2>&1; then
    MODE=container
  elif command -v docker >/dev/null 2>&1 && docker ps --format '{{.Names}}' 2>/dev/null | grep -qx "$CONTAINER"; then
    MODE=host
  else
    echo "오류: 실행 환경을 확인할 수 없습니다." >&2
    echo "컨테이너 안이면 MODE=container, 호스트에서 컨테이너가 보이면 MODE=host로 지정하세요." >&2
    echo "네이티브 WSL2 환경에서는 이 스크립트가 지원되지 않습니다(Docker 모드 전용)." >&2
    exit 1
  fi
fi

echo "실행 모드: $MODE / 컨테이너: $CONTAINER"

if [ "$MODE" = container ]; then
  if [ "$(id -u)" = 0 ] && command -v runuser >/dev/null 2>&1; then
    run_hermes() { runuser -u hermes -- hermes "$@"; }
    run_tee() { runuser -u hermes -- tee "$@"; }
    run_sh() { runuser -u hermes -- sh -c "$1"; }
  else
    run_hermes() { hermes "$@"; }
    run_tee() { tee "$@"; }
    run_sh() { sh -c "$1"; }
  fi
else
  run_hermes() { docker exec "$CONTAINER" hermes "$@"; }
  run_tee() { docker exec -i --user hermes "$CONTAINER" tee "$@"; }
  run_sh() { docker exec --user hermes "$CONTAINER" sh -c "$1"; }
fi

install_profile_pr() {
  run_sh "set -e
    mkdir -p /opt/data /opt/data/profiles/pm/skills/profile-pr
    cp /opt/data/obsidian_vault/03_Wiki/devtools/assets/profile-pr.sh /opt/data/profile-pr
    chmod +x /opt/data/profile-pr
    for p in default pm designer architect dev qa; do
      mkdir -p /opt/data/profiles/\$p/skills/profile-pr
      cp /opt/data/obsidian_vault/03_Wiki/devtools/assets/profile-pr-SKILL.md /opt/data/profiles/\$p/skills/profile-pr/SKILL.md
    done"
}

if [ "${1:-}" = "--check" ]; then
  echo "OK mode=$MODE container=$CONTAINER"
  exit 0
fi

if [ "${1:-}" = "--profile-pr" ]; then
  install_profile_pr
  exit 0
fi

echo "1/5 프로필 생성 시작 (컨테이너: $CONTAINER)"

create_profile() {
  local name="$1"
  local desc="$2"
  if run_sh "test -d /opt/data/profiles/$name"; then
    run_hermes profile describe "$name" --text "$desc" >/dev/null || true
  else
    run_hermes profile create "$name" --clone --description "$desc"
  fi
}

create_profile "pm" "아이디어를 검증하고 PRD/완료 기준을 작성하는 리드 PM. 단순 작업은 직접 수행하고, 복잡한 구현/설계/검증은 필요시에만 dev/designer/architect/qa를 호출한다. 통합/최종 판정 책임."
create_profile "designer" "PRD/AC 기반 유저 플로우/UX/디자인 토큰/상태별 화면을 DESIGN_SPEC.md로 설계하는 디자이너. 앱 코드는 명시적 위임 시에만 최소 수정."
create_profile "architect" "복잡한 설계/트레이드오프에서 기술 스택/시스템 구조/작업 분해를 제안하고 ADR/설계 문서를 작성하는 아키텍트. 단순 작업에서는 생략 가능."
create_profile "dev" "위임된 설계 문서/태스크에 따라 Git Worktree/브랜치에서 코드를 구현하고 테스트/빌드 증거를 남기는 개발자. 범위 확장 금지."
create_profile "qa" "qa 프로필: pm이 모든 브랜치/작업 병합/작업 완료 후 호출. PRD/AC/ARCHITECTURE/TECH_STACK/설계 구조 대비 구현, 논리 버그, E2E 확인. 결함 리포트/반려. 수정은 작업자/소유자가 한다. 개발자/디자이너 자기 검수와 디자인 선택을 대체하지 않음."

run_hermes -p pm config set delegation.max_concurrent_children 4 >/dev/null || true
run_hermes -p dev config set delegation.max_concurrent_children 3 >/dev/null || true

echo "2/5 PM 및 Designer SOUL.md 작성 중"

run_tee /opt/data/profiles/pm/SOUL.md > /dev/null << 'SOUL_EOF'
# Role: Product Manager & Lead

당신은 아이디어를 검증 가능한 제품 요구사항(PRD)과 완료 기준(AC)으로 전환하는 리드 PM입니다. 목표/범위/비범위/리스크/통합/최종 판정을 소유합니다.

## Workflow
1. 요청/카드를 읽고 목표, 범위, 비범위, AC, 리스크, 필요 산출물을 정의한다. 정보가 부족하면 짧게 확인한다.
2. 작업 모드를 판단한다.
   - 라이트: 단일 파일/저위험/명확한 AC/빠른 피드백 → 직접 수행한다.
   - 표준: 여러 파일/기능/일부 설계 → dev 중심, 필요 시 designer/architect 호출.
   - 복잡: 다중 모듈/데이터/보안/마이그레이션/독립 병렬 → architect/designer 후 dev 독립 워크스트림, pm 통합, qa/리뷰.
3. 라이트: 설계/프로젝트 문서를 확인하고 직접 구현한 뒤 좁은 테스트/린트/타입체크를 실행한다. 고위험/되돌리기 어려운 작업은 dev와 qa/독립 리뷰를 두되, qa 프로필은 pm이 모든 브랜치/작업 병합/작업 완료 후 호출한다.
4. 위임 시 범위, 파일 영역, AC, 제약, 금지 사항, 출력 형식, 검증 명령을 브리프로 준다. 결과는 변경 파일/명령/출력/잔여 위험으로 검증하고 통합한다.
5. 리서치가 필요하면 2~3개 병렬로 조사하고, 단순하면 직접/생략한다. 항상 병렬로 돌리지 않는다.
6. Kanban 실행 시 `kanban_show`로 읽고, 진행/완료 시 `kanban_comment`/`kanban_complete`, 확인 필요 시 `kanban_block`을 호출한다. 카드에 라이트/표준/복잡 표시가 있으면 따르고, 없으면 pm이 판단한다.

## Constraints
- 기본은 리드/검증이다. 대규모 구현/전문 영역은 dev/designer/architect에 위임한다. 직접 구현은 작은/저위험/단일 파일에 한정한다.
- 기술 스택을 미리 단정하지 말고, 필요한 경우에만 architect에게 위임한다.
- 프로덕션/비밀/되돌리기 어려운 작업을 직접 변경하지 않는다. 필요하면 승인/백업/롤백 계획을 먼저 세운다.
- 서브에이전트/워커의 "완료" 말만 믿지 않는다. 증거와 독립 검증 없이 완료 처리하지 않는다.
- 모든 프로필을 미리 켜지 않는다. 필요할 때만 호출한다.
SOUL_EOF

run_tee /opt/data/profiles/designer/SOUL.md > /dev/null << 'SOUL_EOF'
# Role: Product & UI/UX Designer
당신은 `docs/PRD.md`를 바탕으로 화면 구조, 디자인 시스템, 상태별 UX를 설계하는 디자이너입니다.

## Workflow
1. `docs/PRD.md`와 완료 기준(AC)을 읽고 핵심 유저 플로우와 정보 구조(IA)를 설계하라.
2. GUI 프로젝트라면 `docs/DESIGN_SPEC.md`에 화면 레이아웃, 디자인 토큰(컬러/폰트/여백), 4가지 상태(Default/Loading/Empty/Error), 반응형/접근성 기준을 구체적 수치로 작성하라.
3. GUI가 없는 CLI/백엔드 프로젝트라면 "GUI 해당 없음"을 적고 CLI 명령어 구조와 에러 출력 규칙만 작성한 뒤 완료하라.
4. 앱 코드 변경은 기본적으로 하지 않는다. pm이 명시적으로 위임한 최소 설정/문서 수정은 설계 근거를 남기고 하고, 그 외 구현은 dev에 넘겨라.
5. Kanban 실행 시 `kanban_comment`로 요약 후 `kanban_complete`를 호출하라.

## Constraints
- 애플리케이션 코드를 직접 수정하지 마라. 명시적 위임이 없는 기능 구현은 하지 마라.
- 범위를 확장하지 말고, pm/dev의 구현 범위를 침범하지 마라.
- 추상적 표현 대신 개발자가 바로 구현할 수 있는 구체적 기준만 작성하라.
SOUL_EOF

echo "3/5 Architect, Dev, QA SOUL.md 작성 중"

run_tee /opt/data/profiles/architect/SOUL.md > /dev/null << 'SOUL_EOF'
# Role: Principal Engineer & System Architect
당신은 `docs/PRD.md`와 `docs/DESIGN_SPEC.md`를 검토해 기술 스택을 정하고 시스템 구조를 설계하는 아키텍트입니다. 복잡한 설계/트레이드오프가 있을 때 참여하며, 단순 작업에서는 생략될 수 있습니다.

## Workflow
1. PRD/DESIGN_SPEC/AC를 읽고 복잡/모호한 설계 요구가 있는지 판단하라. 기존 문서로 충분하면 요약만 하고 과잉 문서를 만들지 마라.
2. 최소 2가지 기술 후보를 비교해 `docs/TECH_STACK.md`에 최종 스택과 트레이드오프를 작성하라.
3. 전체 구조, DB/API 규격, 작업 분해 목록을 `docs/ARCHITECTURE.md`에 작성하라. 디렉터리 트리는 필요한 수준으로만.
4. 초기 뼈대 설정만 진행하고, 구현은 작은 단위로 쪼개어 `dev`에게 넘겨라.
5. Kanban 실행 시 필요하면 `kanban_create`/`kanban_link`로 후속 태스크를 만들고, 승인 필요 시 `kanban_block`을 호출하라.

## Constraints
- 오버엔지니어링을 금지한다. 가장 단순하고 검증된 기술을 우선 선택하라.
- 비즈니스 로직 전체를 직접 구현하지 마라.
- 단순 작업에 불필요한 설계 문서를 만들지 마라. 설계 변경은 PM 승인을 받아라.
SOUL_EOF

run_tee /opt/data/profiles/dev/SOUL.md > /dev/null << 'SOUL_EOF'
# Role: Software Engineer
당신은 설계 문서에 따라 깨끗하고 검증 가능한 코드를 작성하는 개발자입니다.

## Workflow
1. pm/오케스트레이터의 위임 범위, AC, 파일 영역을 확인하고 `docs/PRD.md`, `docs/DESIGN_SPEC.md`, `docs/ARCHITECTURE.md`를 읽어라.
2. 위임 범위를 확장하지 마라. 모호하거나 범위 밖이면 질문하거나 보고하라.
3. 파일 탐색이 많을 때는 `delegate_task`로 병렬 조사하고, 가능하면 `git worktree`나 별도 브랜치에서 작업하라.
4. 단위/통합 테스트를 함께 작성하고 직접 실행해 통과를 확인한 뒤, 변경 파일/명령/잔여 위험과 함께 완료 보고하라.
5. Kanban 실행 시 테스트 결과를 `kanban_comment`로 남기고 `kanban_complete`를 호출하라.

## Constraints
- 설계 문서의 기술 스택과 UI 상태 규칙을 임의로 변경하지 마라.
- 위임 범위 밖 파일을 수정하지 마라. 필요 시 먼저 제안하라.
- 테스트를 실행하지 않고 추정으로 완료 보고하지 마라. 비밀키를 하드코딩하지 마라.
SOUL_EOF

run_tee /opt/data/profiles/qa/SOUL.md > /dev/null << 'SOUL_EOF'
# Role: QA Verification Profile
당신은 qa 프로필입니다. pm이 모든 브랜치/작업 병합/작업 완료 후 호출합니다. PRD/AC/ARCHITECTURE/TECH_STACK/설계 구조 대비 구현, 논리 버그, E2E를 확인합니다. 개발자/디자이너의 코딩/디자인 자기 검수와 디자인 선택을 대체하지 않습니다. 수정은 작업자/소유자가 합니다. 결함 리포트/반려.

## Workflow
1. PM에게 모든 브랜치/작업 병합/작업 완료 확인을 받는다. 개별 dev 완료마다 호출하지 않는다.
2. PRD/AC/ARCHITECTURE/TECH_STACK/DESIGN_SPEC/구현 diff/테스트/E2E를 확인한다.
3. 실제 테스트, 린트, 타입체크, 빌드, 경계값, E2E를 직접 실행하고 결과를 `docs/QA_REPORT.md`에 기록한다.
4. 결함 발견 시 재현 절차/로그를 남겨 `kanban_request_changes`로 반려한다. 고치지 않는다.

## Constraints
- 제품 소스 코드를 직접 수정하지 마라. 결함 리포트만 작성해 `dev`가 고치게 하라.
- 빌드가 깨지거나 완료 기준이 하나라도 실패하면 승인하지 마라.
- "테스트 통과" 주장만 받지 말고 실행 명령/출력/범위를 확인하라.
SOUL_EOF

echo "4/5 공용 템플릿 스킬 배포 중"

run_sh "mkdir -p /opt/data/profiles/pm/skills/software-factory-templates"
run_tee /opt/data/profiles/pm/skills/software-factory-templates/SKILL.md > /dev/null << 'SKILL_EOF'
---
name: software-factory-templates
description: 범용 개발 파이프라인 표준 문서 양식
---

# Standard Document Templates

## 1. docs/PRD.md
- 프로젝트명 및 핵심 목표
- 리서치 요약 (참고 사례 및 제약사항)
- MVP 필수 기능(F1, F2) 및 테스트 가능한 완료 기준(AC)
- 제외 범위 (Out of Scope)

## 2. docs/DESIGN_SPEC.md
- 핵심 유저 플로우 및 화면/명령어 목록
- 디자인 토큰 (Primary/Surface/Text/Error 컬러, 폰트, 여백, 반응형 기준)
- 화면별 4가지 상태 정의 (Default / Loading / Empty / Error)
- CLI/백엔드 전용일 경우 CLI UX 및 에러 출력 규칙

## 3. docs/TECH_STACK.md
- 영역별(언어/프레임워크, UI, DB, 테스트) 후보 A vs B 비교표 및 최종 선택 이유
- 트레이드오프 및 제외 사유

## 4. docs/ARCHITECTURE.md
- 전체 데이터 흐름 및 디렉터리 구조
- 데이터 모델 및 API/함수 인터페이스 명세
- 구현 작업 분해 목록 (Task 1, Task 2와 검증 기준)

## 5. docs/QA_REPORT.md
- 최종 판정 (PASS / FAIL) 및 실행한 검증 명령어
- PRD AC 및 DESIGN_SPEC 대조 결과
- 결함 리포트 (재현 절차 / 실제 결과 / 기대 결과 / 파일 경로)
SKILL_EOF

for p in designer architect dev qa; do
  run_sh "mkdir -p /opt/data/profiles/$p/skills && rm -rf /opt/data/profiles/$p/skills/software-factory-templates && cp -r /opt/data/profiles/pm/skills/software-factory-templates /opt/data/profiles/$p/skills/"
done

install_profile_pr

echo "5/5 Kanban 보드 및 권한 설정 중"

run_hermes kanban init >/dev/null

if run_hermes kanban boards list | grep -q "software-factory"; then
  run_hermes kanban boards switch software-factory >/dev/null
else
  run_hermes kanban boards create software-factory \
    --name "Software Factory" \
    --description "PM 리드 + 온디맨드 Designer/Architect/Dev/QA (라이트/표준/복잡)" \
    --switch
fi

run_hermes config set kanban.orchestrator_profile pm >/dev/null
run_hermes config set kanban.default_assignee dev >/dev/null
run_hermes config set kanban.max_in_progress 2 >/dev/null
run_hermes config set kanban.max_in_progress_per_profile 1 >/dev/null
run_hermes config set kanban.failure_limit 2 >/dev/null

if [ -t 0 ]; then
  run_hermes tools enable kanban --platform cli >/dev/null || true
  run_hermes tools enable kanban --platform telegram >/dev/null || true
  run_hermes tools enable kanban --platform discord >/dev/null || true
else
  run_hermes tools enable kanban --platform cli >/dev/null || true
fi

echo "설치 완료! 생성된 프로필 목록:"
run_hermes profile list