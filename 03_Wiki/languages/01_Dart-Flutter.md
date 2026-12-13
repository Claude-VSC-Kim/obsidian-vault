---
created: 2026-12-03
tags: [languages, mobile, hybrid, flutter, dart]
status: 승인
security: 일반
status_updated: 2026-12-07
---

# Dart + Flutter

- 상위 카테고리: [[languages]]
- 관련 노트: [[05_Unreal]] (게임 크로스 플랫폼), [[06_Common]] (공통 고려사항), [[네이티브]] (플랫폼 전용 언어)

### 버전
- 최신 stable: **Flutter 3.50.1** (2026-11-20 릴리스) + **Dart 3.14.0**. 직전: 3.47 (2026-08), 3.44 (2026-05, Google I/O), 3.41 (2026-02).
- 2026-11부터 **연 4회 stable 릴리스 cadence**로 예측 가능한 업그레이드.
- 3.44+부터 iOS/macOS 기본 패키징이 CocoaPods 대신 **Swift Package Manager**로 변경(호환성 향상).
- 3.41+에서 Android Gradle Plugin 9 지원 추가 → 위 [[네이티브]] Android 도구체인과 매칭.

### 장점
- 단일 코드베이스로 iOS/Android/desktop/web 목표 가능, **UI 공유율 ~90% 이상**.
- Impeller 렌더러가 Android/iOS/macOS/Windows/Linux 기본 → shader compilation jank 제거, 60-120fps 안정적 프레임.
- Hot reload/DevTools 성숙, material_ui·cupertino_ui 독립 패키지로 디자인 시스템 분리.
- WebAssembly 빌드가 Safari/Firefox까지 확장되어 web 퍼포먼스 개선.
- 3.50부터 **direct native interop stable**: FFIgen(C/Obj-C), JNIgen(Java/Kotlin)으로 platform channel 없이 동기 호출 가능.

### 단점
- 자체 렌더링 엔진(Dart VM + Impeller) 번들로 **baseline 메모리 네이티브 대비 ~+20-40MB**, 고용량 그래픽 시나리오에서 GPU staging buffer 추가로 더 증가.
- 앱 바이너리 크기가 네이티브 대비 큼(iOS ~16-20MB vs 4-8MB).
- 네이티브 API 접근은 platform channel/FFI를 거쳐야 하며, 최신 OS API는 래그 있음.
- Material/Cupertino 라이브러리 비공식화(3.50)로 기존 프로젝트 마이그레이션 부담.
- iOS에서는 UIKit/SwiftUI 네이티브 위젯과 직접 통합 불가(Hybrid Composition은 Android 중심).

### 학습 곡선
중간. Dart는 JS/Java 계열 개발자에게 진입 장벽 낮음(타입 안전, AOT 컴파일). 다만 Flutter의 widget tree·state management 개념을 새로 배워야 하며, 플랫폼 내부 동작 이해는 상대적으로 얕아짐.

### 성능·메모리
네이티브 대비 baseline idle 메모리 약 2.5배(iOS PSS ~36-48MB vs 네이티브 14-28MB). Impeller는 스레드 안정성을 높이지만 Dart heap + C++ engine heap + GPU buffer를 동시에 보유해 고부하 시나리오에서 메모리 피크가 커짐. GC 기반이라 대용량 데이터셋에서는 스캐빈징 비용 발생.

### 핵심 라이브러리/도구
- Flutter SDK (Impeller renderer, FFIgen/JNIgen direct interop)
- Pigeon (native interop mode preview), platform/method channels
- pub.dev 플러그인 생태계, Riverpod/Bloc 등 상태관리

출처: [docs.flutter.dev/release-notes](https://docs.flutter.dev/release/release-notes), [What's new in Flutter 3.50](https://flutter.dev/blog/whats-new-in-flutter-3-50), [shorebird flutter-version](https://docs.shorebird.dev/getting-started/flutter-version/)

## 공통 출처
- 공통 출처: [[출처 모음]]
