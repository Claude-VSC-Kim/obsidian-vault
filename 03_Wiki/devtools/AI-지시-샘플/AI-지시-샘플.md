---
created: 2026-12-06
tags: [ai, instructions, samples, adapters]
status: 승인 대기
security: 일반
status_updated: 2026-12-25
---

# AI 지시 샘플

- 상위 카테고리: [[devtools]]
- 관련: [[AI 설정 인덱스]] · [[CLAUDE]] · [[ChatGPT 구독 절약]] · [[AI 규칙 모델 중립 기준]]

## 하위 노트

- 직접 자식 노트 없음. 실제 샘플 원본은 `files/` 아래 파일 지도 참조.

## 사용 원칙

- 이 폴더는 샘플/어댑터다. 프로젝트 루트에 통째로 복사하지 말고, 필요한 파일만 가져간다.
- `files/` 아래 원본은 관리 노트가 아니라 복사 가능한 지시문 샘플이다. 링크 감사에서는 `--exclude 03_Wiki/devtools/AI-지시-샘플/files`로 분리한다.
- 공통 내용은 `files/AGENTS.md` 기준선에 두고, AI별 파일은 얇은 어댑터로 유지한다. 독립 복사본을 늘리지 않는다.
- 임포트는 해당 AI/도구가 그 파일을 자동 로드할 때만 쓴다. 자동 로드가 아니면 명시 포함/경로 지정. 같은 내용을 여러 파일에 복사하지 않는다.
- 샘플은 2026-12-06 공식 문서 기준이며, 2026-12-11 사용자 요청으로 공통 토큰/맥락 규칙을 적용했다. 이 환경에는 여러 CLI가 없어 실제 로드/적용은 확인하지 못했다(문서 기준/미검증). 클린 세션 테스트는 사용자 요청으로 생략.
- 비밀/개인 경로/자격증명 넣지 않는다.

## 파일 지도

| 샘플 경로                                                        | AI/표면                                                                        | 역할                              | 검증        |
| ------------------------------------------------------------ | ---------------------------------------------------------------------------- | ------------------------------- | --------- |
| `files/AGENTS.md`                                            | Codex CLI/IDE, Claude Code, Gemini CLI(설정 시), Copilot 에이전트, Windsurf/Cline 등 | 공통 기준선                          | 문서 기준/미검증 |
| `files/claude/CLAUDE.md`                                     | Claude Code CLI/IDE                                                          | Claude 전용 어댑터                   | 문서 기준/미검증 |
| `../Claude/samples/`                                         | Claude Code CLI/IDE                                                          | 규칙/어댑터/스킬/서브에이전트/훅 샘플           | 문서 기준/미검증 |
| `files/copilot/.github/copilot-instructions.md`              | GitHub/IDE Copilot                                                           | 저장소 전체 지시                       | 문서 기준/미검증 |
| `files/copilot/.github/instructions/example.instructions.md` | Copilot 경로별                                                                  | `applyTo` 경로 규칙                 | 문서 기준/미검증 |
| `files/gemini/GEMINI.md`                                     | Gemini CLI                                                                   | 컨텍스트 파일                         | 문서 기준/미검증 |
| `files/openai/ChatGPT instructions.md`                       | ChatGPT 웹/앱                                                                  | 프로젝트 규칙 템플릿(전역 미사용)/프로젝트·메모리 매핑 | 문서 기준/미검증 |
| `files/windsurf/.windsurf/rules/base.md`                     | Windsurf IDE/CLI                                                             | 규칙 파일/활성화 모드                    | 문서 기준/미검증 |
| `files/cline/.clinerules/base.md`                            | Cline IDE/CLI                                                                | 조건부 규칙(`paths:`)                | 문서 기준/미검증 |
| `files/aider/CONVENTIONS.md`                                 | Aider 터미널                                                                    | 명시적 포함 컨벤션                      | 문서 기준/미검증 |
| `files/cursor/.cursor/rules/base.mdc`                        | Cursor IDE/CLI/Cloud                                                         | 프로젝트 규칙(`.mdc`/frontmatter)     | 문서 기준/미검증 |
| `files/roo/.roo/rules/base.md`                               | Roo Code IDE/CLI                                                             | 워크스페이스 규칙 디렉터리                  | 문서 기준/미검증 |
| `files/continue/.continue/rules/base.md`                     | Continue IDE/CLI                                                             | 프로젝트 규칙(렉시코딕)                   | 문서 기준/미검증 |

