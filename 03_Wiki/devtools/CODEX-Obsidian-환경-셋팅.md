---
created: 2026-12-15
status: 신규
security: 일반
status_updated: 2026-12-15
tags: [codex, obsidian, hermes, gpt-6.3, setup]
---

# CODEX(ChatGPT 6.3) + Obsidian 환경 셋팅

> 검토 기록이다. 운영 결정은 미결정이다. 권고는 "직접 셋업 기본, Hermes는 선택"이다.

- 상위 카테고리: [[devtools]]
- 템플릿: [[일반 노트 템플릿]]
- 상태·보안 규칙: [[옵시디언 볼트|볼트 운영 규칙]]
- 관련: [[ChatGPT 구독 절약]] · [[AI 설정 인덱스]] · [[OCI Linux에서 Claude Desktop 기능 대체 검토]] · [[Hermes 플러그인 추천]] · [[02_Projects/GitHub-Obsidian 동기화/개요]]

## 결론

CODEX + Obsidian은 직접 셋업이 기본이다. Codex는 ChatGPT 데스크톱 앱 안의 Codex 탭/뷰로 동작하고, Codex CLI/IDE/Cloud는 별도 표면이다. 로컬 Windows의 Codex 데스크톱은 GUI/시각/컴퓨터 사용에, Codex CLI/SSH는 OCI의 장기/스크립트 작업에 쓴다. Obsidian은 GUI로 링크/그래프/베이스를 확인하고, 볼트 쓰기는 MCP 플러그인이나 CLI로 제한한다. Hermes는 기본 중간계층이 아니라 선택이다. 쓸 때는 `obsidian-memex`(볼트 메모리), `agent-importers`(Codex 규칙/스킬 이전), `mcp-serve` 또는 Codex 내 임베드 확장(Codex에 Hermes 연결)으로 좁게 붙인다. Hermes가 Codex의 GUI/컴퓨터 사용을 대신한다고 가정하면 안 된다. 실제 로그인/설치/버전/플랜은 사용자 환경에서 확인해야 한다. 실제 구성(Windows/VS Code + Docker/WSL2 + GitHub)은 아래 추가 검토에서 다룬다.

## 1차: 범위/제약

- 분해: (1) 에이전트 코딩/파일 편집, (2) GUI/시각 검토, (3) GUI/화면 제어(Computer Use), (4) 통합/스케줄/모바일/원격, (5) 볼트 데이터 운영(읽기/쓰기/링크/프론트메타/베이스).
- Must: Codex가 볼트/코드 파일을 읽고 편집한다. Obsidian에서 결과를 확인한다. Git/백업이 있다. 시크릿/토큰은 Git 밖에 있다. 승인/샌드박스가 있다.
- Should: `@`로 특정 노트/폴더만 첨부한다. Obsidian 링크/백링크를 유지한다. 원격/장기 작업이 재개된다. 반복 작업을 예약한다.
- Nice: 모바일/원격 제어, 자동 링크 갱신, Bases/그래프 시각 검수, 여러 프로필/모델 라우팅.
- 토폴로지: A 직접(Codex 데스크톱+CLI, Obsidian GUI+MCP/CLI). B Hermes 오케스트레이션(Codex는 도구/CLI, Hermes는 메모리/스케줄/규칙). C 하이브리드(권장): 로컬은 A, OCI/장기는 CLI/SSH, Hermes는 선택 레이어.
- 가정: Windows 11 로컬, OCI Linux, 볼트 Git, ChatGPT 구독/플랜, Obsidian 데스크톱. 이 가정이 틀리면 판정이 바뀐다.
- 잠정 결론: A 기본, C는 조건부, B는 자동화/메모리 요구가 클 때. 결론 변화: 없음(범위 설정 단계).

## 2차: 증거/기능 매트릭스

| 계층 | Codex 데스크톱 | Codex CLI/IDE/클라우드 | Obsidian | Hermes 경유 | 판정/조건 |
|---|---|---|---|---|---|
| 로컬 코드/파일 편집 | 지원 | 지원(CLI/IDE, Cloud는 격리 환경) | 볼트 파일은 대상 아님(앱에서 열기) | 지원(Codex 도구/CLI 호출 시) | 지원. Hermes가 Codex 도구셋을 자동으로 물려받는 건 아님 |
| GUI/시각 검토(프리뷰/스크린샷) | 지원 | 불가(외부 캡처/CLI 출력으로 대체) | GUI 지원 | 부분(Codex 데스크톱에서 확인) | 데스크톱만. CLI/SSH로 GUI 대체 불가 |
| Computer Use/앱 조작 | 지원(macOS/Windows, 지역/플랜) | 데스크톱 기능에 종속/CLI 별도 확인 | 해당 없음 | 부분(Codex 기능 사용, Hermes 조작 아님) | 데스크톱 macOS/Windows. Linux 프리뷰 불가. Windows는 전면/포커스 |
| 원격/모바일 | 지원(맥/윈도우 데스크톱 호스트) | `--remote`/SSH 프로젝트, Cloud | 헤드리스 편집 불가(동기화/발행만) | 부분(별도 게이트웨이/SSH) | 원격 호스트는 맥/윈도우 데스크톱. OCI Linux는 SSH/CLI/구조화 도구 |
| Obsidian 읽기/쓰기 | MCP 플러그인(앱 실행, 로컬 HTTP) | CLI 1.12+(앱 실행) / 직접 파일 | 앱/플러그인 필요 | 지원(`obsidian-memex` 스코프 쓰기/삭제 없음) | 지원(조건). 앱/플러그인 꺼지면 불가 |
| Obsidian 링크/백링크/그래프/베이스 | GUI 확인 필요 | `eval`/개발자 명령으로 검사 가능 | GUI 확인 필요 | 동일(GUI 확인 필요) | 부분. 직접 편집은 링크 갱신 위험 |
| 스케줄/상시 실행 | 세션 기반(Cloud/외부 스케줄 별도) | 세션/`exec`/원격 | 헤드리스 불가 | 지원(Hermes 스케줄러/게이트웨이) | Hermes 또는 systemd/큐/외부 스케줄 필요 |
| 메모리/컨텍스트 | Projects/Memory/AGENTS.md | `~/.codex`/AGENTS.md | 볼트/플러그인 메모리 | 지원(Hermes 메모리/프로필 + memex) | Hermes가 더 통합적. 직접은 수동 |
| 비용/지연 | 기준선 | 기준선 | - | 홉 추가 | 직접 유리. Hermes는 자동화 가치 대비 |
| 설치/유지보수 | 앱/CLI | CLI/SSH | 플러그인/CLI | 확장/플러그인/API | 직접 단순. Hermes 결합도 높음 |

