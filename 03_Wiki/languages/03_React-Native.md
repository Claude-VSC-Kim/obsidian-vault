---
created: 2026-12-03
tags: [languages, mobile, hybrid, react-native, typescript, javascript]
status: 승인
security: 일반
status_updated: 2026-12-07
---

# JavaScript/TypeScript + React Native (+ Capacitor)

- 상위 카테고리: [[languages]]
- 관련 노트: [[01_Dart-Flutter]], [[04_KMP]], [[06_Common]]

### 버전
- **React Native 0.88** (2026-10-19, latest stable; 0.87=2026-08, 0.84=2026-02 Hermes V1 default).
- **New Architecture(Fabric + TurboModules + JSI)는 0.82(2025-10)부터 유일한 아키텍처** — Legacy 완전 제거.
- **Capacitor 8.x** active (2025-12 GA), Capacitor 9 RC 진행 중(2026-11).

### 장점
- New Architecture가 0.82부터 강제되어 bridge overhead 제거, **startup 43%/렌더링 39% 향상**(공식 측정).
- **Hermes V1**(0.84 default)으로 TTI 25-50% 개선, JS heap 축소, GC pause 대폭 감소.
- React 생태계 최대 규모, TypeScript strict API 기본(0.87), Metro 0.87로 source map 2배 빨라짐.
- 네이티브 UI 컴포넌트로 렌더링되어 플랫폼 feel 유지, Expo SDK 55+로 OTA/빌드 워크플로우 간소화.
- Capacitor 8으로 웹 기반 하이브리드 옵션도 동일 TS 스택에서 선택 가능(SwiftPM default, SystemBars plugin).

### 단점
- JS 엔진(Hermes) 번들로 **메모리 footprint 네이티브 대비 +40-70MB**(벤치마크에 따라 다름), 고메모리 시나리오에서 불리.
- 복잡한 애니메이션/고주파 업데이트 시 여전히 네이티브보다 프레임 드롭 가능성.
- Legacy Architecture 완전 제거로 구버전 플러그인 호환성 문제, 라이브러리 생태계 일부가 New Arch 미지원.
- SwiftPM은 experimental(0.87), CocoaPods가 여전히 default.
- Capacitor 방식은 WebView 기반이라 게임/그래픽 중심 앱에는 부적합.

### 학습 곡선
낮음~중간. 웹 개발자(React/TS)에게는 가장 낮은 진입 장벽. 다만 TurboModules·Fabric·JSI 같은 네이티브 브릿지 개념과 iOS/Android 빌드 도구를 익히려면 시간이 걸림.

### 성능·메모리
Hermes V1 도입 후 메모리 10-30% 절감, cold start 10-30% 개선. 다만 JS heap 자체가 존재하므로 네이티브 대비 상시 +40-70MB resident. SWE benchmark: Pixel 7 기준 RN avg PSS ~232MB vs KMP ~120MB.

### 핵심 라이브러리/도구
- React Native (Fabric renderer, TurboModules, JSI, Hermes V1)
- Expo SDK 55+ (OTA, build workflow)
- Capacitor 8 (웹 기반 하이브리드, @capacitor/* plugins)
- TypeScript strict, Metro bundler

### 네이티브 접근성
TurboModules(JSI 기반, lazy loading, 타입 안전)과 Fabric renderer로 네이티브 모듈 작성. Swift Package Manager 실험적 지원(0.87, `npx react-native spm`). Capacitor는 Web API 표준 + 네이티브 플러그인 방식으로 접근.

출처: [RN 0.82 blog](https://reactnative.dev/blog/2025/10/08/react-native-0.82), [RN 0.84 blog](https://reactnative.dev/blog/2026/02/11/react-native-0.84), [RN 0.87 blog](https://reactnative.dev/blog/2026/08/11/react-native-0.87), [RN 0.88 blog](https://reactnative.dev/blog/2026/10/19/react-native-0.88), [Expo New Architecture guide](https://docs.expo.dev/guides/new-architecture/), [Capacitor support policy](https://capacitorjs.com/docs/main/reference/support-policy)

## 공통 출처
- 공통 출처: [[출처 모음]]
