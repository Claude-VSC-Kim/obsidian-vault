# [SAMPLE] Claude Code 어댑터

> SAMPLE: 공통 기준선 위의 얇은 어댑터. `CLAUDE.md`와 `AGENTS.md` 나란히 있다고 가정; 기준선이 다른 위치면 import 조정.

@AGENTS.md

## 규칙
- 작업 시작/병렬/병합/정리는 `@AGENTS.md` 기준선 절차를 따른다. 브랜치 생성자/현재 작업자, 컨텍스트 핸드오프, PR/정리 범위까지 포함한다.
- 편집 전 `.claude/rules/*`와 중첩 `AGENTS.md`를 대상 경로 기준 읽는다.
- 경로 인지 시 집중 읽기/grep; 넓은 디렉터리 읽기 금지.
- 명시적 승인 없이 파괴적 명령 실행 금지.