- 반례/주의:
  - Codex 데스크톱의 GUI/프리뷰/컴퓨터 사용/브라우저/앱 조작은 CLI로 대체되지 않는다. CLI는 텍스트/파일/셸 중심이다.
  - Codex Linux 데스크톱 앱은 프리뷰다. Computer Use는 macOS/Windows만이고, Linux 프리뷰에는 없다. Wayland는 실험적이다.
  - Obsidian CLI는 Obsidian 1.12+와 실행 중인 앱을 전제한다. 첫 명령이 앱을 띄울 수 있다. 헤드리스는 Sync/Publish 전용이고 전체 편집기가 아니다.
  - Obsidian MCP 플러그인은 앱 내부에서 도는 로컬 HTTP 서버다. 앱/플러그인이 꺼지면 도달하지 않는다. 직접 파일 MCP는 앱이 없어도 되지만 링크/백링크/베이스 갱신과 GUI 확인이 달라질 수 있어 확인이 필요하다.
  - Codex 원격/모바일은 맥/윈도우 데스크톱 호스트를 전제한다. OCI Linux는 SSH 프로젝트/CLI/구조화 도구로 붙인다. 원격 호스트가 잠들면 원격이 끊긴다.
  - Codex 내 Hermes 임베드는 서드파티 확장이다. Codex 데스크톱의 로컬 플러그인/MCP Apps, Node 22, Hermes 데스크톱 API/REST가 필요하다. ChatGPT 클라우드 엔드포인트가 아니다.
  - `mcp-serve`는 Hermes 대화 기록을 읽고 메시지를 보낼 수 있다. `--tools`는 기본 off지만 켜면 도구 비용이 날 수 있다. 신뢰된 클라이언트에만 쓴다.
  - `obsidian-memex`는 머신의 모든 볼트를 인덱싱할 수 있다. 범위와 소유 폴더를 확인하고, 쓰기 폴더만 승인한다. 삭제 도구는 없다.
- 2차 결론: Hermes를 기본 중간계층으로 두는 설계는 과할 수 있다. Hermes는 메모리/스케줄/규칙 이전에만 붙이고, GUI/컴퓨터 사용은 Codex/Obsidian에 남긴다. 결론 변화: "Hermes 경유 = 대체"가 아니라 "Hermes 경유 = 오케스트레이션/메모리 보조"로 수정.

## 3차: 통합/검증

### 권고 토폴로지
- 로컬 Windows: Codex 데스크톱(최신) + Obsidian 1.12+ + MCP Server 플러그인 + Git. Codex에서 볼트 폴더를 프로젝트로 연다. `@`로 특정 노트/폴더만 첨부한다. `AGENTS.md`에 볼트 규칙/금지/검증 규칙을 둔다. MCP는 `127.0.0.1:27123/mcp` + Bearer 토큰 + 경로/태그 블랙리스트. Obsidian GUI에서 링크/그래프/베이스/렌더링을 확인한다.
- OCI/WSL2: Codex CLI(`codex`, `codex exec`) + Git + bwrap/AppArmor. SSH config. `codex --remote`/SSH 프로젝트. 장기 작업은 systemd/큐 또는 Cloud(GitHub 기반). Linux 데스크톱 앱은 프리뷰이고 Computer Use 없음. OCI에서 볼트 직접 편집은 Git/파일 경로로 하고, Obsidian GUI 확인은 Windows에서 한다. Obsidian MCP localhost는 OCI에서 직접 닿지 않는다. 필요하면 Windows 쪽 터널/VPN/리버스 터널을 쓰고 인터넷에 노출하지 않는다.
- Hermes(선택): `obsidian-memex`로 볼트 메모리(스코프 쓰기/삭제 없음), `agent-importers`로 Codex 규칙/스킬/MCP/권한 이전(미리보기 후 적용), `mcp-serve` 또는 Codex 내 `hermes-chatgpt-extension`으로 Codex에 Hermes 연결. 스케줄/상시 작업은 Hermes 게이트웨이/스케줄러. 로컬 GUI/컴퓨터 사용은 Codex/Obsidian에 남긴다. 확장은 서드파티이고, Codex 로컬 플러그인/MCP Apps + Node 22 + Hermes 데스크톱 API가 필요하다. 클라우드 엔드포인트가 아니다. `agent-importers`는 자격증명 파일을 읽지 않고 secret-looking 값은 제거/목록화한다.
- Git: `automation/...`/`vault/...` 브랜치로 생성/커밋/푸시, 로컬 리뷰/테스트, Obsidian GUI 확인 후 병합. `main` 직접 푸시 금지. 시크릿/`.env`/로그/트랜스크립트는 Git 밖에 둔다.