## 사용 절차

1. 프로젝트에서 필요한 샘플만 복사한다.
2. `AGENTS.md` 기준선을 프로젝트 내용으로 교체한다.
3. AI별 파일은 공통 규칙을 반복하지 말고 어댑터/포맷만 유지한다. 같은 내용이 길어지면 공통 노트로 링크/생성한다.
4. 새 세션에서 해당 규칙을 요구하는 작업을 돌려 실제 로드/적용을 확인한다.
5. 확인 결과를 `[[AI 설정 인덱스]]`의 상태/검증 열에 기록한다.

## 2026-12-11 적용

- 공통 기준선 `AGENTS.md`에 토큰/맥락 5개 규칙(맥락/범위, 입력 최소화, 참조/지침, 도구/연결, 보안)을 추가.
- `claude/CLAUDE.md`, `gemini/GEMINI.md`는 공통 규칙을 복제하지 않고 제품별 세션/도구/로드 구현만 추가.
- files/openai/ChatGPT instructions.md 추가/개정: ChatGPT는 파일 기반이 아니라 프로젝트 지침/프로젝트/메모리 매핑. 전역 Custom instructions/Memory는 사용하지 않음.
- 모델/추론 라우팅은 첫 읽기 파일이 아니라 실행 설정/운영 노트로 분리.
- 사용자 요청으로 클린 세션 테스트는 생략. 실제 로드/적용은 미검증(문서 기준/미검증) 유지.

## 2026-12-14 카파시 4원칙
- [[AGENTS.template]]와 `AI-지시-샘플/files/AGENTS.md`의 `## 작업 원칙`에 4원칙+자명 예외 5줄 적용 완료.
- 어댑터/65줄 복제/외부 설치는 보류. 기준/검증/롤백: [[카파시-4원칙-적용-기준]].

## 2026-12-17 AI 첫 읽기 문서
- `files/AGENTS.md`에 `## 작업 시작/병렬/병합` 추가: 브랜치 생성+워크트리 분리 → 페르소나/모델별 병렬 → 병합/검증 → PR → 워크트리 정리.
- `files/claude/CLAUDE.md`/`files/gemini/GEMINI.md`는 `../AGENTS.md`의 절차를 따르도록 링크.
- `claude-rule-kit/templates/AGENTS.md`/`CLAUDE.md`, 볼트 `Claude/samples/AGENTS.template.md`/`CLAUDE.template.md`도 같은 기준선 반영.
- 실제 AI/CLI 로드/적용은 미검증(문서 기준/미검증).

## 2026-12-17 PR 처리 주체
- PR 생성/갱신/리뷰 조정/병합/충돌 해결/롤백은 위임 상위 에이전트(통합 리드/디스패처)만 처리한다. 작업자는 코드/수정/재푸시/보고까지. 작업자는 PR 병합/롤백을 하지 않는다.
- PR 오류/버그로 병합 불가하면 상위 에이전트가 작업자에게 PR 반환 패킷(PR 번호/실패 체크/에러/기대/범위/제약)을 보내고, 작업자는 수정/재푸시 후 보고한다. 상위 에이전트가 재검증/재처리한다. 범위 밖이면 재배정/에스컬레이션.
- `files/AGENTS.md`에도 위 규칙 반영(직접 수정 완료).

## 2026-12-20 검증/배포 경로
- `files/AGENTS.md`에 작업자 브랜치 구현 확인/재작업 루프, PR 단계 검증 없음, 병합 후 필요시 검증(전체/지정 영역), 상대 경로/배포 루트 1:1/평탄화 금지/절대 파일 경로 금지를 반영.
- Claude/Gemini 어댑터는 `../AGENTS.md` 또는 기준선 포인터만 유지하고 공통 규칙을 복제하지 않는다.
- PM/병합은 구현 확인/통합 확인 후 진행하고, 검증은 병합 후 필요시 전체/지정 영역 검증에 쓴다. 저위험은 생략 가능해도 최종 diff/AC/핵심 회귀 확인은 남긴다.

## 2026-12-20 ChatGPT 프로젝트 전용
- 전역 Custom instructions/Memory 미사용, Project instructions/파일만.
- Git/GitHub은 외부 실행자/권한 전제; Codex/CLI 개발 미사용.
- 자세한 템플릿/절차는 [[ChatGPT 프로젝트 규칙 템플릿]] 참조.

