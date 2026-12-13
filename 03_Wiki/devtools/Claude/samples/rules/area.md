---
paths:
  - "src/api/**/*.ts"
---

# [SAMPLE] API 영역 규칙

- `src/api/schemas/` 스키마로 요청 본문 검증; 직접 검사 구현 금지.
- 새 엔드포인트마다 `openapi.yaml` 항목 필요; 없으면 CI 실패.
- `src/api/generated/` 생성 파일 수정 금지; 생성기 수정.

프로젝트 전체 규칙은 `AGENTS.md`에 둠; 이 파일은 일치 경로에만 적용.
