---
created: 2026-12-03
tags: [languages, mobile, native, ios, swift]
status: 승인
security: 일반
status_updated: 2026-12-07
---

# Swift (iOS)

- 상위 카테고리: [[languages]]
- 관련 노트: [[archive-20260420/하이브리드]] (크로스 플랫폼 비교)

### 버전
- 최신: **Swift 6.4** (Xcode 27.2 번들, 2026-10-29 릴리스). 직전 메이저 Swift 6.2 (2025-09-15, Xcode 26 동봉): Approachable Concurrency, InlineArray·Span, strict memory safety opt-in.
- Apple은 약 6주마다 스테이블 릴리스, LTS 정책 없음.
- Xcode 27.2 요구 macOS: Tahoe 26.6 이상.

### 장점
- Apple 1순위 언어 — SwiftUI/SwiftData/Foundation Models 등 신규 API는 전부 Swift-first.
- 컴파일 타임 안전성: optionals, value types, Swift 6 mode에서 data race 체크.
- LLVM 네이티브 컴파일 + ARC로 GC 없는 결정론적 메모리 관리.
- SwiftUI 선언적 UI로 개발 가속, Objective-C와 파일 단위 상호운용(점진적 마이그레이션).
- Xcode/SwiftPM 단일 first-party 툴체인, Swift Playgrounds로 프로토타입 빠름.

### 단점
- Apple 플랫폼 중심 — Android 타겟팅은 2025년에야 preview 단계 공식 SDK 등장(생산 비권고).
- 대규모 프로젝트 빌드 시간 증가(modularization/build caching 필요).
- Swift 6 language mode 마이그레이션 시 Sendable/actor-isolation 오류 해결 비용.
- iOS 빌드는 Mac/macOS runner 필수(BBata 서버 WSL2에서는 불가 → Mac 또는 클라우드 CI 필요).

### 학습 곡선
초보자 친화적 — 문법이 영어에 가깝고 에러 메시지가 명확해 몇 주 안에 첫 앱 작성 가능. junior 수준까지 약 5~8개월(집중 학습).

### 성능·메모리
ARC는 참조 카운트 0 시 즉시 해제 → GC pause 없음. 클래스 중심 코드에서 retain/release 트래픽·existential boxing·CoW 과다가 런타임 비용 유발. Swift 6.2 InlineArray(스택 할당, 벤치마크상 20~30% 향상)와 Span(제로 오버헤드 safe memory view)으로 저사양·고부하 시나리오 개선.

### 주요 라이브러리
- **SwiftUI** (iOS 26 Liquid Glass 디자인 시스템)
- UIKit (레거시/저수준 제어)
- Swift Concurrency (async/await, actors)
- Swift Package Manager, Foundation

### 크로스 플랫폼 가능성
기본적으로 Apple 플랫폼 전체(iOS/macOS/watchOS/tvOS/visionOS) + Linux/Windows 서버. Android 타겟팅은 production 비권고. 크로스 플랫폼 UI는 Flutter/RN/KMP 의존 → [[archive-20260420/하이브리드]].

출처: [developer.apple.com/swift/blog/](https://developer.apple.com/swift/blog/), [Xcode 27.2 release notes](https://developer.apple.com/documentation/xcode-release-notes/xcode-27_2-release-notes), [developer.apple.com/support/xcode/](https://developer.apple.com/support/xcode/)

## 공통 출처
- 공통 출처: [[출처 모음]]