## 2026-12-23 QA/디버깅 도구 기준선
- `files/AGENTS.md`의 `## 경계` 위에 QA/디버깅 도구 섹션을 추가했다: 웹은 Playwright CLI+스킬, 앱은 Maestro, MCP/브라우저 자동화는 탐색/실패 분석만.
- iOS/맥 장비가 없는 전제를 명시: iOS 실기기/시뮬레이터는 범위에서 빼고 QA 리포트에 미테스트/제외로 남긴다.
- `files/AGENTS.qa-update.template.md`는 동일 문구의 적용 템플릿으로 남겼다. 실제 로드/적용은 미검증.

## 2026-12-23 규칙 파일 최소화/공식 문서 3회 검토
- `files/AGENTS.md` 67→58, `Claude/samples/AGENTS.template.md` 67→66: `검토 범위`/3-pass, `토큰/맥락`, 긴 PR 반환 패킷/검증 프로필 설명 축약.
- `files/claude/CLAUDE.md` 17→16, `files/gemini/GEMINI.md` 16→14, `Claude/samples/CLAUDE.template.md` 12 유지. 공통은 규칙/명령/경계/검증만, 어댑터는 차이만 남김.
- 공식 확인: Claude Best practices/Memory, changelog 2.1.277 AGENTS.md 대체 로드/2.1.354 `CLAUDE_CONFIG_DIR`·`omitClaudeMd`·symlink, Opus 5.6은 모델/마이그레이션(규칙 파일 문법 변경 아님), AGENTS.md spec.
- 3회 검토/삭감표/남은 위험은 [[규칙 파일 최소화-2026-12-23]]에 기록. 실제 `claude` 런타임/로드/프롬프트 감사는 미검증.

## 2026-12-23 ChatGPT/기타 어댑터 점검
- `files/openai/ChatGPT instructions.md` 49→30: Project instructions 범위/작업 원칙/Git·GitHub 실행자 분리/금지/검증만 남기고 중복 설명 축약. 다른 어댑터는 5~12줄/기준선 참조라 수정하지 않음.
- `files/AGENTS.md`/`AGENTS.template.md`의 “마무리 전 가장 좁은 관련 테스트” 문구는 코드/설정/실행 변경 시로 한정하고, 결과물만이면 요구사항 매핑/기대·실제/커버리지/리포트 형식 검증으로 조정.
- `files/AGENTS.md`/`AGENTS.template.md`에 `## 검증` 절을 명시: 코드 변경 시 구현 확인 검증, 결과물만이면 결과물 기준/실행 주체 별도, 증거 없는 “통과” 금지. CLAUDE 어댑터에도 같은 단서.
- Copilot/Windsurf/Cline/Cursor/Roo/Continue/Aider는 이미 5~12줄/기준선 참조라 수정하지 않음. 필요하면 같은 룰 테스트 적용.
- 공식 문서 기준은 위와 동일; ChatGPT는 파일 자동 로드가 아니라 Project instructions/메모리 매핑이라는 점 유지.

## 2026-12-25 샘플 정리
- `../Claude/samples/AGENTS.template.md` 66줄 전체 복제본 → 얇은 템플릿/원본 링크.
- 기준선은 `files/AGENTS.md` 하나; `../Claude/samples/samples.md`의 66줄 기록은 이력.
- `../Claude/samples/samples.md` 파일 지도/복사 절차/검증 갱신.

## 주의

- `AGENTS.md`는 널리 지원되지만 만능이 아니다. Copilot 저장소 전체 Chat은 `copilot-instructions.md`, Claude Code는 `.claude/rules/`, Windsurf/Cline은 규칙 디렉터리를 별도로 봐야 한다.
- Cursor는 `.cursor/rules/*.mdc`(plain `.md` 무시), Roo는 `.roo/rules/`(Workspace 우선), Continue는 `.continue/rules/*.md`(루트 `AGENTS.md` 아님)를 기준으로 한다.
- Aider는 자동 로드가 아니라 `/read`/`--read`가 필요하다.
- 이 샘플은 코드가 아니라 설정 파일이다. 실행 코드/의존성 없음.
- 링크 감사에서는 `files/` 아래 복사 가능한 지시문 샘플을 노트 감사에서 제외한다(원본 지시문 아티팩트).