### @ 사용 규칙
- 파일/폴더 컨텍스트: Codex 데스크톱/CLI에서 `@` 입력 후 워크스페이스 파일 검색, 경로를 프롬프트에 추가한다. CLI는 `/mention`으로 파일을 명시 첨부할 수 있다. 볼트 전체를 붙이지 말고 필요한 노트/섹션만 붙인다.
- Computer Use: `@Computer` 또는 `@AppName`으로 대상 앱을 지정한다. 앱 승인/권한을 먼저 확인하고, 민감한 흐름은 사용자가 남아서 승인한다.
- GitHub 리뷰: PR 코멘트에서 `@codex review` 또는 `@codex review for ...`로 리뷰를 요청한다.
- 플러그인: ChatGPT 표면에서는 작곡기에서 `@`로 플러그인을 고를 수 있다. Codex 데스크톱/CLI의 플러그인 표면과 다를 수 있으므로 실제 UI에서 확인한다.

### 프리플라이트
- 버전/플랜: Codex CLI 0.177.1+(ChatGPT 로그인 시 GPT-6.3 Astra), 데스크톱 최신, Obsidian 1.12+, Node 22(임베드 확장 시).
- 자원: OCI 4/16/200은 CLI/빌드에 충분; 볼트/저장소 크기, 디스크 여유, 백업 확인. 로컬은 GUI/브라우저/컴퓨터 사용용.
- 네트워크/인증: 로그인/SSO/2FA, SSH 키, MCP 토큰, 플랜/허용량. 원격은 호스트가 깨어 있고 온라인/로그인 상태.
- 데이터: 볼트 경로, Git 원격, `.gitignore` 시크릿, 동기화 방식, 백업. OCI에서 볼트 편집 권한과 경로 확인.
- 미확인: 실제 버전/플랜/데스크톱 플러그인 지원/볼트 경로/네트워크.

### 수용 테스트
| 테스트 | 합격 기준 | 실패 시 |
|---|---|---|
| `codex --version`/`codex doctor` | 정상/로그인/모델 선택 | 버전/인증/샌드박스 확인 |
| Codex 데스크톱에서 볼트 열고 `@` 노트 첨부 | 프롬프트에 경로 포함, Codex가 노트 읽음 | 경로/워크스페이스/MCP 확인 |
| MCP로 테스트 노트 생성/읽기/수정/검색 | 인덱싱 후 Obsidian GUI에서 보임, 내용 일치 | 플러그인/토큰/포트/인덱스 확인 |
| 노트 이름 변경(MCP) | Obsidian 위키링크/백링크 갱신 | 실패 시 GUI/직접 편집 전 백업 |
| 민감 경로/태그 블랙리스트 | 읽기/쓰기 거부 | 설정/토큰/권한 확인 |
| GUI 확인(그래프/베이스/렌더링) | 깨짐/오류 없음, frontmatter/JSON 유효 | Codex 수정 되돌리고 원인 수정 |
| 원격/장기: OCI 작업 시작 → 노트북 종료/타임아웃 → 재개 | 중복 작업/데이터 손실 없음, 브랜치/PR/테스트 통과 | 체크포인트/재개는 `codex resume`/큐 확인 |
| Hermes(선택): 임베드/mcp-serve 연결 + 간단한 볼트 질의/스케줄 1회 | 연결/도구/스케줄 상태 정상, 대화 노출 범위 확인 | 확장/플러그인/토큰/백엔드 확인 |
| 보안: 토큰/시크릿 Git 미포함, MCP 인증 켜짐, 로그 권한 | 통과 | 즉시 회수/`.gitignore`/권한 수정 |

### 실패 모드/롤백
- MCP 앱/플러그인 꺼짐/버전 불일치 → 앱/플러그인 재시작, 포트/토큰/버전 확인. 지속 시 MCP 우회: Git/직접 편집 + GUI 확인.
- 링크/프론트메타 손상 → Git 이전 리비전/스냅샷 복원. 직접 편집 전 백업.
- Hermes 확장/플러그인 오류 → 비활성화/제거, 토큰/설정 회수. Codex 직접 경로로 폴백.
- 원격 호스트 슬립/네트워크 → 호스트 깨움/재연결, Cloud/로컬로 폴백.
- 권한 과다 → MCP 블랙리스트/토큰 회수/승인 정책 축소.
- 롤백 순서: 쓰기 중지 → Git/스냅샷 복원 → 토큰/자격증명 회수 → 플러그인/확장 제거 → 스케줄 중지.
- 3차 결론: 직접 기본 + Hermes 선택 레이어가 가장 안전하다. 결론 변화: 최종 권고는 "A 기본, C 하이브리드, B는 조건부".

