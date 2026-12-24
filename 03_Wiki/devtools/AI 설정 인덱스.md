---
created: 2026-12-06
tags: [ai, instructions, agents-md, settings, index]
status: 승인
security: 일반
status_updated: 2026-12-20
---

# AI 설정 인덱스

- 상위 카테고리: [[devtools]]
- 관련: [[Claude/CLAUDE]] · [[ChatGPT 구독 절약]] · [[CLAUDE-문서-후보]] · [[ChatGPT 작동 방식·사용·확장 정리]] · [[AI 규칙 모델 중립 기준]]

## 1. 목적

- 이 노트는 “AI가 무엇을 처음/자동으로 읽는가”와 “공통 설정을 각 AI에 맞게 연결하는 방식”의 제어판이다. 설정 내용 원본을 중복 저장하지 않는다.
- 원본은 주제별 노트(규칙/설정/과금)에 두고, 이 인덱스는 AI별 파일/범위/상태/링크만 관리한다.
- `AGENTS.md`는 여러 AI가 지원하는 공통 기준이지만 만능이 아니다. 도구별 첫 읽기 파일과 우선순위를 먼저 확인한다.

## 2. AI별 첫 읽기/자동 로드

| AI/도구 | 표면 | 자동 읽는/붙이는 파일 | 범위/우선순위 | 로드 시점 | 검증 |
|---|---|---|---|---|---|
| Claude Code | CLI/IDE/데스크톱 | `CLAUDE.md`(프로젝트/전역), `CLAUDE.local.md`, `.claude/CLAUDE.md`, `.claude/rules/`; `AGENTS.md`도 지원 | 세션 시작; 하위/경로별 규칙은 지연 로드 | 세션 시작/지연 로드 | `/context all`; 문서 기준/미검증 |
| Codex | CLI/IDE | `AGENTS.md`(repo root→CWD), `~/.codex`, `AGENTS.override.md` | 디렉터리별 병합, 하위/나중 디렉터리 우선 | 자동 열거/주입 | 문서 기준/미검증 |
| GitHub Copilot | GitHub/IDE/CLI/코드 리뷰 | `.github/copilot-instructions.md`, `.github/instructions/**/*.instructions.md`(`applyTo`), `AGENTS.md`/`CLAUDE.md`/`GEMINI.md`(에이전트 지시) | 개인>저장소>조직, 관련 세트 모두 전달 | 저장소 전체/경로별 매칭 | 문서 기준/미검증 |
| Gemini CLI | CLI/IDE? | `GEMINI.md`(`~/.gemini`, 워크스페이스/부모, JIT), `context.fileName`으로 `AGENTS.md` 등 지정 가능 | 전역→워크스페이스→JIT; 발견 파일 연결 | 매 프롬프트/JIT | 문서 기준/미검증 · [[Gemini 작동 방식·사용·확장 정리]] |
| Windsurf | IDE/CLI? | `.windsurf/rules/*.md`, `global_rules.md`, `AGENTS.md` | 전역/워크스페이스/시스템, 규칙별 활성화 | 활성 모드별 | 문서 기준/미검증 |
| Cline | IDE/CLI? | `.clinerules/`, `.cline/rules/`, `.cursorrules`, `.windsurfrules`, `AGENTS.md`/`~/.agents/AGENTS.md` | 작업 범위/조건부 규칙 | 매 요청/조건부 | 문서 기준/미검증 |
| Aider | 터미널 | 자동 단일 md 없음. `CONVENTIONS.md` 등은 `/read`/`--read`로 명시 포함 | 사용자가 포함시킨 파일 | 명시적 포함 시 | 문서 기준/미검증 |
| Cursor | IDE/CLI/Cloud | `.cursor/rules/*.mdc`, `~/.cursor/rules`, `AGENTS.md`/하위 디렉터리, `CLAUDE.md`(AGENTS.md와 동일), `.cursorrules` 레거시 | Team > Project > User; 중첩 AGENTS는 병합·구체 우선 | Always/Auto/Agent/Manual; AGENTS 자동 | 문서 기준/미검증 |
| Roo Code | IDE/CLI | `.roo/rules/`, `.roo/rules-{modeSlug}/`, `~/.roo/rules*`, `.roorules*` fallback, `AGENTS.md`(기본 활성) | Global → Workspace, Workspace 우선; mode-specific before general; 알파벳순 | 자동/모드별 | 문서 기준/미검증 |
| Continue | IDE/CLI | `.continue/rules/*.md`, `.continuerules` 레거시 | 프로젝트 단위; 루트 `AGENTS.md` 보장 없음 | Agent/Chat/Edit; 렉시코딕 순서 | 문서 기준/미검증 |

