---
created: 2026-11-27
tags: [languages, mobile, hybrid, cross-platform, flutter, dart, dotnet-maui, react-native, kotlin-multiplatform, unreal]
status: 승인
security: 일반
status_updated: 2026-12-07
---

# 하이브리드 — 모바일 앱 개발 기술 정리 (크로스 플랫폼)

- 상위 카테고리: [[03_Wiki]] → languages
- 용도: 한 코드로 다중 플랫폼을 타겟팅하는 하이브리드/크로스 플랫폼 기술의 장단점·생태계·학습 곡선·성능·메모리 효율·네이티브 접근성과 호환성 좋은 LTS/안정 버전 정리
- 기준 시점: **2026년 11월**
- 관련 노트: [[네이티브]] (플랫폼별 전용 언어 인덱스), [[07_LTS]]

## 선택 요약 (TL;DR)

| 기술 | 언어 | 최신 안정판 (2026-11) | UI 공유 방식 | 메모리 오버헤드(대략) | 한 줄 평 |
|---|---|---|---|---|---|
| Flutter | Dart | 3.50.1 + Dart 3.14.0 | 자체 렌더러(Impeller) | 네이티브 대비 +20~40MB baseline | UI 공유율 ~90%, 성능·속도 균형 최강 |
| .NET MAUI | C# | 10 (.NET 10 기반) / 11 (2026-11) | 네이티브 컨트롤 위 handler | runtime 번들 오버헤드 | MS 공식 지원, 안정성 회귀 이슈 잔존 |
| React Native | JS/TS | 0.88 (New Arch 강제) | 네이티브 컴포넌트 렌더링 | +40~70MB resident | React 생태계 최대, Hermes V1로 개선 |
| Kotlin Multiplatform | Kotlin | 2.4.21 (KMP Stable) | 로직 공유 + 네이티브 UI | 로직 공유 시 ≈네이티브 | Android-first 팀의 가장 자연스러운 확장 |
| Unreal Engine | C++ (+Blueprint) | 5.8 (2026-06) | 게임 엔진 자체 | 수백 MB (게임 특성) | 게임/그래픽 크로스 플랫폼 표준 |

**개발자님 맥락**: 네이티브 선호가 확정되어 있어 이 섹션은 **비교·예비 옵션**으로 유지. 만약 향후 "한 코드로 양쪽"이 필요해지면 우선 후보는 **KMP**(Android 코드 재사용 + 네이티브 feel 보존) 또는 **Flutter**(UI까지 완전 공유).

---


---

각 기술 축은 아래 문서에서 독립 탐색할 수 있습니다.

- [[01_Dart-Flutter]] — 1. Dart + Flutter
- [[02_Dotnet-MAUI]] — 2. C# + .NET MAUI
- [[03_React-Native]] — 3. JavaScript/TypeScript + React Native
- [[04_KMP]] — 4. Kotlin Multiplatform
- [[05_Unreal]] — 5. C++ + Unreal Engine
- [[06_Common]] — 크로스 플랫폼 공통 고려사항

### 네이티브 언어 (플랫폼 전용)

- [[네이티브]] — 네이티브 언어 인덱스 (Kotlin, Swift, Java, Objective-C, C/C++, Rust)
- [[07_LTS]] — LTS / 안정 버전 cheat sheet

### 구버전 아카이브

- [[archive-20260420/하이브리드]] — 구버전 통합 하이브리드 노트

### 출처

- [[출처 모음]] — 언어 노트 공통 출처 인덱스

기술별 근거 출처는 각 문서 끝의 `출처:` 줄과 [[출처 모음]]에 유지됩니다.
