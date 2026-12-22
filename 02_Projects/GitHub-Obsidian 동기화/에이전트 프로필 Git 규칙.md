---
created: 2026-12-13
status: 신규
security: 일반
status_updated: 2026-12-13
tags: [git, github, agents, profiles, workflow]
---

# 에이전트 프로필 GitHub 작업 규칙

- 상위 카테고리: [[02_Projects]]
- 관련: [[02_Projects/GitHub-Obsidian 동기화/개요]] · [[02_Projects/GitHub-Obsidian 동기화/런북]] · [[02_Projects/GitHub-Obsidian 동기화/저장소 맵]]
- 생성: 2026-12-13

## 적용 범위

- 모든 에이전트 프로필(pm, designer, architect, dev, qa, default)과 원격/클라우드/서버 작업자.
- GitHub 원격 저장소의 프로젝트 코드에 적용. 볼트/백업은 별도 규칙.

## 기본 규칙

1. 작업 전 최신화: `git fetch --prune` → `git switch main` → `git pull --ff-only` → 작업 브랜치 생성. 오래된 main에서 시작 금지.
2. 프로필 하나 = 작업 하나 = 브랜치 하나. 브랜치: `<프로필>/<작업>` (예: `dev/promo-api`).
3. `main` 직접 푸시 금지. 자기 브랜치에만 커밋/푸시하고 PR로 병합. 다른 프로필 브랜치/남의 코드 수정 금지.
4. PR은 작게: AC/파일 영역/검증 명령/잔여 위험 포함. 작업자 구현 확인 테스트/증거와 통합 확인 없이 병합 금지. qa는 병합 후 필요시 전체/지정 영역 검증.
5. 병합 전 최신 `origin/main` 반영. 충돌은 소유 프로필이 자기 브랜치에서 해결.
6. 병합: PR 우선, `merge --no-ff`. pm은 작업자 구현 확인/통합 확인과 PM 승인 후, default는 최신화/확인 후 병합. 병합 후 main pull/스모크 테스트; 필요시 QA(전체/지정 영역).

## PM이 꼬이지 않게

- PM은 범위/요구사항/통합 순서/릴리스 기준/최종 판정 소유. 코드 충돌 해결은 기본적으로 소유 프로필(dev/designer/architect) 책임.
- PM은 병합 순서/승격 기준만 조정하고, 코드 충돌을 직접 고치지 않는다. 필요하면 소유자에게 되돌린다.
- 다중 프로필/에픽: `integration/<에픽>` 브랜치에서 프로필 브랜치를 통합. 각 소유자는 자기 브랜치에서 main/integration 충돌을 해결. 작업자 통합 테스트와 PM 통합 검토 후 main으로 `--no-ff` 병합; 필요시 QA가 통합 검증.
- 소규모 단일 프로필: 프로필 브랜치 → main PR. PM은 구현 확인/통합 증거 확인 후 병합.
- PM이 병합할 때도 자기 작업 공간에서 최신 main을 pull/병합한 뒤 진행. 병합 전 `git status`/diff/테스트 확인.

## 프로필 PR 자동화
- 각 프로필 `skills/profile-pr/SKILL.md`와 `/opt/data/profile-pr`가 설치되어 있다.
- 사용법: `/opt/data/profile-pr <profile> <task> "<commit message>" "<PR title>" [body-file]`
- 스크립트는 현재 브랜치가 `<profile>/*`인지 검사하고, `origin/main`을 병합한 뒤 프로필 이름으로 커밋/푸시하고 draft PR을 만든다.
- `main`이거나 다른 프로필 브랜치면 중단한다. 시크릿처럼 보이는 경로가 스테이징되면 중단한다.
- 실제 PR 생성/병합은 권한 있는 PM/기본 규칙의 주체를 따른다. 프로필은 자기 PR을 직접 병합하지 않는다.

## 병합 권한