- 표면(CLI/IDE/chat/cloud)별로 로더가 다를 수 있다. Copilot은 특히 저장소 전체 Chat/코드 리뷰/CLI가 다르다.
- 위 목록은 2026-12-06 공식 문서 기준이다. AI/버전에 따라 추가/변경될 수 있으므로 적용 전 해당 도구 공식 문서를 확인한다.
- Cursor/Roo/Continue는 2026-12-06 공식 문서 기준으로 추가했으며 모두 `문서 기준/미검증`이다. 런타임 로드 검증은 각 CLI/인증이 필요하다.

### 소비자/웹 표면 (파일 아님)
- Claude: Custom instructions/Projects/Memory(제공 시). 프로젝트 참조는 프로젝트, 지속 선호는 메모리.
- ChatGPT: Project instructions/Projects/Memory(필요 시). 이 운용은 전역 Custom instructions/Memory를 쓰지 않음. 프로젝트 지침이 전역을 덮어쓸 수 있으나 전역을 쓰지 않음.
- Gemini: Custom instructions/Memory(제공 시). 기능/적용 범위는 버전 확인. · [[Gemini 작동 방식·사용·확장 정리]]
- 모두 문서 기준/미검증; 실제 적용은 각 제품 UI/새 세션에서 확인.

## 3. 공통 표준과 어댑터

- 공통 기준 원문은 [[AI 규칙 모델 중립 기준]]. `AGENTS.md`는 Codex, Claude Code, Gemini CLI(설정 시), Copilot 에이전트 지시, Windsurf/Cline 등에서 지원된다. 프로젝트 공통 계약/규칙의 출발점으로 쓴다.
- 예외: Copilot 저장소 전체 Chat은 `.github/copilot-instructions.md`가 필요하고, Claude Code는 `.claude/rules/`로 경로별 규칙을 분리할 수 있으며, Windsurf/Cline은 규칙 디렉터리의 활성화/조건부 메커니즘을 쓴다. Aider는 자동 로드가 아니라 명시 포함이다.
- 어댑터 규칙:
  1. AI/도구 확정 → 첫 읽기 파일/범위/우선순위 확인.
  2. 공통 내용은 주제 노트에 원자적으로 작성.
  3. `AGENTS.md` 기준선을 만들고, 빠진 부분만 AI별 어댑터 노트로 추가.
  4. 프로젝트에서는 AI별 파일을 생성/연결하고, 원문은 위키에 유지. 복사본을 여러 개 직접 편집하지 않는다.
  5. 새 세션에서 실제 로드/적용을 확인하고 상태/출처를 갱신.
- 임포트 판단 순서/자동 로드 조건: [[CLAUDE-문서-후보]] 6절. 이 인덱스는 AI별 로드/어댑터 매핑만 둔다.

## 4. 설정 축적 형식

- 한 줄에 한 설정. 기존 노트를 요약하고 링크한다. 긴 설명은 별도 노트.
- 상태: `실험`(적용 전/일부 테스트), `적용`, `보류`, `폐기`.
- 새 설정 절차: 기존 검색 → 공통 노트 작성/연결 → 인덱스 행 추가 → AI별 파일/어댑터 필요 여부 판단 → 새 세션 테스트 → `status_updated` 갱신.
- 같은 내용을 여러 AI 파일에 복사하지 않는다. 공통 ID/링크를 두고, 파일에는 짧은 어댑터/포맷만 둔다.

### 시작 항목 (기존 노트에서 이동)

| 설정/항목 | AI/도구 | 첫 읽기/적용 위치 | 종류 | 상태 | 상세 |
|---|---|---|---|---|---|
| `--max-turns` + `--max-budget-usd` | Claude Code CLI | `claude -p` 실행 | 실행 | 실험 | [[Claude Code CLI 토큰 절약]] |
| `--tools` 제한 | Claude Code CLI | 실행 시 | 실행 | 실험 | 상동 |
| `model`/`effort` 조정 | Claude Code CLI | 실행 시 | 모델 | 실험 | 상동 |
| `CLAUDE.md` 200줄/규칙/스킬 분리 | Claude Code 프로젝트 | `CLAUDE.md` | 규칙 | 실험 | [[CLAUDE-문서-후보]] · [[03_Wiki/devtools/Claude/samples/samples]] |
| 규칙 스택 (`AGENTS.md`/`CLAUDE.md`/rules/skills/agents) | Claude Code 프로젝트 | `AGENTS.md` + `CLAUDE.md` + `.claude/*` | 규칙 | 실험 | [[CLAUDE-문서-후보]] |
| `/status` vs `/cost`, `ANTHROPIC_API_KEY` | Claude 구독 | CLI/계정 | 과금 | 실험 | [[Claude Code CLI 토큰 절약]] |
| `Standard` 기본, `Fast`/`Ultrafast` | ChatGPT | 모델/속도 | 과금 | 실험 | [[ChatGPT 구독 절약]] |
| Projects/프로젝트 지침/Memory(전역 미사용) | ChatGPT | 프로젝트/메모리 | 컨텍스트 | 실험 | [[ChatGPT 프로젝트 규칙 템플릿]] · [[ChatGPT 작동 방식·사용·확장 정리]] · [[ChatGPT 구독 절약]] |
| 크레딧/자동 충전/만료 | ChatGPT | 계정/크레딧 | 과금 | 실험 | [[ChatGPT 구독 절약]] |

