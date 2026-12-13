---
created: 2026-12-03
tags: [languages, mobile, native, android, kotlin]
status: 승인
security: 일반
status_updated: 2026-12-07
---

# Kotlin (Android)

- 상위 카테고리: [[languages]]
- 관련 노트: [[archive-20260420/하이브리드]] (크로스 플랫폼 비교)

### 버전
- 최신 stable: **2.4.21** (2026-10-08 릴리스, 2027-12까지 라인 지원). 직전 메이저 2.3.0 (2025-12-16, Java 25 지원).
- Kotlin 자체에는 LTS 개념 없음 — 릴리스 라인당 약 1년 보안 지원.
- Android 빌드 도구체인과 매칭: AGP 9.x 기본 KGP 2.4.20+, Android Studio Rabbit 2 번들.

### 장점
- Google이 2019년부터 공식 권장하는 Android 언어. Play Store 상위 앱 다수가 사용.
- 내장 null safety로 NullPointerException 감소, 간결한 표준 라이브러리로 boilerplate 절감.
- Coroutines/Flow로 구조화된 비동기 처리가 간편.
- **Jetpack Compose는 Kotlin 전용** — 최신 UI 개발에 필수.
- Java 코드와 완전 상호운용(레거시 프로젝트 단계적 마이그레이션 가능).
- Kotlin Multiplatform으로 비즈니스 로직을 iOS 등 타 플랫폼과 공유 가능([[archive-20260420/하이브리드]] 참조).

### 단점
- JVM/ART 기반이라 GC pause 발생 — 저사양 기기에서 메모리 스트레스 시 stutter 가능.
- 일부 최신 JVM 기능은 ART 미지원 → desugaring 필요.
- 컴파일 속도는 K2 도입으로 크게 개선되었으나 대형 프로젝트 clean build는 여전히 느릴 수 있음.

### 학습 곡선
Java 개발자 생산적 수준까지 약 2~4주, idiomatic Kotlin(코루틴 포함)까지 수개월. 신규 입문자에게도 완만한 편.

### 성능·메모리
DEX 바이트코드 → ART(AOT/JIT) 실행. 람다/제네릭 남용 시 코드 크기 증가로 baseline 메모리 상승(R8 최적화로 완화). Android 17부터 RAM 기반 앱 메모리 한도 강제 예정 → R8 shrinking/inlining 권장.

### 주요 라이브러리
- **Jetpack Compose** (Material 3, BOM 2026.11.01 / Compose 1.13)
- Kotlin Coroutines / Flow
- Room, Retrofit, Hilt, Navigation3 등 Jetpack/AOSP 생태계

### 크로스 플랫폼 가능성
Kotlin Multiplatform(Stable)로 Android/iOS/데스크톱/웹/서버 로직 공유. Compose Multiplatform으로 UI까지 공유(iOS Stable since 2025-05). 상세는 [[archive-20260420/하이브리드]].

출처: [kotlinlang.org/docs/releases.html](https://kotlinlang.org/docs/releases.html), [developer.android.com/build/jdks](https://developer.android.com/build/jdks), [developer.android.com/topic/performance/memory-overview](https://developer.android.com/topic/performance/memory-overview)

## 공통 출처
- 공통 출처: [[출처 모음]]