## 실제 구성 추가 검토: Windows/VS Code + Obsidian(Docker/WSL2) + GitHub

> 이 섹션은 사용자의 실제 구성(Codex 미사용/ChatGPT 구독만, Obsidian Windows, VS Code Windows + WSL 연결, Docker Desktop WSL2 backend/Docker는 VS Code와 별개, 볼트는 WSL2/Docker + GitHub)을 반영한다. 일반 1~3차는 이전 가정 기준이다. 운영 결정은 미결정이다.
- 현재 확인: Docker Desktop(WSL2 backend), Obsidian Windows, VS Code Windows + WSL 연결(작업은 WSL), Docker는 VS Code 내 적용이 아니라 별도 사용. Codex는 쓰지 않고 ChatGPT 구독만 사용. 볼트는 1개, GitHub 최신/자동 커밋이 목표.

### 1차: 범위/제약

- 표면: 이 구성은 Codex 미사용/ChatGPT 구독만이다. Codex Windows 앱과 VS Code Codex 확장은 다른 표면이지만 지금은 쓰지 않는다. Codex를 나중에 쓸 경우 VS Code 확장을 기본, 데스크톱 앱은 GUI/컴퓨터 사용/시각 확인 보조로 둔다. CLI는 필수 아님; 자동화/SSH/장기 큐가 필요할 때만.
- 위치/접근: Docker named volume인지 bind mount인지, WSL2 ext4인지 Windows NTFS인지. Obsidian이 지금 여는 경로가 무엇인지. VS Code가 Windows native인지 Remote-WSL인지 Dev Container인지. 이게 판정을 바꾼다.
- 워크플로: GitHub 원본, 브랜치/커밋/푸시, 리뷰/테스트, Obsidian GUI 확인, 병합. 단일 작성자/단일 작업 사본.
- Must: ChatGPT/프로젝트와 Obsidian이 같은 파일을 본다. Git/GitHub 백업. 브랜치/PR/`.gitignore`/시크릿 분리. 자동 커밋/푸시 설정. Obsidian GUI 확인.
- Should: Docker/WSL2는 Linux 실행/빌드용. `@`/AGENTS.md. LFS/첨부. 백업/복원 테스트.
- Nice: Computer Use/데스크톱 앱, 원격/모바일, 자동 커밋, Hermes 메모리/스케줄.
- 토폴로지: A Windows-native(볼트를 Windows 경로에, VS Code/Obsidian 같은 폴더, Docker는 bind mount/실행용 clone). B WSL/Remote-WSL(볼트가 WSL, Codex는 WSL 확장, Obsidian은 미러/클론). C Docker/Dev Container(볼트를 컨테이너에 bind, Codex는 컨테이너 확장, Obsidian은 호스트 경로/미러).
- 잠정 결론: A가 가장 단순/안전. B/C는 데이터가 반드시 WSL/Docker에 있어야 할 때. GitHub 중심은 맞지만 핵심은 단일 작업 사본/단일 작성자다. 결론 변화: 없음.

### 2차: 증거/반례

| 항목 | 판정/조건 |
|---|---|
| Codex VS Code 확장(Windows) | 지원. VS Code/Cursor/Windsurf, 열린 파일/선택/최근 채팅 컨텍스트, 인라인 diff, Cloud 위임. 로그인/확장 설치 필요 |
| Codex VS Code 확장(WSL/Dev Container) | 지원(조건). 원격 확장 호스트에 설치해야 함. Codex는 Linux로 실행, bwrap 필요. CLI/IDE 로그인 캐시 공유. Dev Container의 `~/.codex` 공유는 읽기/쓰기 노출 위험 |
| Codex Windows 데스크톱 | 지원. GUI/프리뷰/브라우저/플러그인/Computer Use(macOS/Windows, Windows는 전면/포커스). VS Code 확장과 동시 쓰기 금지 |
| ChatGPT 구독만(코드엑스 미사용) | 지원(채팅/프로젝트/파일 업로드). GitHub 연결은 읽기/검색/인용만, 커밋/푸시 불가. 로컬 쓰기/자동 커밋은 Obsidian Git/CLI/Codex 필요 |
| Obsidian Windows + Windows 경로 | 지원. 같은 폴더를 Obsidian/VS Code가 열면 단일 사본 |
| Obsidian Windows + WSL2 | 부분/조건부. `\\wsl$` 직접 열기는 신뢰하기 어려움. WSLSync 같은 미러 플러그인 또는 Windows 경로로 이동/클론. 성능/권한/심볼릭 링크 확인 |
| Obsidian Windows + Docker named volume | 불가(대체: bind mount/클론/VM). 컨테이너 볼륨은 Windows에서 직접 안 보임. bind mount면 호스트 경로와 동일해야 함 |
| Obsidian MCP/CLI | 앱 실행 전제. MCP는 로컬 HTTP; Codex가 Docker/WSL 안이면 localhost는 그 환경이라 `host.docker.internal`/터널/바인드 설정 필요. CLI는 헤드리스 편집 불가(Sync/Publish 전용) |
| GitHub 중심 | 지원. 브랜치/커밋/푸시/PR/병합, `main` 보호, 시크릿 제외, LFS/첨부. 두 작업 사본/동시 편집은 충돌. Obsidian Git 자동 커밋 + Codex/CLI Git 동시 사용 금지 |
| Codex Cloud | 지원(GitHub 기반). 로컬 Docker/WSL 파일/플러그인/컴퓨터 사용에는 직접 접근 못 함. 긴 GitHub 작업엔 유용, 로컬 볼트엔 부적합 |
| Hermes | 선택. 메모리/스케줄/규칙 이전엔 유용. 볼트 동기화/복사본 해결책이 아님. 쓰기 주체로 추가하면 단일 작성자 규칙 위반 |

