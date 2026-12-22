---
created: 2026-12-21
status: 신규
security: 일반
status_updated: 2026-12-22
tags: [hermes, docker, wsl2, architecture, migration]
---

# Docker 제거/WSL2 네이티브 개발 검토 (2026-12-21)

- 상위 카테고리: [[devtools]]
- 관련: [[Hermes 게이트웨이 운영]] · [[Hermes 부팅 타이밍 문제 (WSL2)]] · [[빌드-중간-화면-확인]] · [[Android-빌드-툴체인-호환성]]

> 2026-12-22 이후: Docker 제거 완료. 이 문서의 '유지' 결정은 당시 계획/이력이며, 현재 운영/롤백 경로는 10번 참고.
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
  4. 기본 명령/스크립트/CI 전환, 모니터링. Docker는 2026-12-22 제거(10번).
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

## 7. 실행 계획 (2026-12-22)

> 상태: 0A/0C/1 완료(백업, 네이티브 설치, 격리 테스트). 컨테이너는 롤백/전환 전 유지. 테스트 게이트웨이는 검증 후 중지해 19119/18642는 비움.

### 목표/범위
- 목표: Hermes v1.0.4를 WSL2 네이티브로 이전. 게이트웨이/Web 9119/API 8642/프로필/크론/스킬/Telegram 유지.
- 범위: Hermes 런타임+데이터(`~/.hermes`), compose/실행 방식, Obsidian 볼트 접근/플러그인. Android 툴체인은 `~/.hermes/tools` 재사용.
- 제외: Docker 완전 삭제(검증 후), 데이터 이전 외 코드 변경, Windows 볼트 원본 이동(원하면 별도).

### 전제/접근
- 이 세션은 Docker 컨테이너에서 실행 중. 호스트 SSH(`wsl`, byja3n)로 WSL Ubuntu 24.04/systemd 접근 확인. 컨테이너 정지는 현재 세션 종료를 뜻하므로 컷오버는 별도 SSH 세션에서 수행.
- 시크릿(`API_SERVER_KEY`, GitHub 토큰)은 compose에 평문. 백업/이전 시 `.env`/시크릿 저장소로 분리하고 회전. 회전 시점/범위는 컷오버에서 확인/승인.

### 0. 백업/사전
- 0A 완료(2026-12-22 14:44~14:50): 이미지 tar, 컨테이너 설정(환경변수 제거), `~/.hermes` tar(cache 제외), compose repo tar, 볼트 tar. `/home/byja3n/hermes-migration/2026-12-22`, 600/700, SHA256SUMS. 복원 테스트: tar 파일 수/핵심 파일, SQLite `integrity_check: ok`, 이미지 load+`--version` OK.
- 0B 다음: 작업트리 상태 확인(볼트 수정 다수, compose repo `setup_factory.sh` 수정) → 커밋/브랜치 여부 결정. 미커밋 변경은 백업에 포함; 마이그레이션 중 건드리지 않음.
- 0C 완료: 설치 경로 `/home/byja3n/hermes-src`(+`.venv`), Python 3.14.9(standalone), v1.0.4/upstream 3158e077, `messaging` extra 설치, `~/.local/bin/hermes` 링크, `.install_method=unknown`. 별도 테스트 홈 `/tmp/hermes-native-test`.

### 1. 네이티브 설치/격리 테스트
- 설치 완료: v1.0.4(upstream 3158e077)를 소스 복사+`uv sync`로 설치. 컨테이너 `/opt/hermes`의 `.venv`/`uv-cache`는 제외하고 새로 빌드해 Python 3.14.9/의존성 재현. `messaging` extra 포함.
- 격리 테스트 완료: `HERMES_HOME=/tmp/hermes-native-test`에 config/.env/auth/profiles/skills/cron 복사(플랫폼 토큰 제거). `hermes doctor` 80 ok/12 warn/0 fail(경고는 대부분 미로그인/선택 기능).
- 게이트웨이 검증: Web `127.0.0.1:19119` 200, API `127.0.0.1:18642` 키 인증 200 + 실제 완료 응답 "OK"(gpt-4o-mini), 볼트 읽기/쓰기 OK. 테스트 게이트웨이는 검증 후 중지해 컨테이너는 무변경.
- 남은 검증: Telegram 어댑터는 테스트 `.env`에서 토큰을 제거해 미실행(컷오버에서 실제 토큰으로 확인). 크론/스킬 실실행은 컷오버 전후 확인.

