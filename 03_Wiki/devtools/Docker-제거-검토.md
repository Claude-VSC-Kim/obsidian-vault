---
created: 2026-12-21
status: 신규
security: 일반
status_updated: 2026-12-21
tags: [hermes, docker, wsl2, architecture, migration]
---

# Docker 제거/WSL2 네이티브 개발 검토 (2026-12-21)

- 상위 카테고리: [[devtools]]
- 관련: [[Hermes Docker 게이트웨이 운영]] · [[Hermes Docker 부팅 타이밍 문제]] · [[빌드-중간-화면-확인]] · [[Android-빌드-툴체인-호환성]]

> 미검증: 이 세션은 Docker 컨테이너 안에서 실행되고, WSL2 호스트/Windows와 Docker 데몬은 직접 볼 수 없음. 아래는 컨테이너에서 확인한 사실 + 기존 문서 기반 검토. 운영 결정: Hermes v1.0.4 유지, WSL 네이티브 설치, 작업일 2026-12-22; Docker는 롤백/전환 전 유지.

> 결론: 일상 빌드/QA/웹프리뷰는 WSL2 네이티브가 더 편할 가능성이 큼. 단 Hermes 에이전트가 이 `hermes` 컨테이너에서 돌고 있으면 Docker 제거는 에이전트 중단임. 결정: Hermes v1.0.4 유지/WSL 네이티브 설치/2026-12-22 작업, Docker는 롤백/전환 전 유지. 완전 삭제는 네이티브 Hermes 실행 + adb/USB/빌드/QA 검증 + 백업/롤백 후에 판단.

## 1. 확인된 사실

- 현재: Docker 컨테이너, PID1 `s6-svscan`, systemd 없음, docker.sock 없음, `/mnt/c`/`wsl.exe` 접근 불가. `docker info`는 데몬 없음으로 실패.
- `/opt/data`는 ext4 `/dev/sdf` 바인드 마운트. `/opt/data/tools` 약 3.7G, 여유 약 520G.
- 문서 기준: 컨테이너 `hermes`, 이미지 `nousresearch/hermes-agent:latest`, `-v ~/.hermes:/opt/data`, dashboard 8642. Docker Desktop/WSL2 배경으로 보임.
- 도구: `/opt/data/tools`에 JDK 17/SDK 36/NDK 27.1.12297006/Gradle 9.1.0/rootless nginx. adb는 SDK platform-tools + 호스트 서버 경유. WSL2 네이티브 설치본은 이 안에서 확인 불가.

## 2. 1차: 범위/제약

- 측정 가능한 목표: WSL2에서 Android clean build → APK → `adb install`/실행/`logcat`/`screencap`/`uninstall`, nginx 웹프리뷰, Hermes 게이트웨이/대시보드/텔레그램이 계속 동작. 데이터/권한/롤백 유지.
- Must: Hermes 에이전트 위치, 툴체인 버전, adb/USB, 웹/포트, 파일 경로/권한, CI/재현성.
- Should: 단순함/레이어 감소/파일 I/O/시스템 서비스.
- 토폴로지: A 하이브리드(에이전트 Docker, 개발 WSL2), B 완전 네이티브(Hermes 이동), C Docker는 CI/에이전트만, D 현행.
- 잠정: A 추천, B 조건부, C는 Docker가 CI/에이전트만이면, D는 리스크 큼.

## 3. 2차: 기능 매트릭스

| 기능 | 현재 Docker | WSL2 네이티브 | 판정/조건 |
|---|---|---|---|
| Hermes 에이전트/게이트웨이 | 이 컨테이너에서 실행 | 부분(조건) | WSL2에 Hermes 설치/실행/데이터 이전 필요. 미검증 |
| Android 빌드 | `/opt/data/tools` 툴체인 | 지원(조건) | 동일 버전/경로/라이선스 확인 후 clean build |
| APK 설치/로그/QA | 호스트 adb 서버 TCP 경유 | 부분(조건) | USB는 usbipd/USBIP 또는 adb over TCP. 최대 리스크 |
| 웹프리뷰 | rootless nginx 8080 | 지원(조건) | 포트/localhost/systemd/방화벽 확인 |
| 파일 I/O | ext4 바인드 | 지원(조건) | 프로젝트는 WSL2 ext4(`~/`), `/mnt/c` 회피 |
| systemd/서비스 | 없음(s6) | 지원(조건) | WSL2 systemd 활성화/단위 필요, 아니면 supervisor |
| 재현성/CI | Docker 이미지/Compose | 부분 | CI/팀/클린 빌드는 Docker 유지 가치 |
| 격리/보안 | 컨테이너 경계 | 부분 | Docker도 root 등가; WSL2는 호스트 경계 |
| 백업/복원 | 볼륨/이미지 별도 | 지원(조건) | Docker 볼륨/이미지는 WSL2에 없음. 백업 필수 |
| Windows 통합 | 포트 매핑/localhost | 지원(조건) | WSL localhost forwarding/포트 확인 |

