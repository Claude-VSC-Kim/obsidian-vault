---
created: 2026-11-24
tags: [devtools, hermes, dashboard, wsl2]
status: 승인 대기
security: 일반
status_updated: 2026-12-22
---

# Hermes 대시보드(9119) 운영

- 상위 카테고리: [[devtools]]
- 관련: [[Hermes 게이트웨이 운영]], [[Hermes 부팅 타이밍 문제 (WSL2)]], [[Docker-제거-검토]], [[대시보드-9119-안열림-인증게이트]], [[WSL2 서비스 인벤토리]]

## 개요

`hermes dashboard` = 웹 관리 패널(채널·MCP·훅·메모리·세션 등) + 내장 채팅 + 웹 터미널. 브라우저에서 `http://localhost:9119` 접속.

현재 네이티브 구성에서는 별도 `dashboard` 프로세스가 아니라 **`hermes-gateway.service`가 9119에서 Webapp을 제공**한다. `hermes dashboard --status`는 별도 대시보드 프로세스가 없으면 "게이트웨이가 Webapp을 제공한다"고 출력한다. Docker 컨테이너/s6/포트포워딩 구조는 현재 운영 경로가 아니다.

## 필수 구성

`~/.hermes/config.yaml`:

```yaml
dashboard:
  basic_auth:
    username: admin
    password_hash: "<scrypt 해시>"   # 현재 비밀번호는 vault/비밀번호 관리자에 별도 기록
webapp:
  enabled: true
  host: 0.0.0.0
  port: 9119
```

- 2026년 6월 하드닝 이후 **비루프백 바인드(0.0.0.0)는 인증 제공자 필수**. `HERMES_DASHBOARD_INSECURE`는 더 이상 게이트를 해제하지 않음(무시됨).
- 해시 생성 예: `python -c "from plugins.dashboard_auth.basic import hash_password; print(hash_password('비밀번호'))"` (설치 경로/버전에 맞게).
- 로그인 화면 `/login`, API `POST /auth/password-login` (body에 `provider: "basic"` 포함).

## 확인·관리 명령어

```bash
systemctl --user status hermes-gateway --no-pager
hermes dashboard --status
ss -ltnp | grep ':9119'
curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1:9119/login
journalctl --user -u hermes-gateway -n 100 --no-pager
```

- 9119 `/login` 200 = 정상. `/`는 302(로그인 리다이렉트) 가능.
- 8642는 API 포트. 루트 404는 정상(리스닝 확인용).
- Windows에서 안 열리면 `http://localhost:9119` → 안 되면 WSL IP(`hostname -I`)로 시도, 필요하면 Windows 포트프록시. **Docker portproxy가 아니다.**

## 진단 순서 (안 열릴 때)

1. `systemctl --user is-active hermes-gateway` → active인지.
2. `ss -ltnp | grep ':9119'` → 리스너 있는지.
3. `curl -sS -o /dev/null -w '%{http_code}\n' http://127.0.0.1:9119/login` → 200/302면 서버 정상, 브라우저 문제는 포워딩/프록시.
4. 연결 거부인데 리스너 없음 → 게이트웨이 실패/포트 충돌. journal와 `ss` 확인.
5. 200인데 인증 루프 → `dashboard.basic_auth` 확인. 0.0.0.0 바인드인데 인증이 없으면 거부됨.
6. config 변경 후 반영: `systemctl --user restart hermes-gateway` (s6 자동 재기동 같은 개념 없음).

## 과거 Docker 환경 (참고)

이전에는 컨테이너 안 s6가 supervise하고 compose 포트 매핑/portproxy가 필요했다. 당시 9119 무한 재기동·빈 응답 원인은 인증 제공자 미등록/포트포워딩 미등록이었다. 현재는 해당 구조가 아니므로 이 절차를 운영 절차로 쓰지 말 것. 상세는 [[Docker-제거-검토]]/[[대시보드-9119-안열림-인증게이트]].

## 웹 터미널

로그인 후 System 탭:

- **Hermes Console** — `/api/console` 연결 안전 모드(Hermes 내부 명령 위주)
- **Host Terminal** — 실제 셸 PTY 브라우저 구동(인증 게이트 걸려 있어도 사용 가능)

→ 별도 터미널 없이 브라우저 하나로 채팅 + 터미널 + 설정 관리 가능.
