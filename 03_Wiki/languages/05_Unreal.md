---
created: 2026-12-03
tags: [languages, mobile, hybrid, unreal, c-plus-plus, game]
status: 승인
security: 일반
status_updated: 2026-12-07
---

# C++ + Unreal Engine (게임 크로스 플랫폼)

- 상위 카테고리: [[languages]]
- 관련 노트: [[05_C-C++]], [[06_Common]], [[네이티브]]

### 버전
- **Unreal Engine 5.8** (latest full release, 2026-06-17; hotfix 5.8.4). UE 5.7 (2025-11-12), UE 5.6 (2025-06-03). UE 5.9 Preview (2026-11-09), 정식 릴리스 2027 예정. UE6 Early Access 2027 말 목표.
- 언어: C++23 표준(상세는 [[네이티브]] C/C++ 섹션).

### 장점
- 게임/그래픽 분야에서 최고의 실시간 렌더링 품질: Nanite virtualized geometry, Lumen GI, MegaLights(5.8 production-ready).
- 5.8에서 mobile renderer 강화: multi-pass deferred rendering default, SSAO/SSR/deferred decals 모바일 지원, FP16 shader로 ALU throughput 향상.
- **단일 C++ 코드베이스로 PC/console/mobile/iOS/Android/Switch 2 커버**, Blueprint로 비프로그래머 협업 가능.
- MetaHuman Collections(모바일에서 수백 명 크라우드), PCG procedural generation, Movie Render Graph production-ready.
- Unreal Engine Remote 앱으로 에디터에서 모바일 입력 테스트, 자동화된 Android workstation setup(Turnkey).

### 단점
- C++ 학습 곡선 매우 가팔람, 메모리 관리(manual/GC 없음) 실수 시 크래시/누수.
- 모바일에서 Nanite·Lumen High Quality 미지원(mobile renderer 별도 path), 하드웨어 요구사항 높아 저사양 기기 타겟팅 어려움.
- **엔진 라이선스: 매출 $1M 초과 시 5% 로열티**(royalty model).
- 빌드 시간 길고, 코크(cook) 과정이 복잡하며 프로젝트 파일 크기가 대형.
- UI(UMG)가 비즈니스 앱 위젯 생태계보다 제한적, 웹/비게임 도메인에는 부적합.

### 학습 곡선
높음. C++ 현대 문법(17/20) + Unreal 아키텍처(UObject, reflection, module system, GIs) 습득에 수개월 소요. Blueprint로 진입은 쉬우나 네이티브 C++ 최적화(렌더링, 메모리)는 숙련자 수준.

### 성능·메모리
게임 엔진 특성상 baseline 메모리가 일반 앱 대비 훨씬 큼(수백 MB). 5.8에서 compact sets로 Fortnite 기준 40-90MB 절감, tile buffer virtualization으로 16K 영상 메모리 예산 클램핑. 모바일 deferred path는 GBuffer가 tile memory에 머물러 tile-based GPU에서 효율적이나 MSAA 불가, Mali Vulkan은 attachment 제한(16B/pixel). 고용량 시나리오에서 네이티브 최적화 여지가 가장 크지만 동시에 리스크도 가장 큼.

### 핵심 라이브러리/도구
- Unreal Engine 5.8 (Nanite, Lumen, MegaLights, Mobile Renderer)
- Blueprint (시각적 스크립팅)
- RHI (Render Hardware Interface, Metal/Vulkan/OpenGL ES 추상화)
- MetaHuman, PCG, Movie Render Graph

### 네이티브 접근성
완전 네이티브: C++로 Metal/Vulkan/OpenGL ES 직접 접근, 플랫폼 SDK(Android NDK, iOS SDK) 완전 통합. 플랫폼 abstraction layer(RHI)로 그래픽 API 추상화. 플러그인 시스템으로 네이티브 코드 확장.

출처: [UE 5.8 available](https://www.unrealengine.com/news/unreal-engine-5-8-is-now-available), [UE 5.8 release notes](https://dev.epicgames.com/documentation/en-us/unreal-engine/unreal-engine-5-8-release-notes), [State of Unreal 2026](https://www.unrealengine.com/news/state-of-unreal-2026-top-news-from-the-show), [tomlooman UE 5.8 performance](https://tomlooman.com/unreal-engine-5-8-performance-highlights/)

## 공통 출처
- 공통 출처: [[출처 모음]]
