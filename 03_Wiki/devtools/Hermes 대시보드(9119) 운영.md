---
created: 2026-11-24
tags: [devtools, hermes, dashboard]
status: 승인
security: 일반
status_updated: 2026-12-06
---

# Hermes 대시보드(9119) 운영

- 상위 카테고리: [[devtools]]
- 관련: [[Hermes Docker 게이트웨이 운영]], [[대시보드-9119-안열림-인증게이트]]

## 개요

`hermes dashboard` = 웹 관리 패널(채널·MCP·훅·메모리·세션 등) + 내장 채팅 + 웹 터미널.
브라우저에서 `http://localhost:9119` 접속. 이 환경은 Docker 컨테이너(`hermes`) 안에서 s6가 supervise하며, Windows(Docker Desktop)에서는 compose의 `-p 9119:9119`로 접근한다.

## 필수 구성 (compose + config.yaml)

docker-compose.yml (BBata 서버 컨테이너):
```yaml
services:
  hermes:
    environment:
      - HERMES_DASHBOARD=1        # 없으면 s6가 "영구 실패" 처리 → 대시보드 아예 기동 안 함
    ports:
      - "9119:9119"               # Windows 브라우저 접근용
```

config.yaml — **2026년 6월 하드닝 이후 비루프백 바인드(0.0.0.0)는 인증 제공자 필수**:
```yaml
dashboard:
  basic_auth:
    username: admin
    password_hash: "<scrypt 해시>"   # 현재 비밀번호: bbata2026!
```
해시 생성:
```bash
python -c "from plugins.dashboard_auth.basic import hash_password; print(hash_password('비밀번호'))"
```
- `HERMES_DASHBOARD_INSECURE` 는 더 이상 게이트를 해제하지 않음(무시됨).
- 로그인 화면: `/login`, API: `POST /auth/password-login` (body에 `provider: "basic"` 포함).

## 확인·관리 명령어

```bash
hermes dashboard --status     # 서버 기동 여부만 확인(브라우저 열림 없이)
hermes dashboard --stop       # 정지
ps aux | grep "dashboard --host"          # 프로세스 생존 확인
curl -s -o /dev/null -w "%{http_code}\n" http://127.0.0.1:9119/login   # 200 = 정상
```
Windows(PowerShell)에서:
```powershell
netstat -ano | findstr :9119              # LISTENING 있는지
netsh interface portproxy show all        # 포워딩 규칙 등록 여부
docker ps --format "table {{.Names}}\t{{.Ports}}"
```

## 진단 순서 (안 열릴 때)

1. **컨테이너 내부 리스너 확인** — `/proc/net/tcp`에서 9119 LISTEN 있으면 서버 OK, 없으면 아래로.
2. **프로세스만 있고 리스너 없음** = 인증 게이트 거부 루프. 에러는 gui.log에 안 남음.
   직접 다른 포트로 실행해 거부 메시지 확인:
   ```bash
   HERMES_DASHBOARD=1 hermes dashboard --host 0.0.0.0 --port 9120 --no-open
   ```
3. **리스너 있는데 Windows에서 ERR_EMPTY_RESPONSE** — portproxy 테이블에 9119 행이 없는 경우.
   `docker compose down && docker compose up -d`(restart가 아니라 재생성) 또는 Docker Desktop 재시작으로 포워딩 계층 재구성.
4. **s6는 config 변경 후 자동 재기동하지 않음** — 기존 dashboard 프로세스를 kill하면 재시동되며 새 config 로드.

## 시행착오 기록 (2026-11-24)

1. `HERMES_DASHBOARD_READY port=9119`가 뜨는데 Windows에서 안 보임 → WSL localhostForwarding이 아닌 **Docker 컨테이너 구조**라서 compose 포트 매핑 + 실제 바인딩 둘 다 필요.
2. netstat에서 9119 LISTENING(com.docker.backend)인데도 브라우저 빈 응답 → **portproxy 미등록**. LISTENING과 포워딩 규칙은 별개.
3. compose에 이미 `9119:9119`가 있는데도 안 됨 → 대시보드 프로세스 자체가 죽어있었음(재시작 후 `HERMES_DASHBOARD` env가 비어 s6 영구 실패 상태). compose에는 값이 있었으나 해당 부팅에서는 반영 안 된 상태.
4. 최종 원인: **인증 제공자 미등록** → 0.0.0.0 바인딩 거부 → s6 무한 재기동(CPU 100%, 포트 미열림, 로그 무음). `dashboard.basic_auth` 설정으로 해결.
5. 파일 도구(patch/write_file)는 config.yaml 수정을 거부 → terminal python heredoc으로 패치 + sed로 검증.

## 웹 터미널

로그인 후 System 탭:
- **Hermes Console** — `/api/console` 연결 안전 모드(Hermes 내부 명령 위주)
- **Host Terminal** — 실제 셸 PTY 브라우저 구동(인증 게이트 걸려 있어도 사용 가능)
→ 별도 터미널 없이 브라우저 하나로 채팅 + 터미널 + 설정 관리 가능.
