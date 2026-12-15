---
created: 2026-12-15
tags: [lesson, git, gh, docker]
status: 신규
security: 일반
status_updated: 2026-12-15
---

# gh 컨테이너 분리/자격증명 경로

- 상위 카테고리: [[레슨런드]]
- 관련: [[02_Projects]] · [[옵시디언 볼트]] · [[에이전트 프로필 Git 규칙]]

## 증상
- Docker에 gh를 설치했다고 생각했는데 에이전트 셸에서 `gh: not found`가 나오고 `git push`는 username을 물었다.

## 원인
- 에이전트 셸은 사용자의 Docker 컨테이너가 아닌 별도 컨테이너다. `/.dockerenv`가 있고 Docker 소켓이 없어 다른 컨테이너에 `docker exec`로 들어갈 수 없다.
- 다른 컨테이너에 gh를 설치해도 이 셸의 PATH에 자동 추가되지 않는다.
- Git credential helper가 `/usr/bin/gh`를 가리켰지만 실제 gh는 `/opt/data/.local/bin/gh`에 있었다.
- gh 토큰은 `/opt/data/home/.config/gh/hosts.yml`에 저장되고 `/opt/data` 지속 마운트로 유지된다.

## 규칙
1. 설치/로그인 전에 `hostname`, `/.dockerenv`, `command -v git gh`, `docker version`으로 실제 실행 환경을 확인한다.
2. 다른 컨테이너에 설치해도 이 셸에 자동 진입하지 않는다. 필요하면 이 컨테이너에 직접 설치하거나 볼륨/소켓 접근을 확인한다.
3. credential helper는 실제 gh의 절대경로 래퍼로 설정한다. `/usr/bin/gh`처럼 없는 경로를 지정하지 않는다.
4. 토큰은 `/opt/data` 같은 지속 마운트에 저장하거나 `GH_TOKEN`/secret으로 주입한다. compose yml의 평문 토큰은 피한다.
5. 자동 커밋/푸시는 `default/<task>`에서만. `human`/다른 프로필은 수동/통제된 커밋·푸시 + PR.
6. 명령 실행 전에 `hostname`, `id`, `ls -l /var/run/docker.sock`, `docker ps`로 컨텍스트를 확인한다. 헤르메스/에이전트 셸이면 `gh`/`git` 직접; 호스트에서 `hermes` 컨테이너 내부일 때만 `docker exec hermes`; docker 소켓이 없으면 docker 명령은 실행 불가다.
7. 현재 이 에이전트 셸: hostname 0b1978fcf56d, uid 1000 hermes, docker 소켓 없음, gh `/opt/data/.local/bin/gh` v2.107.0, 로그인 Claude-VSC-Kim(scopes gist/read:org/repo/workflow), git clean, push dry-run Everything up-to-date. `docker exec`는 호스트에서 `hermes` 컨테이너 내부 명령을 실행할 때만 쓴다.
