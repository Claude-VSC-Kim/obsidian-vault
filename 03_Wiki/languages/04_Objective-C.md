---
created: 2026-12-03
tags: [languages, mobile, native, ios, objective-c]
status: 승인
security: 일반
status_updated: 2026-12-07
---

# Objective-C (iOS)

- 상위 카테고리: [[languages]]
- 관련 노트: [[archive-20260420/하이브리드]] (크로스 플랫폼 비교)

### 버전
- 언어 자체가 버전 번호를 두지 않으며 사실상 **유지보수 모드**. Xcode 26/27에서 여전히 컴파일 지원, Obj-C Runtime에 thread-safety 감지(sentinel 값) 같은 소폭 개선만 추가.
- Apple은 공식 deprecation 없이 "무기한 지원" 입장이나 **신규 투자는 Swift로**.

### 장점
- 수십 년간 검증된 극도의 안정성 — 기존 대형 iOS 앱·SDK의 기반.
- C/C++(Objective-C++)와 seamless 통합, legacy native 라이브러리 래핑에 적합.
- 동적 런타임(message forwarding, swizzling)으로 레거시 디버깅·리버스 엔지니어링에 유용.
- Swift와 완전 상호운용(bridging header)으로 파일 단위 점진적 마이그레이션 가능.
- 변경이 거의 없어 소스 호환성 churn 없음.

### 단점
- **새 프로젝트 부적합 — Apple 신규 프레임워크(SwiftUI, SwiftData, Foundation Models)는 전부 Swift-first.**
- 문법이 장황하고 bracket messaging이 읽기 어려움, C 지식 전제.
- null safety 부재(nil messaging이 조용히 실패).
- 구조화된 병렬성(async/await, actors) 미지원 — GCD 직접 사용.
- 커뮤니티·채용 풀 축소, 새 오픈소스 라이브러리 대부분 Swift-only.
- SwiftUI는 Objective-C로 직접 작성 불가.

### 학습 곡선
가장 가파른 편(C 기반 포인터, .h/.m 분리, Smalltalk식 메시지 문법). 신규 학습 목적으론 비추천.

### 성능·메모리
ARC 기반이나 Cocoa API에만 적용, Core Graphics 등 C API 영역은 수동 관리. 동적 dispatch 오버헤드로 동일 워크로드에서 Swift보다 느릴 수 있으며, retain cycle은 수동으로 깨야 함.

### 주요 라이브러리
UIKit, Foundation, Core Data, Core Animation 등 legacy Apple frameworks. Objective-C++(.mm)로 C/C++ 브리지.

### 크로스 플랫폼 가능성
없음 — Apple 생태계 전용.

출처: [Netguru Obj-C vs Swift](https://www.netguru.com/blog/objective-c-vs-swift)

## 공통 출처
- 공통 출처: [[출처 모음]]
