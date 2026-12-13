---
created: 2026-12-03
tags: [languages, mobile, native, android, java]
status: 승인
security: 일반
status_updated: 2026-12-07
---

# Java (Android)

- 상위 카테고리: [[languages]]
- 관련 노트: [[archive-20260420/하이브리드]] (크로스 플랫폼 비교)

### 버전
- 최신 LTS: **JDK 25** (2025-09-16 GA, Oracle 최소 8년 지원, OpenJDK EOL 2030-09 예정).
- Android 빌드: AGP 8.x/9.x 기준 **JDK 17 이상** 필수(Android Studio 번들 JBR로 구동, 별도 설치 불필요). Android 16 toolchain 권장값 JDK 21.
- Android 런타임은 ART, Java 17 코어 라이브러리 부분 지원(desugaring).

### 장점
- 30년+ 검증된 안정성, 최대 규모 개발자 풀·문서·커뮤니티.
- 모든 레거시 Android 코드베이스·라이브러리와 완전 호환.
- 엔터프라이즈 백엔드(Spring 등)와 동일 언어 재사용.
- R8/ART 최적화로 대형 앱에서도 예측 가능한 성능.
- Kotlin과 완전 상호운용(혼재 프로젝트 가능).

### 단점
- **Google 우선순위는 Kotlin — Jetpack Compose는 Kotlin 전용이라 Java 단독으로는 최신 UI 개발 불가.**
- boilerplate 많고 코드량이 Kotlin 대비 30~40% 더 많음.
- null safety가 언어 수준에서 보장되지 않음(NPE 리스크).
- 비동기 처리가 스레드/콜백/RxJava 등 제3자 솔루션 의존.
- 저사양 기기에서 JVM/ART 힙 오버헤드로 메모리 소비 상대적으로 높을 수 있음.

### 학습 곡선
개념이 명시적이고 튜토리얼이 풍부해 시작하기 쉬움. solo 생산적 수준 2~3개월, idiomatic 코드까지 6~12개월.

### 성능·메모리
DEX → ART(AOT/JIT). 객체 헤더·메타데이터 오버헤드 + 주기적 GC로 저사양 기기(Android Go 등)에서 메모리 스트레스·GC stutter 가능. R8 shrinking/inlining으로 baseline RAM 절감 권장.

### 주요 라이브러리
- Android View System (XML layouts, View Binding/Data Binding)
- AndroidX 전체 (Lifecycle, Room, Retrofit 등)
- RxJava, OkHttp 등 기존 생태계

### 크로스 플랫폼 가능성
모바일 관점에서 사실상 Android 한정. iOS는 Gluon Substrate(GraalVM AOT) 같은 서드파티에만 의존, 공식 지원 아님.

출처: [openjdk.org/projects/jdk/25/](https://openjdk.org/projects/jdk/25/), [developer.android.com/build/jdks](https://developer.android.com/build/jdks), [Oracle JDK 25 발표](https://www.oracle.com/news/announcement/oracle-releases-java-25-2025-09-16/)

## 공통 출처
- 공통 출처: [[출처 모음]]