- 반례/주의:
  - "Windows 버전"이어도 VS Code 창이 Remote-WSL/Dev Container면 Codex는 Linux에서 돈다. 앱 버전보다 확장 호스트/파일 위치가 중요하다.
  - VS Code는 로컬/원격 확장 호스트가 따로다. 한 창에 설치했다고 다른 창/컨테이너에 설치되지 않는다. Codex 사이드바가 실제로 어느 환경에서 도는지 확인.
  - Docker named volume과 bind mount는 다르다. bind mount만 호스트/Windows와 같은 파일을 볼 수 있다.
  - GitHub는 실시간 동기화가 아니다. clone/pull/브랜치/병합이 필요하고, 두 작업 사본은 갈라진다.
  - Codex는 markdown/frontmatter/JSON을 편집할 수 있지만 Obsidian의 Bases/그래프/플러그인/시각 렌더링을 이해한다고 가정하면 안 된다. 이름/이동 시 위키링크/백링크가 깨질 수 있다.
  - `workspace.json`, 캐시/로그, `.trash`는 커밋하지 말고, 플러그인 설정/토큰은 검토한다. 첨부/Canvas는 LFS/외부 저장소 검토.
  - Codex Cloud는 GitHub 기반이라 로컬 Docker/WSL/볼트를 직접 보지 않는다. 로컬 플러그인도 없다.
- 2차 결론: GitHub 중심은 맞다. 하지만 "Docker/WSL2 안"과 "Windows Obsidian"이 같은 파일이 아니면 직접 셋업은 성립하지 않는다. named volume이면 클론/바인드 마운트/미러가 필요하다. ChatGPT-only에서는 Codex의 GUI/CLI 이점이 없고, 자동 커밋은 Obsidian Git/CLI가 담당한다. GitHub는 실시간 동기화가 아니다. 결론 변화: 권고가 "Docker/WSL2 원본 유지"에서 "Windows 작업 사본 + Docker는 실행/바인드"로 바뀔 수 있다.

### 3차: 통합/검증

- 권고(현재): 볼트를 Windows 경로(예: `C:\Users\Administrator\Documents\Hermes_vault`)에 두고, Obsidian과 VS Code(WSL 연결)가 같은 폴더를 연다. ChatGPT 채팅으로 초안/수정안을 받고 Obsidian에서 적용한다. 자동 커밋/푸시는 Obsidian Git 플러그인/CLI. Codex를 쓸 때만 VS Code Codex 확장/WSL 원격 확장 호스트를 추가한다. Docker/WSL2는 실행/빌드용.
- 대안: 데이터를 반드시 WSL2에 두려면 VS Code Remote-WSL + Codex 확장(WSL), Obsidian은 WSLSync 미러/클론 + 단일 작성자/충돌 전략. 반드시 Docker 볼륨에 두려면 Windows 클론을 작업 사본으로 쓰고 Docker는 실행/캐시로. 격리가 꼭 필요하면 Dev Container, 복잡도/보안 비용을 감수.
- Git: 사람/ChatGPT 작업도 `<profile>/<task>` 브랜치 + PR. default/Hermes/직접 지시는 `default/<task>`, 사람 직접은 `human/<task>`. Codex/에이전트 작업은 `codex/<task>/<date>` 브랜치. 커밋/푸시는 브랜치, VS Code diff/test, Obsidian GUI pull/링크/Bases/Graph 확인, PR/병합, `main` 직접 푸시 금지. 자동 커밋/푸시는 `default/<task>`에서만. `human/<task>`와 다른 프로필은 수동/통제된 커밋·푸시 + PR. `main` 자동 푸시 금지. 한 주체만. 시크릿/`.env`/로그/트랜스크립트 제외. 첨부/Canvas LFS.
- 수용 테스트: (1) 볼트가 named volume인지 bind mount인지, Obsidian/VS Code가 같은 경로/작업 트리를 보는지 확인. (2) Codex 확장이 올바른 창/원격 호스트에서 도는지, 테스트 노트 편집 후 Obsidian GUI/Git diff에 반영되는지. (3) `@`/AGENTS.md로 특정 노트만 첨부/규칙 적용. (4) 노트 이름/이동 후 위키링크/백링크/Bases 확인. (5) 브랜치/PR/병합, `main` 보호, 시크릿/LFS 검사. (6) WSL/컨테이너 사용 시 bwrap/로그인/확장 호스트/MCP 접근성 확인. (7) GitHub clone과 Docker 볼륨/WSL export 백업/복원 테스트.
- 롤백: 작성자 중지 → 브랜치/스냅샷 복원 → pull → Obsidian 확인 → 토큰 회수. 미러 충돌은 백업/해시/승자 선택 후 수동 병합. Docker 볼륨은 스냅샷/백업.
- 최종: 현재 구성은 ChatGPT-only + Obsidian Git 자동 커밋/푸시 + Windows 작업 사본. Codex는 선택. B/C 조건부. GitHub 중심 + 단일 작업 사본/단일 작성자가 적합하다. 실제 볼륨/경로/자동 커밋 설정 확인 전에는 확정하지 않는다. 결론 변화: 실제 구성 기준 권고는 "Windows 작업 사본 + ChatGPT 채팅 + Obsidian Git 자동 커밋/푸시"다.

