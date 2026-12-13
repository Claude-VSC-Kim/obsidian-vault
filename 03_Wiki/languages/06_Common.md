---
created: 2026-12-03
tags: [languages, mobile, hybrid, cross-platform, common]
status: 승인
security: 일반
status_updated: 2026-12-07
---

# 크로스 플랫폼 공통 고려사항

- 상위 카테고리: [[languages]]
- 관련 노트: [[01_Dart-Flutter]], [[04_KMP]], [[05_Unreal]]

- **메모리 오버헤드 순위(네이티브 대비, 대략)**: KMP(로직 공유) ≈ 네이티브 < Flutter(+20~40MB) < .NET MAUI(runtime 번들) < React Native(+40~70MB) < Unreal(수백 MB, 게임).
- **네이티브 feel 보존 순위**: KMP(네이티브 UI) = .NET MAUI(네이티브 컨트롤) > React Native(네이티브 컴포넌트) > Flutter(자체 렌더러) > Capacitor(WebView).
- **개발 속도·UI 공유율 순위**: Flutter ≈ React Native > .NET MAUI > KMP(UI 공유 시) > Unreal(게임 한정).
- **개발자님 네이티브 선호와의 정합성**: KMP가 가장 자연스러움(Android Kotlin 재사용 + iOS는 Swift UI만 작성). Flutter는 UI까지 완전히 공유하지만 자체 렌더러라 네이티브 feel과 메모리 트레이드오프 발생.
- **iOS 빌드 제약**: 모든 크로스 플랫폼 기술도 최종 iOS 빌드는 Mac/Xcode 필요(BBata 서버 WSL2 불가).


## 공통 출처
- 공통 출처: [[출처 모음]]
