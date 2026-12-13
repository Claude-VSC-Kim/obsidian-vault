---
created: 2026-11-25
tags: [devtools, hermes, docker, windows]
status: 승인
security: 일반
status_updated: 2026-12-06
---

# Hermes Docker 부팅 타이밍 문제 (Windows)

- 상위 카테고리: [[devtools]]
- 관련: [[Hermes Docker 게이트웨이 운영]], [[Hermes 대시보드(9119) 운영]], [[대시보드-9119-안열림-인증게이트]]

## 증상

Windows 재부팅 직후 Hermes 터미널을 열면:
- 상태바에 bbata가 아닌 **opus 4.6** 표시 (bbata 모델 설정이 안 보이는 것처럼 보임)
- 대시보드(9119) 미응답 / 인증 게이트 거부 루프 로그 반복
- 텔레그램 연결 안 됨
- 컨테이너를 수동 재시작하면 전부 정상 동작

## 원인

Docker Desktop이 Windows 부팅과 동시에 컨테이너를 기동시킬 때, **바인드 마운트(`-v ~/.hermes:/opt/data`)가 호스트 파일시스템에 완전히 준비되기 전에** Hermes 프로세스가 시작됨.

이때 config.yaml·.env가 비어 보이거나 읽히지 못하면:
- `model.default` → 폴백 모델(opus 4.6) 표시
- `dashboard.basic_auth` → 인증 게이트 거부 → s6 재기동 루프
- `TELEGRAM_BOT_TOKEN` 등 .env → 텔레그램 미연결

수동 재시작 시점에는 바인드 마운트가 이미 준비되어 있어 정상 동작.

## 해결 (사용자 적용 완료)

볼륨 전환이 아니라 **컨테이너 자동 기동을 막고, 로그인 후 지연시켜 수동 기동**하는 방식.

### 0단계: 사전 준비 (최중요)

WSL 터미널에서 compose의 `restart: unless-stopped`를 제거하거나 `restart: "no"`로 변경 후 `docker compose up -d` 실행.
(`docker run`으로 만든 컨테이너라면 `docker update --restart=no hermes`)

이걸 안 하면 Docker Desktop이 부팅 직후 여전히 성급하게 컨테이너를 먼저 켜버림.

### 1~6단계: Windows 작업 스케줄러로 WSL 실행

1. **Win + R** → `taskschd.msc` → 작업 스케줄러 열기
2. 오른쪽 메뉴 **[작업 만들기...]** 클릭 ('기본 작업 만들기' 아님)
3. **[일반]** 탭:
   - 이름: `Hermes 시작`
   - **[사용자가 로그온할 때만 실행]** 선택 (Docker Desktop이 로그인 사용자 환경에서 돌아야 함)
4. **[트리거]** 탭 → 새로 만들기:
   - 작업 시작: **로그온할 때**
   - 고급 설정 → **작업 지연 시간** 체크 → **1분** (없으면 직접 입력)
5. **[동작]** 탭 → 새로 만들기:
   - 프로그램: `wsl.exe`
   - 인수 (둘 중 하나):
     ```
     # ① WSL 내 docker-compose.yml 사용 시 (경로: ~/hermes-workspace)
     bash -lc "cd ~/hermes-workspace && docker compose up -d"
     # (다중 배포판이면: -d Ubuntu -- bash -lc "...")

     # ② docker run으로 만든 컨테이너만 켤 때
     docker start hermes
     ```
6. **[조건]** 탭:
   - "컴퓨터의 AC 전원이 켜져 있는 경우에만 작업 시작" **체크 해제** (노트북 필수)
7. **[확인]** 저장

## 핵심 포인트

- 볼륨(named volume) 전환도 가능하지만, 본인은 **작업 스케줄러 + restart=no** 조합으로 해결.
- 지연 시간 1분이 Docker Desktop + 바인드 마운트 준비 시간을 확보.
- `restart: unless-stopped` 제거가 가장 중요 — 이게 있으면 스케줄러와 무관하게 Docker Desktop이 부팅 즉시 컨테이너를 띄움.

## 관련
- 대시보드 인증 게이트 루프 상세: [[대시보드-9119-안열림-인증게이트]]
- 전체 Docker 운영 지식: [[Hermes Docker 게이트웨이 운영]]