### 이 구성의 장/단점

- 장점: GitHub 기반 백업/이력/브랜치/PR, ChatGPT 채팅으로 초안/수정/요약, Obsidian GUI로 링크/Bases/그래프 확인, VS Code/WSL은 코드/실행용, Docker는 실행/빌드용. 자동 커밋/푸시는 Obsidian Git/CLI가 담당.
- 단점: ChatGPT는 로컬 폴더 자동 접근/직접 쓰기 불가(업로드/붙여넣기/읽기 연결 범위), 자동 커밋은 AI 없이 플러그인/CLI가 한다. 앱 꺼짐/간격/충돌 시 지연, GitHub는 실시간 동기화 아님, 큰 첨부/`.obsidian` 노이즈. GUI/시각 확인은 여전히 사람이 해야 한다.
- Hermes 사용: 반복/장기/상시 작업, 볼트 메모리, Codex 규칙 이전이 필요할 때. 장점/단점은 기존 노트와 동일(홉/비용/권한, 서드파티/버전 결합). 이 구성에선 필수 아님.
- Hermes 미사용: 최소 구성/낮은 결합도/빠른 디버깅. 대신 스케줄/상시/세션 간 메모리는 직접 systemd/큐/AGENTS.md/Projects로 관리. 반복 요구가 커지면 그때 추가.

### 남은 확인

- Docker Desktop(WSL2 backend), Obsidian Windows, VS Code Windows + WSL 연결(작업은 WSL), Docker는 VS Code와 별개. 볼트는 1개, GitHub 최신/자동 커밋 목표.
- Obsidian Git 플러그인 설치됨, `data.json` 없음(자동 커밋/푸시 설정 안 됨). 워킹트리에 미커밋 변경 있음.
- 자동 커밋 간격/자동 푸시/시작 시 Pull 설정 필요. "바로" 커밋은 간격 단축/CLI 감시.
- 볼트도 `<profile>/<task>` 브랜치 + PR인지, 자동 커밋이 `default/<task>`에서만인지 확인. `human`/다른 프로필은 수동. `main` 자동 푸시 예외 여부.
- 이 구성은 기존 OCI 중심 결정과 다르다. 별도 결정/문서로 갱신할지 결정 필요.

## ChatGPT 구독만 쓰는 경우

> Codex/CLI 없이 ChatGPT 웹/앱 채팅만 쓰는 구성. 자동 커밋/푸시는 ChatGPT가 아니라 Obsidian Git 플러그인/CLI가 한다.

### 전제/한계
- ChatGPT 구독 로그인: ChatGPT 웹/앱. Codex는 ChatGPT 플랜에 포함되는 것으로 안내되지만 플랜/표면별 제한이 있다. Codex를 안 써도 ChatGPT 채팅은 된다.
- ChatGPT GitHub 연결: 읽기/검색/인용 중심. 공식 FAQ도 "GitHub 앱은 읽기만, 코드 생성/편집/푸시는 Codex"라고 안내한다. 따라서 ChatGPT 채팅만으로 커밋/푸시는 불가.
- ChatGPT는 로컬 볼트 폴더를 자동으로 읽거나 직접 쓰지 않는다. 파일 업로드/붙여넣기/연결된 GitHub 읽기 범위 안에서 동작한다. 자동 커밋/푸시는 Obsidian Git/CLI의 역할.
- 볼트 1개, GitHub 원본/백업, Windows 작업 사본 1개. VS Code/WSL은 코드/실행용, Docker는 VS Code와 별개.

