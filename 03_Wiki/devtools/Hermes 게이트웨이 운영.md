---
created: 2026-11-24
tags: [devtools, hermes, wsl2]
status: 승인 대기
security: 일반
status_updated: 2026-12-22
---

# Hermes 게이트웨이 운영

- 상위 카테고리: [[devtools]]
- 관련: [[Hermes 대시보드(9119) 운영]], [[Hermes 부팅 타이밍 문제 (WSL2)]], [[Docker-제거-검토]], [[WSL2 서비스 인벤토리]]

## 현재 구성 (2026-12-22 기준)

- Hermes v1.0.4 (upstream 3158e077), 설치 `/home/byja3n/hermes-src`, 데이터/설정 `~/.hermes`.
- 사용자 systemd 서비스 `hermes-gateway.service` (실행 계정 `byja3n`, enabled + linger).
- 포트: API `8642`, Web `9119`. 게이트웨이 프로세스가 둘 다 제공.
- 프로필: `~/.hermes/profiles/{default,pm,designer,architect,dev,qa}`.
- 토큰/시크릿: `~/.hermes/.env` (600). 설정: `~/.hermes/config.yaml`.
- 로그: `journalctl --user -u hermes-gateway` (필요 시 `~/.hermes/logs/gateway.log`).
- Docker는 2026-12-22 제거됨. 운영/롤백 대상 아님. `~/hermes-migration`에는 DB 백업(`state-db-pre-cleanup-*.db`, 161M)만 남아 있음(비-Docker).

## 상태 확인·재시작

```bash
systemctl --user status hermes-gateway --no-pager
systemctl --user is-enabled hermes-gateway
hermes gateway status
systemctl --user restart hermes-gateway
```

- `hermes gateway status`에 `✓ User gateway service is running`, `✓ Systemd linger is enabled`가 있으면 정상.
- **heartbeat stale** 경고가 있으면 프로세스는 살아 있어도 메시지를 처리하지 못하는 상태 → restart. 재시작 후 30초 뒤 status로 경고 소실 확인.
- 서비스 재시작은 `systemctl --user restart`를 기본으로 한다. CLI `hermes gateway restart`는 내부 재시작이라 서비스 단위와 다를 수 있다.
- 부팅 자동 시작은 enabled + linger에 의존한다. `loginctl show-user byja3n | grep Linger`로 `Linger=yes` 확인.

## 텔레그램 설정 검증 순서

1. `~/.hermes/.env`의 키만 확인 (값은 출력하지 않는다):
   ```bash
   grep -iE 'telegram' ~/.hermes/.env | sed 's/=.*/=<set>/'
   ```
2. 게이트웨이 정상 기동 확인 (status에서 heartbeat 경고 없음).
3. 로그 확인:
   ```bash
   journalctl --user -u hermes-gateway -n 200 --no-pager | grep -iE 'telegram|error'
   ```
   - `✓ telegram connected` + `polling confirmed healthy` = 연결 정상.
   - **`Blocked unauthorized user <ID>` = 봇 연결은 되지만 해당 ID가 `TELEGRAM_ALLOWED_USERS`에 없음.** 본인 ID를 추가하고 restart.
4. `session_local_recovery: stored identity mismatch` 경고는 옛 컨테이너 프로필의 고아 레시트 때문일 수 있다. 네이티브 전환 후 `~/hermes-workspace/native/cleanup_orphan_receipts.py`로 고아 항목을 정리한다. 현재 세션 관련 경고는 별개일 수 있으니 건별 확인.

## 텔레그램 봇 등록·설정 순서 (처음부터)

1. **봇 생성**: 텔레그램에서 @BotFather → `/newbot` → 이름·핸들 입력 → **Bot Token** 발급.
2. **토큰 기록**: `~/.hermes/.env`에 아래 값 추가:
   ```
   TELEGRAM_BOT_TOKEN=<발급된 토큰>
   TELEGRAM_ALLOWED_USERS=<본인 Telegram 사용자 ID>
   TELEGRAM_HOME_CHANNEL=<홈 채널/DM chat ID>
   ```
   - 본인 ID는 @userinfobot 등으로 확인. 여러 명은 쉼표 구분 (`id1,id2`).
   - **ALLOWED_USERS에 없는 ID는 "Blocked unauthorized user"로 차단됨** — 비어있으면 아무도 못 씀.
3. **게이트웨이 재기동**: `systemctl --user restart hermes-gateway`.
4. **연결 확인**:
   ```bash
   sleep 30
   hermes gateway status        # heartbeat stale 경고 없어야 함
   journalctl --user -u hermes-gateway -n 100 --no-pager | grep -iE 'telegram|error'
   ```
   - 정상: `✓ telegram connected` + `polling confirmed healthy`.
   - `Blocked unauthorized user <ID>`: ID는 추가했는데도 안 되면 재시작/캐시 확인.
5. **최종 검증**: 텔레그램 앱에서 봇에게 메시지 전송 → 답장 확인.

- 폴링 vs webhook: `TELEGRAM_WEBHOOK_URL` 미설정 시 기본 **롱 폴링**(로컬 서버에 적합). webhook으로 전환하려면 해당 변수 설정 필요.

## Docker 시절과 차이

- 이전: 컨테이너 `hermes`, `/opt/data` 바인드, `docker exec`로 명령 실행.
- 현재: 네이티브 WSL2, `~/.hermes`, systemctl/journalctl 직접 실행. 포트 8642/9119는 동일.
- 과거 Docker 장애(바인드 마운트 타이밍, s6, portproxy)는 [[Docker-제거-검토]]와 부팅 노트 참고. 운영 절차로 다시 쓰지 말 것.
