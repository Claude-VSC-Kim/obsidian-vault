---
created: 2026-11-24
tags: [devtools, hermes, docker]
status: 승인
security: 일반
status_updated: 2026-11-24
---

# Hermes Docker 게이트웨이 운영

- 상위 카테고리: [[devtools]]


## 환경 구성

- 컨테이너 이름 `hermes`, 이미지 `nousresearch/hermes-agent:latest`
- 볼륨 마운트: `-v ~/.hermes:/opt/data` (호스트 `~/.hermes` = 컨테이너 `/opt/data`)
- 포트: `8642` (dashboard)
- 아래 명령은 호스트(컨테이너 외부)에서 실행한다. 헤르메스/에이전트 셸 안에서는 `docker exec` 없이 직접 실행한다. 호스트에서 컨테이너 내부 명령을 실행할 때만 `docker exec hermes ...`; `docker run -it --rm`은 일회성 컨테이너라 쓰지 않는다.

## 게이트웨이 상태 확인·재시작

```bash
docker exec hermes hermes gateway status
docker exec hermes hermes gateway restart
```

- "Running manually, not as a system service" + WSL note 는 이 환경의 정상 표시(장애 아님).
- **heartbeat stale** 경고가 있으면 프로세스는 살아있어도 메시지를 처리하지 못하는 빙어 상태 → 반드시 restart.
- 재시작 후 `sleep 30` 정도 기다린 뒤 status로 heartbeat 경고 소실 확인.

## 텔레그램 설정 검증 순서

1. `.env` 확인: `TELEGRAM_BOT_TOKEN`, `TELEGRAM_ALLOWED_USERS`, `TELEGRAM_HOME_CHANNEL` 값이 비어있지 않은지.
   ```bash
   docker exec hermes sh -c 'grep -iE "telegram" /opt/data/.env | sed "s/=.*/=***/"'
   ```
2. 게이트웨이 정상 기동 확인(status에서 heartbeat 경고 없음).
3. 로그 확인:
   ```bash
   docker exec hermes sh -c 'tail -50 /opt/data/logs/gateway.log | grep -iE "telegram|error"'
   ```
   - `✓ telegram connected` + `polling confirmed healthy` = 연결 정상.
   - **`Blocked unauthorized user <ID>` = 봇 연결은 되지만 해당 ID가 `TELEGRAM_ALLOWED_USERS`에 없음.** 본인 ID를 추가하고 restart.
4. `session_local_recovery: stored identity mismatch` 경고는 구버전 세션 데이터 불일치 — 무해, 무시.

## 알려진 표면 버그 (무시해도 됨)

- `install out of sync (pnpm: not installed or outdated)` — sealed Docker 이미지의 알려진 표면 버그. 기능 영향 없음.
## 텔레그램 봇 등록·설정 순서 (처음부터)

1. **봇 생성**: 텔레그램에서 @BotFather → `/newbot` → 이름·핸들 입력 → **Bot Token** 발급.
2. **토큰 기록**: `.env`(호스트 `~/.hermes/.env`)에 아래 값填入:
   ```
   TELEGRAM_BOT_TOKEN=<발급된 토큰>
   TELEGRAM_ALLOWED_USERS=<본인 Telegram 사용자 ID>
   TELEGRAM_HOME_CHANNEL=<홈 채널/DM chat ID>
   ```
   - 본인 ID는 @userinfobot 등으로 확인. 여러 명은 쉼표 구분 (`id1,id2`).
   - **ALLOWED_USERS에 없는 ID는 "Blocked unauthorized user"로 차단됨** — 이 값이 비어있으면 아무도 못 씀.
3. **게이트웨이 재기동** (변경 사항 반영): 위 "게이트웨이 상태 확인·재시작" 섹션의 재기동 명령 실행.
4. **연결 확인**:
   ```bash
   sleep 30
   docker exec hermes hermes gateway status        # heartbeat stale 경고 없어야 함
   docker exec hermes sh -c 'tail -50 /opt/data/logs/gateway.log | grep -iE "telegram|error"'
   ```
   - 정상: `✓ telegram connected` + `polling confirmed healthy`.
   - `Blocked unauthorized user <ID>`: 연결은 되는데 해당 ID가 ALLOWED_USERS에 없음 → 단계 2에서 ID 추가 후 재기동.
5. **최종 검증**: 텔레그램 앱에서 봇에게 메시지 전송 → 답장 확인.

- 폴링 vs webhook: `TELEGRAM_WEBHOOK_URL` 미설정 시 기본 **롱 폴링**(로컬 서버에 적합). webhook으로 전환하려면 해당 변수 설정 필요.