### 셋팅
1. 볼트 경로/클론: Windows 경로 하나에 `git clone` 1회. 이후에는 새 clone을 반복하지 말고 그 폴더를 계속 연다. 이미 clone이 있으면 `git pull`만.
2. Obsidian/VS Code: Obsidian은 같은 폴더를 vault로 연다. VS Code는 같은 폴더를 창/멀티루트로 연다(코드/검색/커밋 확인용). WSL은 작업/실행용, Docker는 VS Code와 별개.
3. 작업 전 동기화: `git fetch --prune` → `git pull --ff-only`. 로컬 커밋이 있어 ff-only가 실패하면 브랜치/병합으로 해결. Obsidian Git의 "Pull on startup"을 켜면 앱 시작 시 자동.
4. 편집: Obsidian에서 직접 편집하거나, ChatGPT에 관련 노트/섹션을 붙여 수정안을 받고 복사/적용. 볼트 전체 업로드보다 필요한 부분만. Projects/Memory/커스텀 인스트럭션 범위 확인.
5. 자동 커밋/푸시: `default/<task>`(default/Hermes/직접 프롬프트)에서만. `human/<task>`와 다른 프로필은 수동/통제된 커밋·푸시 + PR. Obsidian Git 플러그인은 브랜치 조건을 못 거르므로 자동 커밋은 `default/*` 래퍼/CLI로, 플러그인은 수동/자동 끄기. `main` 자동 푸시 금지. `.gitignore`에 workspace/cache/trash/시크릿 확인. 시크릿/토큰이 커밋되지 않는지 확인.
   - "바로" 자동 커밋은 간격을 짧게 두거나 CLI 파일 감시/별도 플러그인으로 한다. 플러그인 기본은 주기적 commit-and-sync라 키 입력마다 커밋은 아니다.
   - Obsidian이 꺼져 있으면 플러그인은 커밋/푸시하지 않는다. CLI 감시도 프로세스가 켜져 있어야 한다.
6. GitHub 최신 유지: 작업 전 pull + 변경 후 push. "열 때마다 새 clone"은 이전 로컬 미커밋 변경을 버리므로 권장하지 않는다. 한 폴더를 유지하고 pull/push한다. PR 병합 후 원격 `main` 최신 확인 → 로컬 `pull --ff-only` 또는 없으면 `clone`. 여러 기기/동시 편집이 있으면 브랜치/충돌 전략.
7. 검증: `git status`/`git log`/`git pull`, 자동 커밋 후 커밋/푸시 확인. Obsidian GUI에서 링크/Bases/그래프 확인. 시크릿 미포함, 백업/복원 테스트.

### 장/단점
- 장점: Codex/CLI 없이 ChatGPT 채팅으로 초안/수정/요약. 자동 커밋/푸시는 Obsidian Git으로 자동화. GitHub 백업/이력. VS Code/WSL은 코드/실행용.
- 단점: ChatGPT는 로컬 폴더 자동 접근/직접 쓰기 불가(업로드/붙여넣기/읽기 연결 범위). 자동 커밋은 AI 없이 플러그인/CLI가 한다. 앱 꺼짐/간격/충돌 시 지연. GitHub는 실시간 동기화 아님. ChatGPT GitHub 연결은 읽기 전용.
- 적합: ChatGPT 채팅 중심 + 자동 커밋은 플러그인 + 코드/빌드는 VS Code/WSL/Docker. Codex가 필요 없을 때.
- 부적합: ChatGPT가 직접 파일을 편집/커밋/푸시해야 하거나, 여러 기기/동시 편집이 많을 때. 그 경우 Codex/에이전트/로컬 Git 자동화/브랜치 전략이 필요.

## 장/단점: Hermes 사용 vs 미사용

### Hermes 사용
- 장점: 세션/프로필 간 메모리와 컨텍스트를 한 곳에서 관리한다. 반복 볼트 유지보수/장기 작업을 스케줄/상시 실행으로 돌리기 좋다. `agent-importers`로 Codex의 `AGENTS.md`/스킬/MCP/권한을 그대로 옮겨 재입력을 줄인다. `obsidian-memex`로 볼트를 장기 메모리로 쓰고, 스코프 쓰기/삭제 없음으로 위험을 낮춘다. `mcp-serve`/임베드로 Codex 쪽에서 Hermes 대화/스케줄/도구를 호출할 수 있다. OCI 헤드리스 작업과 로컬 GUI 확인을 분리하기 좋다.
- 단점: 에이전트 홉이 하나 더 생겨 지연/토큰/비용이 늘 수 있다. 컨텍스트가 중복되거나 두 루프가 따로 돌아갈 수 있다. Codex 데스크톱 버전/Node 22/Hermes API/서드파티 확장에 결합된다. `mcp-serve`는 대화 기록/메시지에 접근할 수 있어 권한/감사 범위가 커진다. Hermes가 Codex의 GUI/컴퓨터 사용/Obsidian GUI 렌더링을 자동으로 대신하지 않는다. 임베드 확장은 클라우드 엔드포인트가 아니고, 업데이트/호환성 리스크가 있다. 승인/로그/과금이 이원화될 수 있다.
- 적합: 반복 작업/장기 컨텍스트/여러 프로필/상시 실행이 핵심일 때. Codex 규칙을 이미 잘 정리해 두고 Hermes로 오케스트레이션할 때.
- 부적합: 일회성/짧은 작업, GUI/시각/컴퓨터 사용이 핵심, 설정/유지보수를 최소로 하고 싶을 때.

