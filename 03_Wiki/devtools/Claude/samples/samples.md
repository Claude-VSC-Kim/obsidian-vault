---
status: 승인 대기
security: 일반
status_updated: 2026-12-25
---

# Claude 규칙 샘플 키트

- 상위 카테고리: [[CLAUDE]]
- 관련: [[CLAUDE-문서-후보]] · [[에이전트 위임과 검증]]

## 하위 노트
- [[03_Wiki/devtools/AI-지시-샘플/files/AGENTS]]
- [[CLAUDE.template]]
- [[rules/area.md]]
- [[skills/example/SKILL.md]]
- [[skills/example/reference.md]]
- [[agents/reviewer.md]]

## 고정/변수
- 구조/길이/강제 기준은 [[CLAUDE-문서-후보]] 3·6절을 따른다. 이 문서는 키트 파일 지도/복사 절차/검증만 둔다.

## 파일 지도
| 경로 | 역할 | 고정/변수 |
|---|---|---|
| `AGENTS.md` | 공통 룰북 (`03_Wiki/devtools/AI-지시-샘플/files/AGENTS.md`) | 규칙/검증/경계/경로 고정 |
| `CLAUDE.template.md` | Claude 어댑터 (복사 대상 `CLAUDE.md`) | 구조 고정, 경로/정책 변수 |
| `rules/area.md` | 경로 규칙 | frontmatter 형식 고정, glob/규칙 변수 |
| `skills/example/SKILL.md` | 절차 템플릿 | frontmatter/단계 형식 고정, 트리거/명령 변수 |
| `skills/example/reference.md` | 상세 자료 | 구조 고정, 내용 변수 |
| `agents/reviewer.md` | 읽기 전용 역할 | 역할/출력 형식 고정, tools/모델 변수 |
| `settings.hooks.json` | 훅 예시 | 이벤트/종료 코드 의미 고정, 명령/경로 변수 |
| `settings.permissions.json` | 권한 거부 예시 | deny/ask/allow 의미 고정, 경로/명령 변수 |
| `hooks/block-destructive.py` | 파괴적 명령/시크릿 차단 예시 | 훅 출력 형식 고정, 패턴 변수 |

## 복사 절차
1. 공통 룰북 `AGENTS.md`를 프로젝트 루트의 `AGENTS.md`로 복사한다. 템플릿/사용법 파일은 두지 않는다.
2. `<...>`, `[SAMPLE]`, 금지 경로를 프로젝트 값으로 바꾸고 경로에 맞게 임포트/전역 패턴을 조정한다.
3. `CLAUDE.md`에서 `@AGENTS.md`로 임포트한다. 같은 루트가 아니면 경로를 수정한다.
4. 영역 규칙은 실제로 적용되는 경로에만 추가한다. 절차는 반복되는 경우에만 스킬로, 고정 역할은 서브에이전트로 만든다.
5. 예외 없는 규칙만 훅/권한으로 옮긴다. 취향은 지침에 남긴다.
6. 새 세션에서 `/context all`, `/doctor prompt-audit`, 경로 매칭/비매칭 테스트로 확인한다.

## 검증
- [ ] `AGENTS.md`가 규칙/검증/경계 중심이고, 명령 튜토리얼/사용법 안내가 아니다.
- [ ] 각 템플릿의 자리표시자가 모두 교체됐다.
- [ ] `CLAUDE.md`가 200줄 이하, `SKILL.md`가 500줄 이하 목표다.
- [ ] 경로 규칙이 매칭/비매칭 파일에서 의도대로 동작한다.
- [ ] 부작용 절차는 `disable-model-invocation: true`가 있다.
- [ ] 훅/권한은 jq/경로/오탐을 실제 환경에 맞게 조정했다.
- [ ] 비밀/개인 경로/자격증명이 없다.
- [ ] manifest/상태/출처/날짜를 갱신했다.
- [ ] 카파시 4원칙이 룰북/템플릿 기준선에는 있고 어댑터에는 없다.
- [ ] `AGENTS.template.md`가 없다/사용되지 않는다.

## 주의
- 샘플은 자동 발견될 수 있으므로 프로젝트 루트에 그대로 두지 않는다.
- 카파시 4원칙 적용/보류: [[카파시-4원칙-적용-기준]].
- `settings.hooks.json`/`block-destructive.py`는 예시다. `python3`가 필요하고, 실제 정책에 맞게 패턴을 좁힌다.
- `model: inherit`는 리드 모델을 선택한다. 다른 모델이 필요하면 명시한다.
- 이 키트는 공식 문서 기준/미검증이다. 실제 런타임은 새 세션에서 확인한다.
- 링크 감사에서는 이 폴더의 `CLAUDE.template.md`와 기능 샘플을 샘플 아티팩트로 제외한다(노트 아님). 이 허브는 링크 감사 대상이다.

## 2026-12-25 정리
- `AGENTS.template.md`/사용법 안내를 제거했다. `03_Wiki/devtools/AI-지시-샘플/files/AGENTS.md`를 공통 룰북으로 고정한다.
- 이 허브의 파일 지도/복사 절차/검증을 룰북 기준으로 갱신. 2026-12-23의 66줄 기록은 이력.
