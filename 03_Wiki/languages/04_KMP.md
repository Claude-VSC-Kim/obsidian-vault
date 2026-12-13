---
created: 2026-12-03
tags: [languages, mobile, hybrid, kotlin-multiplatform, kotlin]
status: 승인
security: 일반
status_updated: 2026-12-07
---

# Kotlin Multiplatform (KMP)

- 상위 카테고리: [[languages]]
- 관련 노트: [[01_Kotlin]], [[01_Dart-Flutter]], [[06_Common]]

### 버전
- **Kotlin 2.4.21** (current stable, 2026-11). KMP IDE plugin 0.9+, Kotlin Toolchain 0.14 (2026-11, TestFlight publishing 지원).
- **Compose Multiplatform iOS stable** (2026). KMP는 2023-11부터 Stable.

### 장점
- 비즈니스 로직 공유 시 **네이티브 성능 유지**: Android은 JVM bytecode, iOS는 Kotlin/Native ARM binary로 컴파일되어 런타임 브릿지 없음.
- UI는 각 플랫폼 네이티브(Jetpack Compose / SwiftUI) 사용 가능하여 **네이티브 feel 완벽 보존**.
- JetBrains·Google 공식 지원, Jetpack 라이브러리 KMP-ready(room, datastore, lifecycle, navigation3 등).
- Forbes·Duolingo·Cash App 등 프로덕션 검증, 개발자 채택률 1년 새 7%→18%.
- Gradle-based 빌드로 Android 개발 워크플로우와无缝 연결.

### 단점
- iOS UI 공유 시 Compose Multiplatform이 Skia 렌더러를 번들하여 **baseline 메모리 +15-25MB**, fast fling 시 fps 저하 보고.
- Swift 인터опера빌리티(expect/actual, cinterop) 학습 필요, iOS 팀은 Kotlin 코드 리뷰 부담.
- UI 전체 공유 시 네이티브 대비 빌드 시간 증가, Gradle/Xcode 이중 도구 체인.
- 플랫폼 최신 API는 expect/actual 또는 cinterop으로 수동 매핑 필요.
- 라이브러리 생태계가 Flutter/RN보다 작고, 하이브리드 플러그인 수가 적음.

### 학습 곡선
중간~높음. Kotlin 자체는 배우기 쉽지만, KMP의 target hierarchy·expect/actual·Kotlin/Native·cinterop 개념과 iOS framework packaging(XCFramework)을 이해해야 함. **Android-first 팀에게는 가장 자연스러운 확장 경로.**

### 성능·메모리
로직 공유 + 네이티브 UI 조합 시 **네이티브와 거의 동일한 메모리(브릿지 없음)**. Compose Multiplatform iOS는 Skia 컨텍스트 초기화 80-200ms, baseline +15-25MB. Android에서는 KMP가 RN 대비 RAM 절반(Pixel 7: 120MB vs 232MB PSS), 앱 크기 8배 작음(2MB vs 15.8MB download).

### 핵심 라이브러리/도구
- Kotlin Multiplatform (Kotlin/Native, expect/actual, cinterop)
- Compose Multiplatform (iOS stable)
- Jetpack KMP-ready libraries (Room, DataStore, Lifecycle, Navigation3)
- XCFramework export, Kotlin Toolchain 0.14

### 네이티브 접근성
**최고 수준**: expect/actual로 플랫폼 API 직접 호출, cinterop으로 C/ObjC/Swift header 바인딩 생성. iOS framework(XCFramework) export로 Swift 앱에서 직접 import. UI는 네이티브 위젯 그대로 사용 가능.

출처: [jetbrains.com/kotlin-multiplatform](https://www.jetbrains.com/kotlin-multiplatform/), [KMP compatibility guide](https://www.jetbrains.com/help/kotlin-multiplatform-dev/multiplatform-compatibility-guide.html), [Kotlin Toolchain 0.14](https://blog.jetbrains.com/kotlin/2026/11/kotlin-toolchain-0-14-agentic-development-and-ios-publishing/), [developer.android.com/kotlin/multiplatform](https://developer.android.com/kotlin/multiplatform), [swmansion KMP vs RN](https://swmansion.com/insights/we-built-the-same-app-in-kmp-and-react-native-here-s-what-we-found/)

## 공통 출처
- 공통 출처: [[출처 모음]]
