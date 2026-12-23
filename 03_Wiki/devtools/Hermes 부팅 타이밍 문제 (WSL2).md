---
created: 2026-11-25
tags: [devtools, hermes, wsl2, boot]
status: 승인
security: 일반
status_updated: 2026-12-23
---

# Hermes 부팅 타이밍 문제 (WSL2)

- 상위 카테고리: [[devtools]]
- 관련: [[Hermes 게이트웨이 운영]], [[Hermes 대시보드(9119) 운영]], [[Docker-제거-검토]], [[WSL2 서비스 인벤토리]]

## 증상

WSL2/Windows 재부팅 후 Hermes 터미널을 열면:

- 상태바에 bbata가 아닌 **폴백 모델**(예: opus 4.6) 표시 — bbata 모델 설정이 안 보이는 것처럼 보임
- 대시보드(9119) 미응답 / 인증 게이트 거부 루프 로그 반복
- 텔레그램 연결 안 됨
- 수동 재시작하면 전부 정상 동작

## 현재 부팅 경로

- WSL2 Ubuntu 24.04, `/etc/wsl.conf`에 `systemd=true`, 기본 사용자 `byja3n`.
- `hermes-gateway.service`는 사용자 systemd 서비스, enabled + linger.
- 로그온 시 WSL을 깨우는 시작프로그램 항목은 [[Hermes WSL 자동 시작]]에 정리.
- 유닛: `After=network-online.target`, `Wants=network-online.target`, `Restart=always`, `RestartSec=5`.
- 데이터/설정은 네이티브 ext4 `~/.hermes` (Docker 바인드 마운트 아님). 포트 8642/9119.
- Docker Desktop/작업 스케줄러/`restart: no`는 현재 운영 경로가 아니다.

## 원인 후보

1. 사용자 서비스가 enabled/linger가 아니라 부팅 시 안 뜸 → 수동 시작 전까지 전 기능 미동작.
2. 네트워크보다 먼저 뜨거나 `config.yaml`/프로필이 아직 없음 → 모델 폴백/인증 게이트/텔레그램 실패.
3. 옛 컨테이너가 8642/9119를 점유했다면 네이티브 서비스와 충돌. (Docker는 제거됨; 옛 컨테이너가 남아 있으면 포트 충돌 여부만 확인. 현재 중지할 컨테이너 없음.)
4. `config.yaml`/프로필 손상 또는 권한 문제 → 인증 루프/설정 미적용.

## 확인

```bash
systemctl --user is-enabled hermes-gateway
loginctl show-user byja3n | grep Linger
systemctl --user status hermes-gateway --no-pager
journalctl --user -u hermes-gateway -b -n 200 --no-pager
hermes gateway status
ss -ltnp | grep -E ':(8642|9119)\b'
ls -l ~/.hermes/config.yaml ~/.hermes/.env
ls ~/.hermes/profiles
```

## 해결

- enabled/linger 확인 후 필요하면 `systemctl --user enable --now hermes-gateway`.
- 네트워크/설정 준비 후 시작되도록 필요하면 drop-in으로 `After=` 조정. 기본 유닛은 이미 `network-online.target`을 기다린다.
- 포트 충돌 시 옛 컨테이너 중지: `docker stop hermes` (Docker에 접근 가능할 때). 안 되면 포트 충돌 프로세스 확인.
- config/프로필 복구: 백업(`~/hermes-migration/final-*` 또는 최신) 복원. 고아 레시트는 `cleanup_orphan_receipts.py` 사용.
- 재부팅 검증: WSL 재시작 후 `systemctl --user is-active hermes-gateway`, 9119 `/login` 200, 8642 리스닝, 텔레그램 연결 확인.

## 과거 Docker 환경 (참고)

이전에는 Docker Desktop이 부팅과 동시에 컨테이너를 띄우고, 바인드 마운트가 준비되기 전에 Hermes가 시작해 같은 증상이 났다. 해결은 `restart: no` + Windows 작업 스케줄러 지연이었다. 현재는 네이티브 서비스라 이 절차를 쓰지 않는다. 진단 기록은 [[Docker-제거-검토]] 참고.
