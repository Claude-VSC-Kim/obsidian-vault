---
name: Base conventions
description: 프로젝트 공통 규칙(Continue Agent/Chat/Edit)
globs: "src/**/*.ts"
alwaysApply: false
---
# [샘플] Continue 규칙

> 샘플: Continue는 `.continue/rules/*.md`를 사전순 로드. `alwaysApply: true`면 항상 적용; 아니면 globs/description이 포함 여부 결정. 이 샘플은 루트 `AGENTS.md` 비의존.

- 프로젝트 기준선 준수.
- 변경 후 관련 테스트 실행.
- 변경 최소화; 검토 가능 유지.