- `main`에 병합할 수 있는 프로필은 `pm`과 `default`뿐이다.
- 다른 프로필(designer/architect/dev/qa)은 `main`에 직접 병합하지 않는다. PR을 올리고 pm/default에 인계한다.
- pm: 구현 확인/통합/범위가 깨끗할 때만 병합한다. QA는 병합 후 필요시.
- default: default 프로필로 작업할 때 최신화/확인 후 병합할 수 있다.

## 프로필별 책임

- pm: PR/통합 순서/범위/승인. 코드 직접 수정 최소.
- designer: 디자인 문서/UI 계약. 앱 코드 직접 수정 금지(명시 위임 예외).
- architect: 설계/기술 계약. 구현 위임.
- dev: 코드 구현/충돌 해결/테스트. 자기 브랜치 책임.
- qa: 독립 검증/결함 리포트/승인 판단. 수정은 작업자/소유자가 한다.
- default: 사용자 작업 프로필. main 병합 가능(최신화/확인 후).

## OCI 배포/데몬

- OCI는 현재 전제/후보. 환경 결정 후 이 섹션을 갱신.
- OCI는 root 권한 보유. systemd로 데몬 제어/재시작/롤백 가능.
- 실행 중인 웹/앱 서비스는 배포/변경 후 `systemctl status/restart`, 로그/헬스체크 확인. 실패 시 이전 릴리스/설정으로 롤백.
- 서비스별 `systemctl show -p User,Group,WorkingDirectory,ExecStart <service>`로 실행 조건 확인. 배포 전 영향 범위/무중단 가능 여부/롤백 계획 확인.
- 운영 중 서비스는 무작정 restart하지 말고 의존성/포트/세션 영향 확인. 필요하면 `reload` 우선.

## 볼트/문서에도 동일 적용
- 볼트/문서 변경도 코딩과 같은 `<profile>/<작업>` 브랜치 + PR. `main` 직접 푸시 금지.
- 프로필: pm/designer/architect/dev/qa/default. default/Hermes 또는 사람 직접 지시는 `default/<작업>`, 사람 직접 편집은 `human/<작업>` 브랜치. PR에 source(agent/human), 작업 범위, 파일, 검증, 병합 권한을 적는다.
- 리뷰: default/Hermes 또는 pm/qa. pm은 구현 확인/통합 확인 후 병합하고, 병합 후 필요시 QA(전체/지정 영역). default는 최신화/확인 후 병합. 다른 프로필은 `main` 병합 금지/PR 후 인계.
- 볼트 작업 직렬화: 한 번에 한 프로필/한 PR. 같은 볼트 파일을 동시에 고치지 않는다. 코딩 PR이 볼트를 건드리면 볼트 변경으로 취급하고 병합 순서를 정한다.
- 병합 후: 원격 `main` 최신 확인 → 로컬 `git pull --ff-only` 또는 로컬 클론이 없으면 `git clone`. 로컬에 미커밋 변경이 있으면 먼저 브랜치/스태시.
- 자동 커밋/푸시 허용 범위는 `default/<task>`(default/Hermes 또는 사용자 직접 프롬프트)만이다. `human/<task>`와 pm/designer/architect/dev/qa 브랜치는 자동 커밋/푸시 금지; 수동/통제된 커밋·푸시 + PR. `main` 자동 푸시 금지.
- Obsidian Git 플러그인은 볼트 전체에 적용되어 브랜치 조건을 못 거른다. 자동 커밋은 `default/*`일 때만 실행되는 래퍼/CLI로 두고, 플러그인은 수동 동기화 또는 자동 끄기. 플러그인과 에이전트 자동 커밋을 동시에 켜지 않는다.
- 예외: 긴급 사람 직접 `main` 커밋/푸시는 사후 기록 + 리뷰/복구. 기본은 금지.

## 예외/롤백
- 긴급 핫픽스도 브랜치/PR 원칙을 유지. 예외는 PM 승인 + 사후 기록.
- 자동 푸시/병합 실패 시 중단. 로컬 커밋만 남기고 수동 확인 후 병합.