### 2. 병렬 운영/컷오버 준비
- 네이티브를 기본 시작 방식(systemd unit 또는 사용자 서비스)으로 등록. 컨테이너는 정지 상태로 유지(삭제 보류).
- Windows→WSL 8642/9119 접근, Obsidian 플러그인 `hermes-agent` baseUrl/터널, `obsidian-git`/첨부/Git/검색/성능 테스트. 볼트는 Windows 원본 유지, 필요 시에만 이동.
- 컷오버(별도 SSH): ① 네이티브 최종 정합 백업(컨테이너 정지 후 또는 SQLite online backup) ② 네이티브 시작/포트 8642/9119 ③ 컨테이너 정지/삭제 보류 ④ 플러그인/Telegram/대시보드 전환 확인 ⑤ 실패 시 컨테이너 재시작+백업 복원.
- 컷오버 전: 테스트 게이트웨이(19119/18642) 중지, 네이티브 최종 정합 백업, Telegram 포함 실제 설정으로 전환 확인.
- 주의: 현재 세션이 컨테이너에서 돌기 때문에 컨테이너 정지는 이 세션 종료를 뜻함. 컷오버 전 문서/작업 커밋/백업 완료, 사용자가 세션 종료를 수용할 때 실행.

### 3. 정리(검증 후)
- Hermes 컨테이너/Compose/시작 작업 제거 → 개발 컨테이너/볼륨/네트워크/이미지 → Docker Desktop/Engine(의존성 없을 때) → WSL 통합/헬퍼/문서/스킬 갱신 → 재부팅 검증. 삭제 전 `docker ps -a`/`compose ls`로 의존성 확인.
- 롤백: WSL export/import, `~/.hermes` tar 복원, compose repo/vault 아카이브, Docker save/load. Docker는 롤백 기간 유지.

### 게이트/중단 기준
- 통과: 네이티브 doctor/게이트웨이/Telegram/크론/스킬/볼트/플러그인/성능 정상, 데이터/UID/권한 손실 없음, 복원 테스트 통과.
- 중단/롤백: 네이티브 설정/도구/크론/Telegram/대시보드 실패, 볼트/플러그인/Git/첨부 실패, UID/데이터 손실, 다른 Docker 의존성 발견, 복원 실패, WSLg/성능 불가 → 하이브리드/롤백.

### 남은 확인
- WSL SSH 접근 확인됨(2026-12-22). 버전 v1.0.4 유지. Docker는 hermes 컨테이너 1/볼륨 0 확인.
- Telegram 어댑터는 테스트 `.env`에서 토큰을 제거해 미실행; 컷오버에서 실제 토큰으로 확인. `.install_method=unknown`이라 업데이트는 `uv sync --locked`/소스 갱신을 수동으로.
- Windows→WSL 9119/8642 접근, "AI ID" 의미, 노출 토큰 회전 범위/시점.

## 8. 컷오버 실행 (2026-12-22)

> 네이티브 설치/서비스 준비 완료. 컨테이너는 아직 실행 중이고 서비스는 inactive/disabled. 컷오버 스크립트는 컨테이너 정지 → 최종 백업 → 네이티브 시작 → 검증 → 실패 시 롤백 순서.

### 네이티브 설정 파일
- `/home/byja3n/hermes-workspace/native/README.md`
- `cutover.sh`, `rollback.sh`, `hermes-gateway.service`, `install-service.sh`
- 설치됨: `/home/byja3n/.config/systemd/user/hermes-gateway.service` (inactive/disabled, linger enabled)
- ExecStart/ExecStop: `/home/byja3n/.local/bin/hermes` (PM launcher; `hermes doctor --fix` 후 regular file)
- `HERMES_HOME=/home/byja3n/.hermes`, `OBSIDIAN_VAULT_PATH=/mnt/c/Users/Administrator/Documents/Hermes_vault`, 포트 9119/8642
- 커밋: vault `98cf673` (`default/wsl-hermes-native-2026-12-22`), compose `095bfbb`/ `88f164f` (같은 브랜치)