### Hermes 미사용
- 장점: 경로가 짧다. Codex 데스크톱/CLI의 네이티브 기능과 UI/성능/권한을 그대로 쓴다. 추가 브리지/확장/토큰 홉이 없어 지연/비용이 낮다. 디버깅/롤백이 단순하다. Codex 데스크톱의 GUI/프리뷰/컴퓨터 사용/브라우저와 Obsidian GUI의 링크/그래프/베이스를 직접 확인한다. `AGENTS.md` + Obsidian MCP/CLI라는 표준 조합이라 다른 AI/도구와도 호환된다.
- 단점: Codex 채팅/세션/기기 간 컨텍스트가 자동 공유되지 않는다(Projects/Memory/AGENTS.md로 수동 관리). 스케줄/상시 실행이 기본 제공되지 않아 systemd/큐/외부 스케줄을 따로 만들어야 한다. 데스크톱↔CLI↔원격/클라우드 핸드오프를 사람이 이어야 한다. Obsidian 접근은 MCP/CLI/직접 파일 중 선택이 필요하고, 각 방식의 제약(앱 실행, 링크 갱신, 헤드리스 불가)을 수동 관리한다. Codex 설정/AGENTS.md/Obsidian 플러그인/토큰/Git/SSH가 분산돼 드리프트 위험이 있다.
- 적합: 일회성/짧은 작업, GUI/시각/컴퓨터 사용이 핵심, 설정/유지보수 최소가 핵심일 때.
- 부적합: 반복 볼트 유지보수/장기 컨텍스트/상시 실행이 핵심일 때.

## 남은 확인/결정
- 운영 결정: 미결정. 권고는 "직접 기본 + Hermes 선택"이다. B(Hermes 중심)는 반복/상시 요구가 확인될 때만 승격한다.
- 확인 필요: Codex 버전/플랜, Codex 데스크톱의 로컬 플러그인/MCP Apps 지원, Obsidian 1.12+/MCP 플러그인, Linux 호스트에서 Computer Use가 꼭 필요한지, 원격/모바일 필요 여부, Hermes 확장/플러그인 호환성, 실제 비용/한도.
- 실제 구성 확인: Docker Desktop(WSL2 backend), Obsidian Windows, VS Code Windows + WSL 연결(작업은 WSL), Docker는 VS Code와 별개, Codex 미사용/ChatGPT 구독만, 볼트 1개/GitHub 최신. Obsidian Git 자동 커밋/푸시 설정 여부(플러그인 데이터 없음/미커밋 변경). 기존 OCI 중심 결정과 별개다.
- 재시작 로그인: `/opt/data` 마운트로 기존 gh 로그인 유지. `GH_TOKEN`이 Hermes 서비스에 주입되면 저장 토큰 없이도 동작. compose 평문 토큰은 피하고 `.env`/secret 사용. 확인은 호스트에서 `docker exec -it hermes sh -c 'test -n "$GH_TOKEN" && echo GH_TOKEN_SET || echo GH_TOKEN_EMPTY'`; `docker compose exec`는 compose 프로젝트 컨텍스트가 필요할 수 있어 이 환경에서는 `docker exec`가 맞다. 이 Hermes 에이전트 셸에는 docker 소켓이 없어 `docker exec`는 호스트에서 실행해야 한다.
- 볼트 워크플로 결정: 코딩과 동일하게 `<profile>/<task>` 브랜치 + PR. default/Hermes/직접 지시는 `default/<task>`, 사람 직접은 `human/<task>`. 병합 후 원격 `main` 최신 확인 → 로컬 `pull --ff-only`/clone. `main` 자동 푸시 금지(긴급 예외만 사후 기록).
- 자동 커밋 조건: `default/<task>`만. `human`/다른 프로필 수동. Obsidian Git 플러그인 전체 자동은 브랜치 조건을 못 거르므로 래퍼/CLI 사용.
- 판정을 바꾸는 항목: Codex 데스크톱이 로컬 플러그인/MCP Apps를 지원하지 않으면 임베드는 불가하고 `mcp-serve`만 가능하다. OCI Linux에서 Computer Use가 꼭 필요하면 Linux 프리뷰로는 안 되므로 원격 데스크톱 호스트/VM 또는 구조화 도구로 우회한다. 모바일/원격이 필요 없으면 원격 설정을 생략해 단순화한다. 볼트가 Docker named volume이고 Obsidian이 Windows에서 직접 열 수 없으면 클론/바인드 마운트/미러 없이는 직접 셋업이 성립하지 않는다. ChatGPT GitHub 연결은 읽기 전용이라 커밋/푸시는 Obsidian Git/CLI/Codex가 필요하다.
- 미검증: 실제 로그인/설치/버전/플랜/비용/서버/컨테이너 상태. 이 검토는 공식 문서 기반이며, 사용자 환경에서 실행해 확인한 것이 아니다.

## 출처
- ChatGPT Learn: GPT-6.3 Astra, Codex for (almost) everything, Computer Use, Remote connections, Prompting, Developer commands, Sandbox, Linux app, WSL, IDE extension.
- OpenAI Help Center: Connecting GitHub to ChatGPT (read-only), Using Codex with your ChatGPT plan.
- Obsidian Help: Obsidian CLI.
- Obsidian Git plugin docs: commit-and-sync, auto-pull on startup, automatic commits.
- Obsidian Community Plugin: MCP Server (v1.1.10, desktop only, local HTTP MCP).
- ObsidianWSLSync: Windows Obsidian과 WSL 볼트의 미러/동기화 제약.
- Codex in VS Code, Linux/WSL, and Disposable Dev Containers(커뮤니티 가이드): WSL/Dev Container 확장 설치, 로그인 캐시, `~/.codex` 공유 보안 주의.
- Hermes: `hermes-chatgpt-extension` README, Hermes MCP docs, `Hermes 플러그인 추천` 볼트 노트(2026-12-07).
- 접근일: 2026-12-15.
