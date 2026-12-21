---
created: 2026-12-21
status: 신규
security: 일반
status_updated: 2026-12-21
tags: [android, gradle, agp, kotlin, sdk, compatibility]
---

# Android 빌드 툴체인 호환성 (2026-12)

- 상위 카테고리: [[devtools]]
- 관련: [[안드로이드-QA-환경-세션-요약]] · [[빌드-중간-화면-확인]] · [[모바일 빌드·배포 프로세스]] · [[네이티브]]

> 요약: 요청 설정(build-tools 36.0.0, compileSdk/targetSdk 36, NDK 27.1.12297006, Kotlin 2.1.20, Gradle 9.1)에 맞춰 SDK 36/build-tools 36.0.0/NDK 27.1.12297006/Gradle 9.1.0을 추가함. AGP 버전이 없어 최종 판정은 AGP에 달림. AGP 9.1이면 Gradle 9.3.1이 필요하고(9.1.0 부족), Kotlin 2.1.20은 공식상 Gradle 8.12.1/AGP 8.7.2까지만 지원. AGP 8.13 + Kotlin 2.1.20 + Gradle 9.1.0은 스모크 빌드 성공(경고만).

> 채택(2026-12-21): AGP 8.13.0, Gradle 9.1.0, Kotlin 2.1.20, compileSdk/targetSdk 36, build-tools 36.0.0, NDK 27.1.12297006. AGP 9.1/9.3.1 경로는 보류.

## 현재 설치

| 항목 | 버전/경로 |
|---|---|
| JDK | 17.0.21.1 (Temurin) → `/opt/data/tools/jdk-17` |
| SDK | commandline tools/sdkmanager 12.0 → `/opt/data/tools/android-sdk` |
| SDK 패키지 | platform-tools 37.0.3, platforms 34/35/36, build-tools 34/35/36.0.0, NDK 27.1.12297006 |
| Gradle | 9.1.0 기본 PATH(`/opt/data/tools/gradle-9.1.0`, symlink `gradle-9.1`), 8.10.2 fallback |
| 환경 | `/opt/data/tools/env.sh` → `~/.bashrc`/`.profile` |

## 요청 설정 비교

| 항목 | 요청 | 설치 전 | 설치 후 |
|---|---|---|---|
| buildToolsVersion | 36.0.0 | 35.0.0 | 36.0.0 설치됨 |
| minSdkVersion | 24 | API 레벨, 패키지 아님 | 문제 없음 |
| compileSdk/targetSdk | 36 | platforms 34/35 | platform 36 설치됨 |
| ndkVersion | 27.1.12297006 | 없음 | NDK 설치됨 |
| Kotlin | 2.1.20 | 플러그인(별도 바이너리 아님) | 프로젝트가 해석 |
| Gradle | 9.1 | 8.10.2만 | 9.1.0 별도 설치(기본은 8.10.2) |
| AGP | 미제공 | - | 최종 판정에 필요 |

## 공식 호환성 기준

- **Gradle 9.1.0**: JVM 17 이상 필요 → JDK 17 충족. 공식 테스트는 AGP 8.4–8.12 범위.
- **AGP 9.1**: 최소 Gradle 9.3.1, build-tools 36.0.0, JDK 17, 기본 NDK 28.2.13676358. → Gradle 9.1.0은 AGP 9.1에 부족.
- **AGP 8.13**: 최소 Gradle 8.13, API 36.1 지원, 기본 build-tools 35.0.0/NDK 27.0.12077973. → Gradle 9.1.0은 더 최신이며 스모크 빌드 성공.
- **Kotlin 2.1.20**: 공식 최대 Gradle 8.12.1/AGP 8.7.2. compileSdk 36은 AGP 8.9.1+ 필요 → Kotlin 2.1.20 + API 36은 공식 매트릭스 밖. 스모크 빌드는 성공했지만 공식 지원은 아님.
- Kotlin 2.2.x: Gradle 최대 8.14/AGP 8.10.0. Kotlin 2.4.x: Gradle 최대 9.5.0/AGP 9.1.0.

## 실제 확인

- AGP 8.13.0 + Kotlin 2.1.20 + Gradle 9.1.0 + SDK 36/build-tools 36.0.0/NDK 27.1.12297006: `clean assembleDebug` 성공(829,425 bytes). 경고는 Groovy DSL 다문자열/속성 문법 deprecation(Gradle 10 대비)이며 Kotlin/AGP 실패 아님.
- AGP 9.1 + Gradle 9.1.0: 공식상 Gradle 9.3.1 필요 → 9.1.0은 부적합. 공식 기준이라 별도 테스트하지 않음.
- NDK 네이티브/CMake: 스모크는 순수 Kotlin/Java라 NDK 빌드 미검증. 실제 네이티브 빌드 확인 필요.

## 채택/다음

- 채택: AGP 8.13.0 + Gradle 9.1.0 + Kotlin 2.1.20 + SDK 36/build-tools 36.0.0/NDK 27.1.12297006. 클린 `assembleDebug` 성공. 기본 `gradle`은 9.1.0, 8.10.2는 fallback.
- AGP 9.1이면 Gradle 9.3.1+ 필요. 지금은 9.1.0 유지.
- Gradle 9.1 공식 테스트는 AGP 8.4–8.12; AGP 8.13은 범위 밖이나 실빌드 성공. Kotlin 2.1.20 + API 36은 공식 KGP 매트릭스 밖.
- 실제 프로젝트 빌드로 최종 확인. NDK/CMake 사용 시 네이티브 빌드도 확인.