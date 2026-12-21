---
created: 2026-12-21
tags: [docker, wsl2, hermes, ssh, backup]
status: 신규
security: 일반
status_updated: 2026-12-21
---

# Docker/SSH 경로와 백업 오해

- 상위 카테고리: [[레슨런드]]
- 관련: [[Docker-제거-검토]]

## 증상

- `/opt/data`가 컨테이너와 WSL에서 같은 파일인지 헷갈림. SSH가 `<wsl_ip>`를 못 풀거나 `~/.ssh/config`를 못 읽음.
- 데이터를 복사/백업해야 하는지, 암호화가 필수인지 혼동.

## 원인

- Docker bind mount `/opt/data` = WSL `~/.hermes`는 같은 파일이지만, 컨테이너 내부 경로와 호스트/WSL 경로는 별개. SSH는 passwd 홈(`/opt/data`)을 보고, 셸 `$HOME`은 `/opt/data/home`일 수 있음. 설정에 `< >` 자리표시자를 문자 그대로 넣으면 호스트명으로 해석됨.
- 백업은 데이터 이동이 아니라 일관성/실수/롤백 대비. 암호화는 백업본에 시크릿이 포함될 때 필요하며, 같은 신뢰 범위의 로컬 보관만이면 생략 가능.

## 규칙

- 경로/마운트는 `readlink -f`, `ssh -G`, `docker inspect`로 확인. `~`가 어느 홈인지 명시.
- 설정은 `ssh -F /opt/data/.ssh/config`처럼 명시하거나 실제 홈에 둠. `< >`는 실제 값으로 교체.
- 백업은 바인드 여부/실행 중 DB/시크릿/복원 테스트 기준으로 설계. 전체 암호화가 항상 필수는 아님.
- 실행 파일과 데이터를 구분: Docker 이미지에만 있는 실행 파일은 컨테이너 삭제 시 사라질 수 있음.