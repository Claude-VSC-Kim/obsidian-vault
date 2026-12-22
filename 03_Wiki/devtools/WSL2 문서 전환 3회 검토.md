---
created: 2026-12-22
status: 승인
security: 일반
status_updated: 2026-12-22
tags: [devtools, hermes, wsl2, docs, review]
---

# WSL2 문서 전환 3회 검토

- 상위 카테고리: [[devtools]]
- 관련: [[WSL2 서비스 인벤토리]], [[Docker-제거-검토]], [[Hermes 게이트웨이 운영]], [[Hermes 대시보드(9119) 운영]], [[Hermes 부팅 타이밍 문제 (WSL2)]]

> 목적: Docker 기준으로 작성된 Hermes/운영 문서를 2026-12-22 현재 WSL2 네이티브 서비스 구성에 맞게 갱신하고, 검토·변경·검증 결과를 남긴다. 서비스 상태 변경은 하지 않는다(문서/링크/자산 주석만).

## 1차 — 목표/범위/성공 기준

- 목표: Docker 기반 문서에서 컨테이너/이미지/바인드 마운트/`docker exec`/compose/s6/portproxy 절차가 운영 지시로 남아 있지 않게 한다.
- 범위: `Hermes 게이트웨이 운영`, `Hermes 대시보드(9119) 운영`, `Hermes 부팅 타이밍 문제 (WSL2)`, `software-factory 파이프라인 설정`, `터미널-실행-컨텍스트`, `setup_factory.sh` 자산/원본, devtools/infra 허브, `Docker-제거-검토` 완료 기록.
- 제외: 실행 중인 서비스 재시작/설정 변경, Docker 완전 삭제, 볼트 이동/커밋/푸시, 시크릿 값 기록.
- 성공 기준:
  1. 활성 문서의 명령/경로가 실제 런타임(`~/.hermes`, `systemctl --user`, 8642/9119)과 일치.
  2. Docker 언급은 "과거/레거시/참고" 맥락에만 있고 실행 절차는 아님.
  3. 위키링크/프론트매터(status, security, status_updated) 규칙 준수.
  4. 서비스 인벤토리의 포트/헬스/남은 이슈가 실제 확인값과 일치.

## 2차 — 대안/위험/의존성/롤백

- 대안:
  - A. 기존 Docker 문서를 그대로 두고 새 네이티브 문서를 따로 만든다 → 링크/검색이 분산되고 사용자가 잘못된 절차를 다시 볼 위험.
  - B. Docker 문서를 `04_Archive`로 옮기고 새 문서만 남긴다 → 과거 진단/맥락 손실.
  - C. 채택: 기존 문서를 네이티브 기준으로 갱신/이름 변경하고, Docker 관련 내용은 "과거/레거시" 짧은 섹션으로 유지. `Docker-제거-검토`에 완료 기록 추가.
- 위험:
  - 승인된 노트를 편집하면 승인이 무효화된다 → `status: 승인 대기`, `status_updated` 갱신(승인 변경은 사용자 전용).
  - 볼트 경로 혼동: 실제 Obsidian 원본은 Windows `.../Hermes_vault`. `~/.hermes/obsidian_vault`는 별도 사본/백업 → 편집은 Windows 원본 기준.
  - `setup_factory.sh` 네이티브 모드 추가는 미검증 코드 변경 위험이 큼 → 스크립트 로직은 건드리지 않고 Docker 모드 레거시로 명시.
  - findwelfare 3000 부재 등 실제 서비스 공백은 문서 문제로 위장하지 말고 "확인 필요"로 분리.
- 의존성: Windows vault 쓰기 권한, git 작업트리(현재 clean), 파일 도구 접근. Docker CLI는 이 환경에서 사용 불가(문서화에 영향 없음).
- 롤백: 편집 전 파일 백업/ git working tree로 복원. 서비스 롤백 없음. 스크립트는 원본/자산 모두 변경 없이 유지.

## 3차 — 실행/검증/중단 기준

- 실행: 이름 변경 2건 → 4개 노트 재작성/갱신 → 터미널 컨텍스트/토큰 링크/완료 기록 갱신 → 인벤토리/검토 노트 생성 → 허브 링크 등록.
- 검증:
  - 파일 존재/크기, 프론트매터 status/status_updated.
  - 활성 문서에서 `docker exec`, `/opt/data`, `docker-compose`, `portproxy`, `s6` 검색 → 과거/레거시 문장만 남아야 함.
  - 위키링크 해석 검사(미해결 링크 목록).
  - 서비스 헬스: 4000/5000/8001 `/health` 200, 9119 `/login` 200, 8642 리스닝, 3000 없음.
  - `git status`로 변경 범위 확인(커밋은 별도).
- 중단 기준: 실제 서비스 상태를 확인할 수 없는데 추정으로 채우지 않는다. 볼트 경로가 불분명하면 편집을 멈추고 확인한다. 승인 노트를 `승인`으로 임의 변경하지 않는다.

## 변경 목록 (2026-12-22)

- 이름 변경: `Hermes Docker 게이트웨이 운영.md` → `Hermes 게이트웨이 운영.md`; `Hermes Docker 부팅 타이밍 문제.md` → `Hermes 부팅 타이밍 문제 (WSL2).md`.
- 재작성/갱신: 게이트웨이, 대시보드, 부팅 타이밍, software-factory, 터미널 실행 컨텍스트.
- 링크/허브: devtools.md, infra.md, Hermes 토큰 사용량 절약, Docker-제거-검토(완료 확인 섹션).
- 신규: `03_Wiki/infra/WSL2 서비스 인벤토리.md`, `03_Wiki/devtools/WSL2 문서 전환 3회 검토.md`(이 노트).
- 스크립트: 로직 변경 없음. `setup_factory.sh`에 Docker 모드 전용 주석/네이티브 미지원 에러 메시지만 추가(원본/자산). 네이티브 실행은 문서 절차로 대체.

## 검증 결과

- 4개 핵심 노트 + 인벤토리 프론트매터: 4개 `승인 대기`, 인벤토리 `신규`, `status_updated` 2026-12-22.
- 링크: 신규 노트/허브 링크 해석 성공. devtools.md의 `문서 관리.base`는 `.md`가 아닌 Bases 파일이라 링크 검사 대상에서 제외(정상).
- Stale 패턴: 남은 `docker exec`/`/opt/data`/compose/portproxy/s6 언급은 모두 "과거 Docker 환경/레거시/비교" 문장. 활성 실행 절차 없음.
- 서비스: jobinfo 4000 `/health` 200, openlawmate 5000 `/health` 200, embedding 8001 `/health` 200, 9119 `/login` 200, 8642 리스닝(루트 404 정상), 3000 리스너 없음.
- 볼트: Windows 원본 기준 편집. `~/.hermes/obsidian_vault`는 별도 사본/백업.

## 남은 이슈

- findwelfare 3000 백엔드 부재 → 사이트 유지/비활성화 결정 필요.
- openlawmate-scheduler disabled/inactive, pg-auto-recover inactive/no timer → 정책 확인.
- Docker는 제거 완료(2026-12-22). `/usr/bin/docker` root 소유 심볼릭만 남아 있어 관리자 제거 필요. `~/hermes-src`의 Docker 지원 코드는 소스로 유지.
- `setup_factory.sh`는 네이티브 모드 미지원. 필요하면 별도 네이티브 버전/테스트 후 교체.
