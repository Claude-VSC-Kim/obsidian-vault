---
created: 2026-12-23
tags: [hermes, wsl2, autostart, systemd, windows]
status: 신규
security: 일반
status_updated: 2026-12-23
---

# Hermes WSL 자동 시작

- 상위 카테고리: [[devtools]]
- 관련: [[Hermes 부팅 타이밍 문제 (WSL2)]], [[Hermes 게이트웨이 운영]], [[Docker-제거-검토]]

## 한 줄 결론

- Hermes 게이트웨이는 systemd 사용자 서비스(`hermes-gateway.service`)다. enabled + linger라 WSL이 뜨면 자동으로 시작된다.
- WSL 자체는 Windows 부팅 때 자동으로 뜨지 않는다. 그래서 로그온 시 WSL을 깨우는 시작프로그램 항목을 둔다.
- VS Code는 WSL을 깨우는 트리거 중 하나일 뿐 필수 의존성이 아니다. tmux는 게이트웨이 의존성이 아니다(대화형 CLI 유지용).
- 이 구성은 백그라운드 게이트웨이만 띄운다. TUI/데스크톱 창은 별도로 실행한다.

## 현재 구성

| 항목 | 값 |
|---|---|
| WSL | Ubuntu 2, Linux 사용자 `byja3n` |
| systemd | `/etc/wsl.conf`에 `systemd=true` |
| 게이트웨이 유닛 | `~/.config/systemd/user/hermes-gateway.service` |
| 활성화 | `default.target.wants` 심볼릭 링크(enabled), `Restart=always` |
| linger | `Linger=yes` |
| 포트 | API 8642, Web 9119 |
| 시작프로그램 | `C:\Users\Administrator\AppData\Roaming\Microsoft\Windows\Start Menu\Programs\Startup\Start WSL Ubuntu.lnk` |
| 런처 | `C:\Users\Administrator\AppData\Roaming\StartWSLHermes.ps1` |

현재 Windows 계정은 `claude\administrator`, 프로필은 `C:\Users\Administrator`다. 다른 계정으로 로그인하면 그 계정 프로필에 다시 등록해야 한다.

## 동작 순서

1. Windows 로그온 → 시작프로그램 `.lnk` 실행.
2. `powershell.exe -WindowStyle Hidden` → `StartWSLHermes.ps1`.
3. `wsl.exe -d Ubuntu -u byja3n -- /bin/true` 실행. distro가 뜨고, 명령은 끝난 뒤 WSL 인스턴스는 계속 살아 있다.
4. `user@1000`(linger) 시작 → `hermes-gateway.service` 시작(enabled).
5. 게이트웨이가 8642/9119를 열고 Telegram/대시보드 트래픽을 받는다.

이건 로그온 시점이다. 부팅 직후 로그인 전에는 안 뜬다. 로그인 전 부팅 단계에서 띄우려면 SYSTEM 서비스/작업이 필요하지만 WSL 사용자 프로필 때문에 권장하지 않는다.

## 런처 스크립트

`StartWSLHermes.ps1`:

```powershell
Start-Process wsl.exe -ArgumentList '-d Ubuntu -u byja3n -- /bin/true' -WindowStyle Hidden
```

`-- /bin/true`는 아무 일도 하지 않는 명령이다. distro를 깨우고 즉시 끝나지만, WSL 인스턴스 자체는 계속 떠 있어서 systemd/user 서비스가 이어서 동작한다. 배포판 이름이나 Linux 사용자가 다르면 이 줄을 수정한다.

## 등록

작업 스케줄러가 아니라 Windows 시작프로그램(Startup 폴더) 바로가다. 현재 계정에서 작업 스케줄러 등록은 권한 거부(`0x80070005`)로 실패해서 이 방식을 썼다.

PowerShell에서 실행:

