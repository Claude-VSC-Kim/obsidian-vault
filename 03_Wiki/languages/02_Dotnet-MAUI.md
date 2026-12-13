---
created: 2026-12-03
tags: [languages, mobile, hybrid, dotnet, maui, c-sharp]
status: 승인
security: 일반
status_updated: 2026-12-07
---

# C# + .NET MAUI

- 상위 카테고리: [[languages]]
- 관련 노트: [[01_Dart-Flutter]], [[04_KMP]], [[06_Common]]

### 버전
- **.NET MAUI 10** (.NET 10 기반, 2025-11 GA; latest patch 10.0.120, 2026-10-21).
- **.NET MAUI 11**은 2026-11-10 릴리스(11.0.10) — 단 .NET 11은 STS(LTS 아님).
- **LTS 기준: .NET 10** (2025-11-11 릴리스, 2028-11-14까지 지원). .NET 8/9는 2026-11-10 지원 종료.

### 장점
- Microsoft 공식 지원, Visual Studio/VS Code 통합 및 XAML designer 제공.
- iOS/Android/macOS/Windows 단일 코드베이스, **네이티브 컨트롤 기반으로 플랫폼 feel 유지**.
- .NET 10에서 XAML source generator로 빌드 시간 단축 및 런타임 오버헤드 감소, CollectionView/CarouselView 성능 handler 기본 적용.
- BlazorWebView/HybridWebView로 웹 기술 재사용 가능, MediaPicker·Speech 등 Essentials API 확장.
- .NET 생태계(NuGet, EF Core, OpenTelemetry/.NET Aspire) 재활용 가능.

### 단점
- 2026년 서비스 릴리스마다 **회귀 버그 반복 보고**되어 프로덕션 안정성 우려([GitHub discussion #34171](https://github.com/dotnet/maui/discussions/34171)).
- ListView 등 레거시 컨트롤 제거로 마이그레이션 필요, 플랫폼별 시각적 버그(status bar 색상, edge-to-edge) 잔존.
- 네이티브 대비 메모리/스타트업 오버헤드 존재(.NET runtime 번들), 특히 Android에서 build time 길음.
- 플랫폼 최신 API 반영이 .NET for Android/iOS 바인딩 업데이트 주기에 의존.
- 커뮤니티 규모와 서드파티 플러그인이 Flutter/React Native보다 작음.

### 학습 곡선
중간~높음. C#/.NET 경험이 있으면 진입 용이하나, MAUI 특유의 handler-model 아키텍처, XAML binding, 플랫폼 조건부 처리를 배워야 함. 완전한 네이티브 Swift/Kotlin 개발자라면 두 언어 모두 새로 익혀야 하는 부담.

### 성능·메모리
네이티브 대비 .NET runtime(JIT) 오버헤드로 메모리 사용 증가. 레이아웃 성능 모니터링 diagnostics가 .NET 10에 추가되었으나, 고부하 리스트/이미지 시나리오에서는 네이티브보다 느린 경우가 보고됨. 정확한 수치 벤치마크는 확인 필요.

### 핵심 라이브러리/도구
- .NET MAUI (handler 모델, XAML source generator)
- BlazorWebView / HybridWebView
- .NET Essentials API (MediaPicker, Speech 등)
- NuGet, EF Core, OpenTelemetry/.NET Aspire

### 네이티브 접근성
네이티브 컨트롤 위에 handler로 렌더링하여 **네이티브 접근성이 가장 좋은 크로스 플랫폼 중 하나**. C# bindings로 UIKit/AndroidX 직접 호출 가능, custom handler 작성으로 완전한 네이티브 제어. BlazorWebView로 웹 브릿지 병행.

출처: [.NET MAUI support policy](https://dotnet.microsoft.com/en-us/platform/support/policy/maui), [MAUI 10 what's new](https://learn.microsoft.com/en-us/dotnet/maui/whats-new/dotnet-10?view=net-maui-10.0), [MAUI 10.0.120 release](https://github.com/dotnet/maui/releases/tag/10.0.120), [InfoQ .NET MAUI 10 quality](https://www.infoq.com/news/2025/11/net-maui-10-quality-performance/)

## 공통 출처
- 공통 출처: [[출처 모음]]