### 사전 조정
- `/home/byja3n/.hermes/.env`: `GIT_HUB_TOKEN`, `GH_TOKEN` 추가(600). 기존 `API_SERVER_KEY`, `TELEGRAM_BOT_TOKEN` 유지.
- `/home/byja3n/.hermes/.ssh/config`: WSL 키 + 컨테이너 키 두 경로. 네이티브는 WSL 키, 컨테이너는 기존 키 사용.
- 검증용 테스트 홈은 사용 중지; 실제 서비스는 `/home/byja3n/.hermes` 사용.

### 컷오버
- WSL 터미널(에이전트 세션 밖)에서 `cd /home/byja3n/hermes-workspace/native && ./cutover.sh`
- 순서: 컨테이너 정지 → `~/.hermes`/compose repo/볼트 최종 백업 → `systemctl --user enable --now hermes-gateway` → 9119/8642 대기 → `hermes doctor` 실패 시 자동 롤백.
- 로그: `~/hermes-native-cutover.log`, 백업: `~/hermes-migration/final-<timestamp>/`.

### 수동/롤백
- 수동: `docker stop hermes` → 백업 → `systemctl --user enable --now hermes-gateway` → 확인.
- 롤백: `./rollback.sh` 또는 `systemctl --user stop hermes-gateway && docker start hermes`.
- 오류: `hermes doctor`, `systemctl --user status hermes-gateway`, `journalctl --user -u hermes-gateway -n 200 --no-pager`, `ss -ltnp | grep -E ':(8642|9119)\b'`.

### 3회 검토
1. 목표/성공 기준: 모든 설정/데이터/토큰/프로파일/크론/스킬을 그대로 WSL에서 동작, 원래 포트 8642/9119, 컨테이너 정지 후 사용자가 검증 가능, 실패 시 롤백 가능.
2. 대안/위험/롤백: 컨테이너 유지(하이브리드) vs 네이티브 전환. 위험은 포트 충돌, Telegram 이중 폴링, 데이터/UID/권한, 시크릿, 서비스 부팅. 롤백은 컨테이너 재시작 + `~/.hermes` 백업 복원.
3. 실행/검증/중단: 서비스 설치/경로 수정 완료. 컷오버 전 최종 백업, 시작 후 9119/8642/doctor/CLI/볼트 확인. Telegram/크론 실실행은 컷오버 후 확인. 실패 시 자동 롤백.

### 2026-12-22 롤백 분석/수정
- 원인: 컷오버 대기 루프가 9119에서 200만 허용했는데 실제 응답은 302(리다이렉트), 8642는 404. 네이티브 게이트웨이는 정상 기동/Telegram 연결 상태였으므로 롤백은 false positive.
- 수정: web 2xx/3xx, api 2xx/401/403/404/405 허용. 실패 시 rollback.sh에 reason 전달; rollback은 네이티브 stop/disable 후 로그에 reason, 최신 백업, 서비스 상태, 저널, 컷오버 로그, 리스너 기록.
- 검증: 현재 컨테이너 302/404에 고정 로직 READY, rollback 샌드박스에 reason/컨텍스트 기록 확인.
- doctor: `hermes doctor --fix`로 `.local/bin/hermes`를 PM launcher(regular file)로 교체; broken symlink 경고 해소. 남은 경고는 선택 API 키 미설정(치명적 아님).
- cutover: doctor를 `/home/byja3n/.local/bin/hermes` 절대 경로로 호출해 PATH 의존성 제거.
- 백업 `final-20261222-151745` SHA256 OK (6.5GB).
- 정정: 원인은 고아 `gateway.local_policy.v1:<id>` 레시트(옛 `/opt/data` 프로필, `sessions` 행 없음) 14개였음. 라이브에서 삭제하고 테스트 게이트웨이에서 0건 확인. 다음 컷오버에서 확인.
- 다음: `./cutover.sh`를 에이전트 세션 밖 WSL 터미널에서 재실행. 롤백 로그에 reason이 남음.