- 반례: Docker 볼륨/이미지는 WSL2 파일시스템에 없음. Docker Desktop 제거는 WSL 통합/재부팅 영향 가능. Hermes 에이전트가 Docker에 의존하면 제거 불가. adb USB가 WSL2에 안 붙으면 현행 호스트 adb 방식을 유지해야 함.
- WSL2 호스트의 실제 도구/경로/버전은 이 세션에서 확인 불가. 사용자 진술과 아래 preflight로 검증 필요.

## 4. 3차: 통합/검증/정리

- 권장 토폴로지: A 하이브리드. Hermes가 WSL2 네이티브로 안정적으로 돌 수 있으면 B, 아니면 Docker 유지. Docker는 CI/클린 빌드/에이전트용으로 남김.
- Preflight/수용 테스트:
  1. `wsl -l -v`, `wsl --status`, `systemctl is-system-running`, `/etc/wsl.conf` 확인.
  2. `java/gradle/adb/nginx` 버전과 `JAVA_HOME`/`ANDROID_HOME`/PATH 확인. 프로젝트는 WSL2 ext4.
  3. Android clean build → APK 서명/ABI → `adb install`/실행/`logcat`/`screencap`/`uninstall`.
  4. nginx HTTP 200/브라우저 렌더/Windows에서 포트 접근.
  5. Hermes 대시보드/텔레그램/도구/파일 경로/재시작 확인(에이전트 이동 시).
  6. Docker 이미지/볼륨 백업 복원 테스트.
- 정리 과정(실행 아님):
  1. 인벤토리: `docker ps -a/images/volumes/networks`, `docker compose ls`, `docker system df`. `hermes`/CI/DB/캐시 식별.
  2. 백업: `docker save`, 볼륨 tar, `docker inspect`/Compose/`.env`, WSL `wsl --export`; 복원 테스트.
  3. WSL2 네이티브 준비/검증, Docker와 병렬 운영.
  4. 기본 명령/스크립트/CI 전환, 모니터링. Docker는 롤백용으로 유지.
  5. 개발 컨테이너/볼륨/네트워크 제거. Docker 의존성 없으면 Engine/Desktop 제거, WSL 통합/헬퍼 정리. 문서/스킬 갱신.
  6. 문제 시 WSL export/import 또는 Docker save/load로 롤백.
- 중단 기준: Hermes가 Docker에 의존, adb/USB 실패, 데이터/권한/빌드/QA 회귀, 복원 테스트 실패, CI 의존성. 이 경우 롤백/하이브리드 유지.

## 5. 범위 축소 재검토 (Hermes/Obsidian만 이동)

