---
created: 2026-12-03
tags: [languages, mobile, native, rust, shared-core]
status: 승인
security: 일반
status_updated: 2026-12-07
---

# Rust (모바일 네이티브 / shared core)

- 상위 카테고리: [[languages]]
- 관련 노트: [[archive-20260420/하이브리드]] (크로스 플랫폼 비교)

### 버전
- 최신 stable: **1.92.0** (2025-12-11). 6주마다 스테이블 릴리스, LTS 정책 없음.
- Rust 2024 에디션은 1.85 (2025-02)부터 stable.
- Android/iOS 타겟은 Tier 2(without host tools)로 공식 cross-compile 지원.

### 장점
- GC 없이 컴파일 타임 메모리 안전성 보장 — Google은 Android 내 Rust 도입 후 memory safety 취약점 밀도를 C/C++ 대비 **1000배 낮췄다고 보고**(2025 데이터).
- C++과 동급 성능(zero-cost abstractions) + fearless concurrency(data race compile-time 차단).
- UniFFI(Mozilla, Firefox 모바일에서 실전 검증)로 Kotlin/Swift 바인딩 자동 생성 — shared core 패턴 성숙.
- rollback률이 C++ 대비 4배 낮고 code review 시간이 25% 짧다는 내부 측정.
- 단일 C ABI로 iOS(staticlib)/Android(.so)/Web(Wasm)까지 커버.

### 단점
- **모바일 UI 프레임워크 부재 — UI는 반드시 네이티브 언어로 구현**(2026에도 상황 변화 없음).
- borrow checker·ownership·lifetimes으로 인한 초기 학습 벽 매우 높음(생산적 수준까지 5~6개월).
- 크로스 컴파일·Gradle/Xcode 패키징·CI 설정 등 빌드 파이프라인 복잡도 증가.
- 모바일 Rust 숙련 인력 풀 적어 채용·유지보수 리스크.
- UniFFI 아직 1.0 이전(v0.30, 2025-10 기준) — 소형 팀·UI-heavy 프로젝트엔 KMP/네이티브가 더 낮은 friction.
- 멀티 아키텍처 .so/staticlib로 바이너리 크기 증가 가능.

### 학습 곡선
모바일 언어 중 최상위 난이도. borrow checker 적응 4~8주, 생산적 개발까지 5~6개월. difficulty는 front-loaded되어 6~10주째 inflection point 이후 평탄해짐.

### 성능·메모리
오너십 모델로 deterministic deallocation, zero-cost abstraction — C/C++과 동급 또는 그 이상의 효율. GC pause가 없어 실시간·저사양 환경에서 유리하며, unsafe 블록은 명시적으로 격리되어 안전성 증명 가능.

### 주요 라이브러리
- UniFFI (바인딩 생성, v0.30)
- cargo-ndk (Android 빌드), XCFramework (iOS 패키징)
- tokio + reqwest (네트워크), Crux (shared-core 프레임워크, pre-1.0)
- flutter_rust_bridge / Rinf (Flutter 연동)

### 크로스 플랫폼 가능성
iOS/Android/Web(Wasm)/desktop/server까지 단일 코어로 로직 공유 가능(shared core 패턴). 다만 UI는 각 플랫폼 네이티브(SwiftUI/Compose)로 구현해야 하며, "Rust만으로 모바일 앱"은 현실적이지 못함.

출처: [blog.rust-lang.org 1.92.0](https://blog.rust-lang.org/2025/12/11/Rust-1.92.0/), [doc.rust-lang.org platform-support](https://doc.rust-lang.org/rustc/platform-support.html), [Google: Rust in Android](https://blog.google/security/rust-in-android-move-fast-fix-things/)

## 공통 출처
- 공통 출처: [[출처 모음]]
