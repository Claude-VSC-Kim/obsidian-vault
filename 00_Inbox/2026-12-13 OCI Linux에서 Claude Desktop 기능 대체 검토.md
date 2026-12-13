---
created: 2026-12-13
status: 승인
security: 일반
status_updated: 2026-12-13
tags: [claude-code, obsidian, oci, git, remote]
---

# OCI Linux에서 Claude Desktop 기능 대체 검토 (초기 광역 검토)

> 이 노트는 초기 광역 검토다. 최종 운영은 [[02_Projects/GitHub-Obsidian 동기화/개요|OCI Claude + Git + Obsidian 운영]]과 [[02_Projects/GitHub-Obsidian 동기화/런북|런북]]을 기준으로 한다.

- 상위 카테고리: [[00_Inbox]]
- 템플릿: [[일반 노트 템플릿]]
- 상태·보안 규칙: [[옵시디언 볼트|볼트 운영 규칙]]

## 최종 운영 요약
- OCI 서버(4 CPU/16GB/200GB SSD)는 비GUI 장기 작업(코딩/리뷰/감사/보안)을 상시 돌린다. 로컬 Windows/VS Code + Obsidian GUI는 UI/UX/짧은 버그/최종 확인.
- 모든 프로젝트 데이터(코드/볼트/비민감 설정)는 Git. 서버는 `automation/...` 또는 `vault/...` 브랜치 생성/커밋/푸시, 로컬 VS Code에서 fetch/checkout/diff/test, Obsidian GUI 확인 후 병합. `main` 직접 푸시 금지.
- 서버 환경 의존/장기 작업은 OCI systemd/큐. GitHub 기반 반복 작업은 Anthropic 클라우드 `/schedule` 보조. `/loop`은 로컬 예약이라 최대 3일이고 컴퓨터가 꺼지면 못 돈다.
- 시크릿/`.env`/로그/트랜스크립트는 Git에 올리지 않고 별도 보관한다.
- 승인: 2026-12-13 개발자님. 이 메모는 초기 광역 검토의 요약이며, 최종 운영은 프로젝트 문서를 기준으로 한다. OCI 실측/배포는 개발자님이 직접 수행하고, 이 볼트에 접속 정보/토큰은 남기지 않는다.

## 초기 광역 검토에서 확인된 제약
- Windows Claude Desktop의 “모든 기능”을 OCI Linux 서버에서 그대로 쓰는 것은 불가. 코어 개발(편집/실행/테스트/git/MCP/플러그인/볼트 CRUD)은 가능.
- Linux Desktop 베타는 컴퓨터 사용/딕테이션 없음. CLI 컴퓨터 사용은 macOS만. SSH는 Code만이고 Cowork는 원격으로 가지 않음.
- Obsidian CLI는 1.12.7+, 앱 실행 전제, 100개 이상 명령. Headless는 Sync/Publish 전용. GUI/드래그앤드롭/로그인 조작은 앱/디스플레이가 필요.
- Remote Control은 세션을 도는 machine이 켜져 있어야 하고 setup-token으로는 불가. 클라우드 세션은 GitHub 기반이라 OCI 파일 직접 접근이 아니다.

## 과거 토폴로지(최종 아님)
- A. Windows Desktop + SSH OCI: 초기 권장안. Desktop UI는 유지되지만 현재 최종안은 로컬 VS Code + Git 중심.
- B. Linux Desktop 베타 on OCI + VNC: 서버에서 GUI가 꼭 필요할 때의 대안. 베타/컴퓨터 사용/딕테이션 제한.
- C. CLI + Obsidian 직접/Headless: 자동화 친화적. 현재 서버 작업의 기본 방향.

## 검증/롤백
- 구체 명령/절차는 [[02_Projects/GitHub-Obsidian 동기화/런북|런북]] 참조: 서버 프리플라이트, 설치/인증, 큐/워커, 브랜치/푸시, 로컬 VS Code/Obsidian 확인, 병합, 예약/플랜, 감사/보안, 검증/롤백.
- 핵심 검증: 서버 재부팅 후 워커/큐 복구, 컴퓨터 꺼진 상태에서 작업 시작, 브랜치 → 로컬 리뷰/테스트 → 병합/Obsidian GUI, 긴 작업 타임아웃 후 `--resume`/체크포인트, 감사 읽기 전용/시크릿 비노출, 큐 중복/디스크/백업.
- 롤백: 워커/타이머 중지 → 문제 브랜치 리셋 또는 `main` 이전 리비전 → 볼트 스냅샷 복원 → 토큰/키 회전.

## 남은 확인
- 최종 결정은 내려짐/승인됨: 서버 4/16/200, Git 중심 브랜치/PR, 플랜/예약 사용. 실제 1회 왕복과 재부팅/타임아웃/재개/디스크/백업 테스트는 개발자님이 직접 수행. 이 볼트에 OCI 접속 정보/토큰은 남기지 않는다.
- 클라우드 예약의 실제 플랜/토글/self-hosted 조건과 Remote Control의 OCI 호스트 동작은 사용자 설정/실측에서 확인.

## 관련 노트
- [[02_Projects/GitHub-Obsidian 동기화/개요|OCI Claude + Git + Obsidian 운영]]
- [[02_Projects/GitHub-Obsidian 동기화/런북|런북]]
- [[02_Projects/GitHub-Obsidian 동기화/결정/2026-12-13 Git 중심 운영 결정|Git 중심 운영 결정]]
- [[Claude Code CLI 토큰 절약]]
- [[AI 설정 인덱스]]
- [[세컨드 브레인 운영 규칙]]

## 출처
- https://code.claude.com/docs/en/desktop.md
- https://code.claude.com/docs/en/desktop-linux.md
- https://code.claude.com/docs/en/headless.md
- https://code.claude.com/docs/en/remote-control.md
- https://obsidian.md/help/cli
- https://obsidian.md/help/headless