> 사용자: 옮길 것은 Hermes와 Obsidian뿐, 나머지는 이미 WSL. Docker 완전 삭제 희망.
- 확인된 사실: compose `hermes` 컨테이너(`nousresearch/hermes-agent:latest`, `restart: no`, `working_dir: /workspace`), 볼륨 `~/.hermes:/opt/data`, `~/hermes-workspace:/workspace`, Windows vault `/mnt/c/Users/Administrator/Documents/Hermes_vault:/opt/data/obsidian_vault`; Web 9119/API 8642, 기존 대시보드 off(`HERMES_DASHBOARD=0`). Docker Desktop, 다른 컨테이너/볼륨 없음(사용자 진술).
- `/opt/data` 8.3G(프로파일 1.5G, 스킬 59M, 로그 25M, 세션 7.2M, state 168M, 크론 116K, `/opt/data/tools` 3.7G 별도). `/opt/data` = WSL2 `~/.hermes` 바인드. WSL에는 `hermes` 실행 파일이 없음(흔한 경로/pipx/uv/npm 확인). 런타임은 컨테이너 `/opt/hermes/bin/hermes`, v1.0.4 (2026.9.24), upstream 3158e077, install method docker, `.venv`; 컨테이너 user root. `/opt/data/obsidian_vault`는 컨테이너에 물린 Windows 볼트 경로(원본은 Windows).
- 볼트 플러그인 `hermes-agent`(baseUrl `http://localhost:8642`)와 `obsidian-git`. UID 1000 hermes.
- 접근 경계: 이 셸은 `/mnt/c`·`wsl.exe`·SSH config/키·docker.sock 없음. 호스트 `byja3n@Claude` 명령은 사용자/호스트에서만 가능(노트). 네이티브 설치/설정 직접 수정에는 SSH/공유/파일 채널 필요.
- SSH 경로: WSL `~/.hermes/.ssh/config` = 컨테이너 `/opt/data/.ssh/config`(같은 바인드). WSL 기본 `~/.ssh/config`와 다름. WSL 확인은 `ssh -F ~/.hermes/.ssh/config wsl ...`, 컨테이너에서는 `ssh wsl ...`.
- compose의 `API_SERVER_KEY`/GitHub 토큰은 채팅에 노출됨. 값은 기록하지 않고 회전 + `.env`/시크릿 저장소로 이동 권장.
- 판정: 조건부 가능/범위 축소. WSL에는 실행 파일이 없고 데이터는 `~/.hermes`, terminal local이라, 네이티브 설치가 추가로 필요. 같은/호환 버전으로 다시 띄우고 Web 9119/API 8642/프로필/크론/스킬/도구를 테스트. 볼트는 Windows 원본이라 이동 불필요; WSL2 native에서 `/mnt/c/...`로 접근 가능. 문제는 네이티브 실행파일/버전/설정, Windows→WSL 8642/9119 접근, 플러그인/프로필/크론, 백업. Docker는 hermes만/볼륨 없음이라 삭제 범위는 단순.
- 백업 오해 정정: `~/.hermes:/opt/data`는 바인드 마운트라 데이터 파일은 같은 것. 컨테이너 삭제로 bind 데이터는 보통 남지만, 이미지/실행 파일(`/opt/hermes`)/실행 상태/경로/권한은 별개. 백업은 데이터 이동이 아니라 일관성/실수/롤백 대비. 암호화는 백업본에 시크릿이 포함될 때 필요하며, 같은 신뢰 범위의 로컬 보관만이면 생략 가능. 전체 백업이 항상 필수는 아님.
- 실행 순서:
  0. 접근: SSH(호스트/포트/키/에이전트) 또는 공유/파일 채널로 `/home/byja3n`, `~/hermes-workspace`, Windows vault 경로 확인. 비밀번호는 채팅에 쓰지 말 것. 파일만 `/opt/data`로 넘겨도 되지만 네이티브 실행파일/설치 수정에는 SSH가 필요.
  1. 호스트/WSL 인벤토리: `docker ps -a/images/volumes/networks/compose/system df`; WSL export; `/opt/data` 암호화 백업(설정+런타임+시크릿 분리) 및 볼트 git/아카이브; 복원 테스트.
  2. Hermes 네이티브: 별도 `HERMES_HOME`/복사본에서 먼저 설치·`hermes doctor`·게이트웨이/Web 9119/API 8642/프로필/크론/스킬/MCP 테스트. 컨테이너 게이트웨이는 Telegram/포트 충돌 방지를 위해 정지(삭제는 보류). 버전/설정 호환 확인.
  3. Obsidian/Windows 볼트: Windows 앱 + Windows vault 유지. 네이티브 Hermes에서 `/mnt/c/Users/Administrator/Documents/Hermes_vault` 접근 확인. Windows→WSL 8642/9119 localhost 포워딩/터널, 플러그인 baseUrl 업데이트/터널, `hermes-agent`/`obsidian-git`/첨부/Git/검색/성능 테스트. 볼트 이동은 원할 때만.
  4. 병렬 운영 후 기본값/시작/Telegram/대시보드/플러그인 전환. Docker 컨테이너는 정지 상태로 유지.
  5. 정리: Hermes 컨테이너/Compose/시작 작업 제거 → 개발 컨테이너/볼륨/네트워크/이미지 → Docker Desktop/Engine 제거(의존성 없을 때) → WSL 통합/헬퍼/문서 갱신 → 재부팅 검증.
  6. 롤백: WSL export/import, Hermes 아카이브, 볼트 git/아카이브, Docker save/load. Docker는 롤백 기간 유지.
- 중단 기준: 네이티브 Hermes 설정/도구/크론/Telegram/대시보드 실패, Obsidian 볼트/플러그인/Git/첨부 실패, UID/데이터 손실, 다른 Docker 의존성 발견, 복원 테스트 실패, WSLg/성능 불가. 이 경우 하이브리드/롤백.
- 확인/결정: WSL SSH 접근 확인(`~/.hermes/.ssh/config`), 버전 v1.0.4 유지, Docker는 hermes/볼륨 없음 확인. 남은 확인: Windows→WSL 9119/8642 접근, "AI ID" 의미, 노출 토큰 회전.

## 6. 결정/다음

- 운영 결정: Hermes v1.0.4 유지, WSL 네이티브 설치, 작업일 2026-12-22. Docker는 롤백/전환 전까지 유지; 조건 충족 전 삭제 금지.
- 작업 전 준비: Hermes 데이터/설정 백업 및 복원 테스트; 네이티브 설치 경로/버전 고정; 별도 `HERMES_HOME`/포트 테스트; UID/권한 확인; Windows→WSL 9119/8642 확인; 토큰 회전; "AI ID" 의미 확인.
- 오늘: WSL 접근/SSH 경로/버전/마운트 확인, 노트 정리. WSL/컨테이너 설정 변경 없음.
- 다음: 내일 설치/테스트 후 전환 준비. 실패 시 Docker/백업 롤백.