## 5. 기존 노트와의 관계

- [[Claude/CLAUDE]] — Claude Code/CLAUDE.md 운영 폴더.
- [[CLAUDE-문서-후보]] — Claude Code 전용 CLAUDE.md 템플릿/판단 기준.
- [[ChatGPT 구독 절약]] — ChatGPT 구독 사용량/한도/크레딧.
- [[ChatGPT 작동 방식·사용·확장 정리]] — ChatGPT 아키텍처/사용 팁/MCP/플러그인/스킬.
- [[ChatGPT 프로젝트 규칙 템플릿]] — 프로젝트 규칙 전용 템플릿(전역 미사용)
- [[Gemini 작동 방식·사용·확장 정리]] — Gemini 앱/CLI/API/태스크/스킬/MCP/확장 정리.
- [[하네스와-워크트리-지원-매트릭스]] — 하네스/CLI/데스크톱 워크트리 지원/병렬 작업 규칙
- [[AI 규칙 모델 중립 기준]] — 공통 규칙 원본/모델 중립 원칙/공식 문서 근거.
- [[Claude Code CLI 토큰 절약]] — CLI 실행/토큰/오픈소스 상세.
- [[Hermes 토큰 사용량 절약]] — Hermes 자체 설정(이 인덱스의 AI 어댑터와 별개).

## 6. 샘플/어댑터

- [[AI-지시-샘플/AI-지시-샘플]] — AI별 샘플/어댑터와 파일 지도.
- [[03_Wiki/devtools/Claude/samples/samples]] — Claude Code 규칙/어댑터/스킬/서브에이전트/훅 샘플 키트. `AGENTS.template`은 얇은 템플릿/안내이며 전체 기준선은 `[[AI-지시-샘플/files/AGENTS.md]]`.
- 공통 기준선 `files/AGENTS.md` + 얇은 AI별 어댑터 구조. 독립 복사본을 늘리지 않는다.
- 샘플은 문서 기준/미검증이다. 새 세션에서 로드/적용을 확인한 뒤 이 인덱스의 상태/검증 열에 기록한다.

## 7. 확장/플러그인/모델 중립

- 확장/플러그인/툴은 도구/모델/버전/호스트별로 호환성/권한/비용이 다르다. 한 번에 하나, 출처/내용/비용 확인, 설치 전/후 테스트, 제거/롤백 경로를 확보한다.
- 항상 로드되는 설정은 짧게, 필요할 때 로딩하는 확장을 우선한다. 공통 원문은 [[에이전트 위임과 검증]] 8절에 두고, 이 인덱스에는 AI별 로드/어댑터 매핑만 둔다.

## 8. 출처

- Claude Code Docs: Memory / Explore the .claude directory / CLI reference (2026-12-06 접근)
- OpenAI Codex Prompting Guide / Introducing Codex (2026-12-06 접근)
- OpenAI Help Center/Developers: ChatGPT capabilities/projects/custom instructions/memory/deep research/skills/plugins/MCP/model choice (2026-12-16 접근)
- MCP: Architecture overview (2026-07-28 docs, 2026-12-16 접근)
- 논문: GPT-4 Technical Report / Chain-of-Thought / ReAct / Toolformer (2026-12-16 접근)
- GitHub Docs: Adding repository custom instructions for GitHub Copilot / Copilot CLI (2026-12-06 접근)
- Gemini CLI: GEMINI.md / Manage context and memory / Configuration; Agent Skills / Extensions / MCP (2026-12-16 접근)
- Gemini Apps: Skills / Tasks & workflows / Deep Research / Connected Apps / Privacy & Personal Intelligence (2026-12-16 접근)
- Gemini API: Function calling / Interactions API / Remote MCP (2026-12-16 접근)
- Gemini 2.5 report / Gemini family paper / Gemini 3-4 model cards (2026-12-16 접근)
- Windsurf Docs: Memories & Rules (2026-12-06 접근)
- Cline Docs: Rules (2026-12-06 접근)
- 하네스/워크트리: Claude Code Worktrees, Gemini CLI Git Worktrees, ChatGPT Learn Worktrees/Codex CLI, Hermes CLI/Delegation/Configuration, Git worktree (2026-12-16 접근)