---
name: profile-pr
description: 프로필 소유 브랜치에서만 커밋/푸시하고 draft PR을 만드는 절차
created: 2026-12-15
tags: [devtools, agents, profiles]
status: 신규
security: 일반
status_updated: 2026-12-15
---

# Profile PR

- 상위 카테고리: [[devtools]]
- 관련: [[에이전트 프로필 Git 규칙]] · [[software-factory 파이프라인 설정]]

- 브랜치: `<profile>/<task>` (예: `dev/promo-api`). `main` 직접 커밋/푸시 금지.
- 작업 전: `git fetch origin main`, 필요한 경우 `git switch -c <profile>/<task> origin/main`.
- 작업 후: 테스트/린트/타입체크 등 위임 범위의 검증을 실행한다.
- 완료 후: `/opt/data/profile-pr <profile> <task> "<commit message>" "<PR title>" [body-file]`
  - 이 스크립트는 현재 브랜치가 `<profile>/*`인지 검사하고, main을 병합한 뒤 커밋/푸시/draft PR을 만든다.
  - `HERMES_SESSION_PROFILE`이 설정돼 있으면 인자 profile과 일치해야 한다. 다르면 중단한다.
  - `main`이거나 다른 프로필 브랜치면 중단한다. 시크릿처럼 보이는 경로가 스테이징되면 중단한다.
- PR 본문에는 범위, 변경 파일, 검증 명령/결과, 남은 위험을 적는다.
- PR은 draft로 올린다. PM 확인 후 필요하면 ready/병합한다. 검증은 모든 브랜치/작업 병합/작업 완료 후 필요시 전체/지정 영역 검증에 쓴다.
- 병합은 PM(또는 기본 규칙의 권한 있는 주체)만 한다. 프로필은 자기 PR을 직접 병합하지 않는다.
