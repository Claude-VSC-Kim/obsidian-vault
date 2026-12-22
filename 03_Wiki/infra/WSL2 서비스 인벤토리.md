---
created: 2026-12-22
status: 승인
security: 일반
status_updated: 2026-12-22
---

# WSL2 서비스 인벤토리 (2026-12-22)

- 상위 카테고리: [[infra]]
- 관련: [[Docker-제거-검토]], [[Hermes 게이트웨이 운영]], [[Hermes 대시보드(9119) 운영]], [[software-factory 파이프라인 설정]]

## 확인 환경

- WSL2 Ubuntu 24.04, `/etc/wsl.conf`에 `systemd=true`, 기본 사용자 `byja3n`, `Linger=yes`.
- 확인 시점: 2026-12-22 KST. `systemctl is-system-running` = running.
- 볼트: `/mnt/c/Users/Administrator/Documents/Hermes_vault` (`OBSIDIAN_VAULT_PATH`). `~/.hermes/obsidian_vault`는 별도 작업 사본/백업이지 Obsidian 원본이 아니다.

## 서비스 목록

| 서비스 | 포트/바인딩 | 실행/관리 | 상태/헬스 | 역할 |
|---|---|---|---|---|
| nginx | `0.0.0.0:80`, `0.0.0.0:443` | systemd `nginx` (enabled) | active | 4개 사이트 프록시/정적/PHP |
| postgresql | `0.0.0.0:5432`, `[::]:5432` | systemd `postgresql` (enabled) | active, PostgreSQL 16.16 | 앱 DB |
| php8.3-fpm | Unix socket | systemd `php8.3-fpm` (enabled) | active, PHP 8.3.6 | PHP 처리 |
| jobinfo-backend | `0.0.0.0:4000` | systemd `jobinfo-backend` (root) | active, `/health` 200 | NationalJobInfo API (Node) |
| openlawmate-backend | `127.0.0.1:5000` | systemd `openlawmate-backend` (byja3n) | active, `/health` 200 | OpenLawMate API (Node) |
| openlawmate-embedding | `127.0.0.1:8001` | systemd `openlawmate-embedding` (byja3n) | active, `/health` 200 | BGE-M3 임베딩 (uvicorn) |
| openlawmate-scheduler | - | systemd (disabled) | inactive/dead | 증분 동기화 스케줄러(선택) |
| hermes-gateway | `127.0.0.1:8642`, `0.0.0.0:9119` | 사용자 systemd `hermes-gateway` (byja3n, enabled+linger) | active, gateway status OK, 9119 `/login` 200, 8642 root 404(API) | Hermes 게이트웨이/Web 대시보드 |
| pg-auto-recover | - | systemd oneshot (inactive) | dead, 타이머 없음 | PostgreSQL 자동 복구(수동/필요 시) |
| ssh / fail2ban | `0.0.0.0:22` | systemd (enabled) | active | SSH/로그인 보안 |

## nginx 사이트

| 사이트 | server_name | 백엔드/루트 | 비고 |
|---|---|---|---|
| default | `_dev.zekky.dev` | `/var/www/html` + PHP-FPM | 메인/개발 서브도메인, phpmyadmin |
| findwelfare | `findwelfare.zekky.dev` | `http://localhost:3000` | **3000 리스너 없음** → 502 가능, 확인 필요 |
| jobinfo | `jobinfo.zekky.dev` | `http://localhost:4000` | `/health` 프록시 |
| openlawmate | `openlawmate.com`, `www.openlawmate.com` | `https://localhost:5000` + `/home/openlawmate/www` | SPA/OAuth/결제 프록시 |

## 확인/운영 명령

```bash
systemctl --user status hermes-gateway --no-pager
systemctl status nginx postgresql php8.3-fpm jobinfo-backend openlawmate-backend openlawmate-embedding --no-pager
ss -ltnp | grep -E ':(80|443|3000|4000|5000|5432|8001|8642|9119)\b'
curl -sS -o /dev/null -w '%{http_code}\n' http://127.0.0.1:4000/health
curl -sS -o /dev/null -w '%{http_code}\n' http://127.0.0.1:5000/health
curl -sS -o /dev/null -w '%{http_code}\n' http://127.0.0.1:8001/health
curl -sS -o /dev/null -w '%{http_code}\n' http://127.0.0.1:9119/login
```

- 4000/5000/8001의 루트 `/`는 404일 수 있다. `/health` 200을 헬스 체크로 쓴다.
- 9119 `/`는 302(로그인), `/login` 200이 정상.
- 8642는 API 루트 404가 정상(리스닝 확인용).

## 문서 연결

| 문서 | 대상 |
|---|---|
| [[Hermes 게이트웨이 운영]] | Hermes 게이트웨이/텔레그램/로그 |
| [[Hermes 대시보드(9119) 운영]] | 9119 Webapp/인증/진단 |
| [[Hermes 부팅 타이밍 문제 (WSL2)]] | 부팅/서비스 순서/포트 충돌 |
| [[software-factory 파이프라인 설정]] | 프로필/Kanban/네이티브 경로 |
| [[Docker-제거-검토]] | Docker→네이티브 전환/롤백 이력 |

## 남은 확인/이슈

- `findwelfare.zekky.dev`의 3000 백엔드가 없다. FindWelfare를 계속 쓸지, 사이트를 비활성화할지 결정 필요. 문서를 고치는 문제와 별개로 실제 서비스 상태 확인 대상.
- `openlawmate-scheduler`는 disabled/inactive. 필요할 때 enable.
- `pg-auto-recover`는 inactive이고 타이머가 없다. 자동 복구가 필요한 정책인지 확인.
- Docker는 2026-12-22 제거(Windows Desktop + WSL CLI/설정/compose 정리). `/usr/bin/docker`는 root 소유 심볼릭 링크로 남아 있어 관리자 권한 제거 필요. 컨테이너/이미지는 운영/롤백 대상 아님.
- `~/.hermes/obsidian_vault`(68개)와 Windows 원본 vault(145개)가 별개로 존재. 문서 편집/저장은 Windows 원본 기준으로 한다.
