---
created: 2026-12-03
tags: [languages, mobile, lts, versioning]
status: 승인
security: 일반
status_updated: 2026-12-07
---

# LTS / 안정 버전 cheat sheet (2026-11 기준)

- 상위 카테고리: [[languages]]
- 관련 노트: [[archive-20260420/하이브리드]] (크로스 플랫폼 비교)

### Android
| 항목 | 권장 버전 | 근거 |
|---|---|---|
| targetSdk / compileSdk | **36 (Android 16)** | Google Play 2026-08-31부터 신규 앱·업데이트에 API 36+ 요구, 기존 앱은 API 35+ 유지 ([target-sdk requirements](https://developer.android.com/google/play/requirements/target-sdk)) |
| minSdk | **24+** (Android 7.0) | 기기 커버리지 ~99%대, Jetpack/Play services 최저선과 일치 |
| JDK | **17+** (AGP 9.x 최소 요건) | Studio 번들 JBR로 구동, 별도 설치 불필요 |
| Android Studio | **Rabbit 2 (2026.2.2 Patch 3, Stable 2026-11-25)** | AGP 7.1–9.5 지원 |
| AGP | **9.x 라인** (Rabbit 2 번들 9.5) | Gradle 9.6.0+, JDK 17, KGP 2.2.10+ |
| Gradle | **9.9.2** (2026-11-19) | 최신 안정판 |
| Kotlin | **2.4.21** | 2027-12까지 라인 지원 |
| Jetpack Compose BOM | **2026.11.01** (Compose 1.13) | 월간 BOM, 최신 stable |
| NDK | **r29** (non-LTS, r30 시 교체) | 16KB 페이지 정렬 필수(2025-11-01~) |

### iOS / macOS
| 항목 | 권장 버전 | 근거 |
|---|---|---|
| Xcode | **27.2** (2026-10-29) | App Store 제출 요건 Xcode 26+ / iOS 26 계열 SDK |
| iOS deployment target | **iOS 15~27 범위** (Xcode 27.x 업로드 허용) | 실전: 최신 OS 배포 + 백워즈 호환 필요 시 iOS 15 floor |
| Swift | **6.4** (Xcode 번들) | Swift 6 language mode 기본, 5 모드도 지원 |
| macOS (빌드 머신) | **Tahoe 26.6+** | Xcode 27.2 시스템 요구사항 |

### 기타 공통
| 항목 | 권장 버전 | 근거 |
|---|---|---|
| Node.js | **26.x Active LTS** (EOL 2029-04) / 보수적 24.x Maintenance LTS | 2026-10부터 연 1회 릴리스·모두 LTS 승격 정책 ([nodejs release schedule](https://nodejs.org/en/blog/announcements/evolving-the-nodejs-release-schedule)) |
| .NET | **10 (LTS, 2028-11까지)** | .NET 8/9는 2026-11-10 지원 종료 → 신규 개발 사실상 .NET 10 강제 |

> ⚠️ BBata 서버(Win11+WSL2)에서는 **iOS/macOS 빌드 불가** — Mac 또는 클라우드 CI(Mac runner) 필요. Android 빌드는 WSL2에서 가능하나 에뮬레이터 성능 저하 → 물리 디바이스 또는 Windows 쪽 AVD 권장.


## 공통 출처
- 공통 출처: [[출처 모음]]