```powershell
$startup = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\Startup'
$lnk = Join-Path $startup 'Start WSL Ubuntu.lnk'
$ps1 = Join-Path $env:APPDATA 'StartWSLHermes.ps1'
$ws = New-Object -ComObject WScript.Shell
$sc = $ws.CreateShortcut($lnk)
$sc.TargetPath = 'powershell.exe'
$sc.Arguments = "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$ps1`""
$sc.WorkingDirectory = 'C:\'
$sc.WindowStyle = 7
$sc.Save()
```

- `$env:APPDATA`는 현재 Windows 사용자의 Roaming 경로다. 로그온 대상 계정에서 실행해야 한다.
- 현재 `.lnk`는 절대 경로 `C:\Users\Administrator\...`를 쓴다. 다른 계정이면 그 계정에서 위 스크립트를 실행해 다시 만든다.
- `WindowStyle = 7`은 최소화다. PowerShell과 WSL 프로세스는 hidden으로 뜬다.
- 수동 등록: `Win+R` → `shell:startup` → 새 바로가기 → target `powershell.exe`, args `-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File <ps1 경로>`, 시작 위치 `C:\`, 최소화.

## 검증

```powershell
# Windows PowerShell/cmd
wsl -l -v
# 기대: Ubuntu  Running  2
```

WSL 안에서:

```bash
journalctl --user -u hermes-gateway -b | grep "Started hermes-gateway"
ss -ltnp | grep -E ':(8642|9119)\b'
```

런처 직접 테스트:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File C:\Users\Administrator\AppData\Roaming\StartWSLHermes.ps1
echo $LASTEXITCODE
# 기대: 0
```

엔드투엔드는 로그오프/로그인 또는 재부팅 후 확인한다. 현재 확인된 것: `.ps1` 직접 실행 exit 0, `wsl -l -v` Ubuntu Running, 8642/9119 LISTEN, 부팅 시 journal에 `Started hermes-gateway`. 바로가기 포함 전체 로그온 테스트는 다음 로그온에서 확인.

주의: `hermes gateway status`가 일부 셸에서 "stopped"로 오탐할 수 있다. user bus 소켓이 없는 환경이면 `systemctl --user`/status가 실패한다. 실제 판단은 journal, 프로세스 cgroup, 포트로 한다. 게이트웨이 프로세스 cgroup에 `.../hermes-gateway.service`가 보이면 서비스에 잡힌 것이다.

## 주의/한계

- 로그온 기준. 로그인 전 부팅 단계는 아니다.
- Windows 계정별 설정이다. 다른 계정이면 그 계정의 시작프로그램에 다시 만들어야 한다.
- `wsl --shutdown`은 WSL 전체를 멈춘다. 게이트웨이도 같이 멈추고, 다음 WSL 시작이나 로그온 때 복구된다. 로그온 바로가기는 `wsl --shutdown`마다 다시 실행되지 않는다.
- 배포판 이름/사용자(`Ubuntu`, `byja3n`)가 바뀌면 런처를 수정한다.
- 네트워크 준비 전 시작이면 유닛의 `After/Wants=network-online.target`과 `Restart=always`로 재시도한다. 계속 실패하면 journal을 본다. `config.yaml`을 직접 고치지 말고 `hermes config set`을 쓴다.
- 게이트웨이는 상시 프로세스로 메모리를 쓴다(현재 약 600MB RSS 수준). TUI/데스크톱 창은 자동으로 뜨지 않는다. TUI를 띄워두고 터미널을 닫아도 유지하려면 tmux를 쓰면 된다.
- WSL 업데이트/재배포 후에는 distro 이름, 사용자, 런처 경로를 다시 확인한다.

## 롤백/해제

- 시작프로그램 등록 해제: `.lnk`와 `.ps1` 삭제.
- 게이트웨이 자동 시작까지 끄려면 `systemctl --user disable hermes-gateway` (linger는 별도). 단, 이 환경은 user bus가 없어 명령이 실패할 수 있으니 journal/프로세스로 확인한다.
- 작업 스케줄러 대안을 썼다면: `schtasks /delete /tn "Start WSL Ubuntu for Hermes" /f` (현재 구성에는 없음).
- 롤백은 시작 트리거만 해제한다. 게이트웨이 데이터/설정은 건드리지 않는다.

## 변경 이력

- 2026-12-23: 신규 작성. 시작프로그램 방식 등록, `.ps1` 직접 실행 exit 0, WSL Running, 8642/9119 LISTEN 확인. 작업 스케줄러 등록은 권한 거부로 실패. 00_Inbox 초안을 이 노트로 통합.