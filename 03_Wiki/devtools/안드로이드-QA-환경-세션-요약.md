---
created: 2026-12-21
status: 승인
security: 일반
status_updated: 2026-12-21
tags: [hermes, docker, android, adb, toolchain, qa]
---

# 안드로이드 QA 환경 세션 요약 (2026-12-21)

- 상위 카테고리: [[devtools]]
- 관련: [[Android-빌드-툴체인-호환성]] · [[빌드-중간-화면-확인]] · [[모바일 빌드·배포 프로세스]] · [[네이티브]]

> 범위: Hermes Docker(WSL 내부)의 adb/툴체인/웹 프리뷰 가능성 점검과 도구 설치. 이 환경에 제대로된 Android 프로젝트는 아직 없음. 실기기 설치/실행/로그 QA는 스모크 빌드까지만 확인했고, 실제 앱 배포 QA는 프로젝트 경로 확보 후로 미룸.

## 1. 요청과 결론

- 처음: Hermes Docker가 WSL 안에 있는 상태에서 adb로 디버깅이 가능한지 3회 재귀 검토하고, 가능하면 지금 연결된 폰을 검색/연결해 앱 설치/삭제/로그 확인까지 가능한지 확인 요청.
- 결론: 이 컨테이너에는 USB 장치(`/dev/bus/usb`)와 docker.sock이 없지만, 호스트 adb 서버(`tcp:host.docker.internal:5037`)를 통해 폰 `R3CR402ZJKM`(SM-N981N, Android 13, arm64-v8a)에 접근 가능. adb의 `install`/`uninstall`은 PackageManager까지 도달 확인(없는 파일/패키지 에러), `push`/`pull`/임시 파일 삭제 정상. `am start`/`logcat`/`screencap`은 실제 앱 배포 전이라 미실시. 스모크 APK도 폰에 넣지 않음.
- 사용자 합의 범위: 루트 없는 웹 프리뷰, 컨테이너 내 앱 컴파일, 테스트 기기 설치/스모크 QA. root/apt 시스템 서비스, 포트 80/systemd, 프로덕션 커널/하드웨어 동일, iOS/다중 기기/전체 자동화는 범위 밖.

## 2. 환경/경계

- Hermes 컨테이너: WSL2 위 Docker, uid 1000(hermes), docker.sock 없음, `/dev/bus/usb` 없음, systemd 아님(s6), `/opt/data`는 호스트 바인드 마운트(여유 약 523G, x86_64).
- adb: 호스트 adb가 USB 폰을 봄. 컨테이너는 `ADB_SERVER_SOCKET=tcp:host.docker.internal:5037` + `/opt/data/.local/bin/adb` 래퍼로 접속. `/opt/data/tools/adb-wait-device.sh`, `/opt/data/tools/adb-host-restart.sh`(기본 dry-run) 준비.
- 폰: `R3CR402ZJKM`, SM-N981N, Android 13, arm64-v8a.
- 제약: 이 컨테이너에서 이미지 빌드/컨테이너 재시작/호스트 명령은 docker.sock 없어 불가. 시스템 패키지/apt/root는 불가. 프로덕션 동일성은 범위 밖.

## 3. 웹 프리뷰

- rootless nginx 1.26.3 → `/opt/data/tools/nginx-rootless`, `listen 127.0.0.1:8080`, 설정 테스트/HTTP 200 확인. rewrite/SSL 미포함 빌드.
- 컨테이너 밖 브라우저는 Docker 포트 매핑과 `listen 0.0.0.0:8080`이 필요할 수 있음. 정적/빌드 산출물 프리뷰 기준이며 HMR 개발 서버는 별도.
- 루트 불필요. 포트 80/시스템 nginx는 범위 밖.

## 4. 툴체인 설치 (사용자 공간)

| 항목 | 버전/경로 |
|---|---|
| JDK | 17.0.21.1 (Temurin) → `/opt/data/tools/jdk-17` |
| Android SDK | commandline tools/sdkmanager 12.0 → `/opt/data/tools/android-sdk` |
| SDK 패키지 | platform-tools 37.0.3, platforms 34/35/36, build-tools 34/35/36.0.0, NDK 27.1.12297006 |
| Gradle | 9.1.0 기본, 8.10.2 fallback → `/opt/data/tools/gradle-9.1.0`, symlink `gradle-9.1` |
| 환경 | `/opt/data/tools/env.sh` → `~/.bashrc`/`.profile`. 새 로그인 셸 검증 |

- SDK 라이선스 동의 완료. Python zipfile 추출 후 `chmod +x bin/*`가 필요했던 이슈를 수정하고 스킬/문서에 남김.
- 디스크 약 1.2G 사용, `/opt/data` 여유 523G.

## 5. 빌드 검증

- 스모크 1: AGP 8.5.2/Gradle 8.10.2/compileSdk 35 → `assembleDebug` 성공.
- 스모크 2: AGP 8.13.0/Kotlin 2.1.20/Gradle 9.1.0/SDK 36/build-tools 36.0.0/NDK 27.1.12297006 → `clean assembleDebug` 성공, APK 829,425 bytes, 서명 확인. 경고는 Groovy DSL 다문자열/속성 문법 deprecation(Gradle 10 대비)뿐.
- 첫 스모크에서 manifest의 activity가 application 밖에 있던 오류를 수정함. 도구 자체 문제 아님.
- NDK 네이티브/CMake: 스모크가 순수 Kotlin/Java라 미검증. 실제 네이티브 빌드는 별도 확인 필요.

## 6. 호환성/결정

- AGP 9.1은 Gradle 9.3.1 필요 → 사용자 판단으로 보류.
- Gradle 9.1 공식 테스트는 AGP 8.4–8.12; AGP 8.13은 범위 밖이지만 실빌드 성공.
- Kotlin 2.1.20은 공식 최대 Gradle 8.12.1/AGP 8.7.2. compileSdk 36은 AGP 8.9.1+ 필요 → 공식 매트릭스 밖. 빌드 성공, 경고 있음.
- 채택: AGP 8.13.0 + Gradle 9.1.0 + Kotlin 2.1.20 + SDK 36/build-tools 36.0.0/NDK 27.1.12297006. 기본 `gradle` 9.1.0, 8.10.2 fallback.
- 프로젝트에 Gradle wrapper가 있으면 `gradle-wrapper.properties`의 `distributionUrl`을 9.1.0으로 맞춰야 실제 빌드에 적용됨. 기본 `gradle`만 9.1.0.
- Kotlin 2.2/2.4로 올리는 옵션은 보류. 지금은 2.1.20 + 경고 상태로 진행.

## 7. 현재 상태/남은 일

- 이 환경에 제대로된 Android 프로젝트 없음 → 실제 빌드/설치/실행/로그 QA는 나중에.
- 다음: 프로젝트 경로/모듈/AGP patch/Gradle wrapper 확인 → clean build → APK 확인 → `adb install`/`am start`/`logcat`/`screencap`/`uninstall`.
- adb 기기 연결 유지. 끊기면 wait/restart 스크립트 사용.
- 문서: `Android-빌드-툴체인-호환성.md`, `빌드-중간-화면-확인.md`, 스킬 `android-device-qa` v1.5.0 및 `references/container-toolchain.md`.