### 2026-12-22 identity mismatch 원인/정리
- 원인: 옛 컨테이너 프로필(`/opt/data`)의 `gateway.local_policy.v1:<id>` 레시트 14개가 `state_meta`에 남았지만 `sessions` 행이 없음. 네이티브 프로필(`/home/byja3n/.hermes`)과 레시트 프로필이 달라 `_checked_entry`가 거부. 부팅 휴리스틱은 핸드오프 레시트만 정리해서 고아 로컬 레시트는 못 지움.
- 조치: `state-db-pre-cleanup-20261222-153148.db` 백업 후 라이브에서 고아 정책 레시트 14개 삭제(라우팅 28개는 이미 삭제). 현재 세션 `local-585385...`의 행/레시트는 유지, `integrity_check: ok`.
- 검증: 19119/18642 테스트 게이트웨이(복사본)에서 `stored identity mismatch` 0건. 남은 경고는 현재 컨테이너 세션을 임시 프로필에서 본 `session_unattended_unknown` 1건(별개).
- 재발 방지: `native/cleanup_orphan_receipts.py` 추가(dry-run 기본, `--apply`). `sessions` 행이 없는 고아 레시트/라우팅만 삭제.
- 다음 컷오버: 14개 경고는 사라져야 함. 현재 세션의 unknown 경고는 별개.

### 남은 확인
- Telegram/크론/스킬 실실행: 컷오버 후 실제 토큰으로 확인(테스트에서는 토큰 제거).
- 8642/9119의 Windows→WSL 접근/Obsidian 플러그인 연결 확인.
- 커밋 완료: vault `98cf673`, compose `095bfbb`/`88f164f` (브랜치 `default/wsl-hermes-native-2026-12-22`). 푸시/머지 여부는 별도 판단.

## 9. 완료 확인 (2026-12-22)

- 네이티브 게이트웨이: `hermes-gateway.service` active/enabled, linger yes. 9119 `/login` 200, 8642 리스닝, `hermes gateway status` OK.
- 백엔드: jobinfo 4000 `/health` 200, openlawmate 5000 `/health` 200, embedding 8001 `/health` 200.
- 문서: Docker 기반 4개 노트를 네이티브 기준으로 갱신/이름 변경. `setup_factory.sh`는 Docker 모드 레거시로 명시. `터미널-실행-컨텍스트`도 네이티브 기준으로 갱신.
- 남은 확인: findwelfare 3000 리스너 없음, openlawmate-scheduler disabled/inactive, pg-auto-recover inactive/no timer, Docker는 2026-12-22 제거(10번 참고, `/usr/bin/docker` 심볼릭은 관리자 제거 필요).
- 문서 상태: 기존 승인 노트는 편집으로 `승인 대기`로 전환(사용자 승인 필요). 인벤토리는 `신규`.

## 10. WSL Docker 잔여물 정리 (2026-12-22)

- 삭제 완료: `~/.docker`, `~/hermes-workspace/docker-compose.yml`, `docker-compose.example.yml`, `native/cutover.sh`.
- 교체/갱신: `native/rollback.sh`(네이티브 백업 복원 방식으로 변경), `native/README.md`, `~/hermes-workspace/README.md`.
- 미삭제/관리자 권한 필요: `/usr/bin/docker`(root 소유 심볼릭 링크, `/mnt/wsl/docker-desktop/...` 대상). 이 세션에는 sudo 비밀번호가 없어 제거하지 못함. 관리자/Windows에서 제거.
- 유지: `~/hermes-src`의 Docker 지원 코드/파일(소스 일부, 실행 경로 아님). `~/hermes-workspace/hermes-backup`/DB 백업은 비-Docker 백업이라 별도 판단.
- 시크릿: compose의 `API_SERVER_KEY`/GitHub 토큰이 채팅에 노출됨. 값 기록 없이 회전 + `.env`/시크릿 저장소 이동 권장. 파일 삭제는 노출 해소를 보장하지 않음.
- 검증: `command -v docker`는 `/usr/bin/docker`(심볼릭)만 남음. compose 파일/`~/.docker`/`cutover.sh` 없음. `native/rollback.sh`는 백업 없으면 중지/비활성화만 하고 안내.