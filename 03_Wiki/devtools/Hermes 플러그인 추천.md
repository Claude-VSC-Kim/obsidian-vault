---
created: 2026-12-07
tags: [hermes, plugins, recommendations]
status: 승인
security: 일반
status_updated: 2026-12-07
---

# Hermes 플러그인 추천

- 상위 카테고리: [[devtools]]
- 관련: [[Hermes 토큰 절약 설정]] · [[RTK 대체 오픈소스 비교]]
- 확인: 2026-12-07, `hermes plugins info`와 카탈로그.

## 설치 상태 (2026-12-07)

- **advanced-delegation**: 설치/활성화됨 (`/opt/data/plugins/advanced-delegation`, v1.2.0). 게이트웨이 플러그인 리로드 완료. `hermes delegation config --show`는 현재 `Default` 모드이며 라우트는 아직 설정하지 않음.
- **나머지**: 보류. `obsidian-memex`, `agent-importers`, `hermes-security`, `mcp-serve`, `hwiki`, `shared-vault`, `grounded-recall`, `bubblewrap`, `hermes-memory-wiki`는 설치하지 않음.

## 먼저 추천

- **obsidian-memex** (community, memory) — 기존 Obsidian 볼트를 장기 메모리로 사용. 볼트 전체 FTS/링크 트레일/날짜 시계, 소유 폴더로 제한된 쓰기/폐기/주석/후속 도구, 삭제 도구 없음(폐기는 History에 원본 유지). 로컬 전용·서버/API 키/네트워크 없음. 설치: `hermes plugins install obsidian-memex --enable`. 주의: 머신의 모든 Obsidian 볼트를 로컬 SQLite로 인덱싱하므로 볼트 범위와 소유 폴더를 확인하고, 첫 사용 시 `vault_own`으로 쓰기 폴더만 승인. Hermes >=0.22.0.
- **agent-importers** (official) — Claude Code/Codex/Cursor/OpenClaw/Grok/OpenBot의 지침·규칙·메모리·권한 규칙·MCP·스킬을 Hermes로 이전. 미리보기 후 적용, Claude Code/Codex/Cursor는 자격증명 파일을 읽지 않고 secret-looking 값은 제거/목록화. OpenClaw는 `--migrate-secrets` 명시 시 allowlisted 키만 이동. 설치: `hermes plugins install agent-importers --enable`. 활성 프로필에 쓰므로 백업. `--sync`는 소스 변경 재적용.
- **advanced-delegation** (official) — `delegate_task`에 모델 라우트/프로필 라우트 추가. 하위 에이전트를 빠른/깊은/로컬 모델 또는 프로필로 라우팅해 토큰 절약과 직접 연결. 설치: `hermes plugins install advanced-delegation --enable` (Hermes >=0.22.5). 주의: `delegation.backend`/라우트를 설정에 씀. 모델 라우트의 `api_key`를 `config.yaml`에 평문 저장하지 말 것. 프로필 라우트는 그 프로필의 자격증명/SOUL/터미널 정책을 사용하므로 범위를 신중히.
- **hermes-security** (official) — 저장소 보안 리뷰: 위협 모델, 병렬 서브에이전트, 도달 가능성 추적, Markdown/JSON/CSV/SARIF 리포트, `/security`·`hermes security-review`. 설치: `hermes plugins install hermes-security --enable`. 주의: 검토 코드가 구성된 모델 제공자에게 감. 테스트 확인은 임시 복사본에서 내 사용자 권한으로 실행(OS 샌드박스 아님). 첫 스캔에서 osv-scanner(~55MB) 다운로드 및 OSV/endoflife.date 조회. `HERMES_SECURITY_DEPENDENCY_CHECK=off`로 의존성 조회 해제. 일상 작업보다 감사용.

## 상황별

- **mcp-serve** (official) — Hermes 대화를 Claude Code/Cursor/Codex 등 MCP 클라이언트로 노출. 여러 에이전트를 같이 쓸 때 유용. 설치: `hermes plugins install mcp-serve --enable`. 주의: 클라이언트가 대화 기록(state.db)을 읽고 플랫폼 계정으로 메시지를 보낼 수 있음. `--tools`는 기본 off(켜면 도구 비용 가능). 신뢰된 클라이언트에만.
- **hwiki** (community) — 폴더를 장기 메모리로 쓰는 Karpathy식 LLM wiki. Obsidian 호환/git/git diff, 로컬 FTS5, 에이전트는 `<wiki>/memory/`에만 스테이징하고 사용자가 승격/삭제. 설치: `hermes plugins install hwiki --enable` 후 `hermes memory setup`에서 hwiki 선택·볼트 폴더 지정, 재시작, `hermes hwiki status`. 주의: 메모리 백엔드 교체라 전역 메모리/볼트 규칙이 바뀔 수 있음. 별도 프로필/백업 후 실험하고, 전체 볼트가 아니라 전용 메모리 폴더를 권장. 기본은 네트워크 없음(qmd는 모델 다운로드).
- **shared-vault / grounded-recall** (community) — 읽기 전용 근거 검색. 볼트/메모를 검색해 주입하고 쓰지 않음. `grounded-recall`은 CURRENT/UNVERIFIED/HISTORICAL 라벨과 주입 로그를 남김. 쓰기 부담 없이 근거를 볼 때.
- **bubblewrap** (official) — `terminal`/`execute_code`를 bwrap 샌드박스로 격리(읽기 전용 root, 작업 디렉터리만 쓰기, Hermes home/소켓 마스킹). Linux 전용. 현재 Hermes는 Docker 안에서 돌므로 먼저 프로필에서 테스트하고, `terminal.backend: bubblewrap`은 전역 변경임을 인지.
- **hermes-memory-wiki** (official) — 세션 이력 기반 대시보드/Desktop 페이지와 MEMORY.md/USER.md 읽기 전용 감사. 메모리 백엔드가 아니라 UI/감사 기능. Desktop을 쓸 때 참고.

## 설치 전/후

- `hermes plugins info <name>`으로 tier/요구 버전/env/디스클로저 확인.
- 카탈로그 설치는 리뷰된 SHA로 고정되며 `hermes plugins update`로 갱신.
- 설치 전 볼트/프로필 백업, 가능하면 별도 프로필에서 시험. 문제 시 `hermes plugins disable <name>` 또는 `hermes plugins remove <name>`.
- 설치 후 `hermes plugins list`, `hermes plugins capabilities <name>`로 확인.

## 출처

- `hermes plugins info` 출력(2026-12-07): obsidian-memex, agent-importers, advanced-delegation, hermes-security, mcp-serve, hwiki, shared-vault, grounded-recall, bubblewrap, hermes-memory-wiki
- Hermes Marketplace: `hwiki`, `memory-wiki`, 공식 플러그인 README
- `hermes plugins install --help`