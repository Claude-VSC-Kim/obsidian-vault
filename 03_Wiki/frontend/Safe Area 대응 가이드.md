---
created: 2026-11-26
tags: [frontend, mobile, safe-area, notch, ui]
status: 승인
security: 일반
status_updated: 2026-12-07
---

# Safe Area 대응 가이드

- 상위 카테고리: [[03_Wiki]] → frontend
- 용도: 노치·다이내믹 아일랜드·펀치홀·홈 인디케이터가 있는 기기에서 콘텐츠가 잘리지 않도록 하는 방법 (웹앱 + 네이티브 앱)

## 핵심 개념

**Safe Area** = 시스템 UI(상태바, 노치, 다이내믹 아일랜드, 홈 인디케이터, 내비게이션 바, 디스플레이 컷아웃)가 덮지 않는 화면 영역.

인터랙티브 요소(버튼, 텍스트, 입력框)는 반드시 safe area 안에 배치하고, 배경 이미지만 edge-to-edge로 확장한다.

## 웹앱 (CSS env())

### 필수 전제
```html
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
```
`viewport-fit=cover` 없이 `env(safe-area-inset-*)`은 전부 **0**을 반환한다. 이게 가장 흔한 버그.

### 기본 패턴
```css
.app {
  padding-top:    env(safe-area-inset-top);
  padding-bottom: env(safe-area-inset-bottom);
  padding-left:   env(safe-area-inset-left);
  padding-right:  env(safe-area-inset-right);
}

/* 자체 스페이싱 + 시스템 UI 회피 */
.toolbar {
  padding-bottom: calc(1rem + env(safe-area-inset-bottom, 0px));
}
```

### fallback (구 브라우저)
```css
padding-top: 20px;
padding-top: env(safe-area-inset-top, 20px);
```

### PWA standalone 모드
manifest에 `"display": "standalone"` 또는 `"fullscreen"`이면 브라우저 툴바가 없어 bottom inset이 항상 유효.
```css
@media (display-mode: standalone) {
  .app-header {
    padding-top: max(1rem, env(safe-area-inset-top));
    min-height: calc(3.5rem + env(safe-area-inset-top, 0px));
  }
}
```

### 주의사항
- 고정 픽셀(34px 등) 하드코딩 금지 — 새 모델마다 다름
- `max()` 패턴 사용: `padding: max(16px, env(safe-area-inset-left))`
- Android 펀치홀 기기에서도 Chrome이 non-zero 값을 반환함
- landscape 시 left/right inset이 커짐(측면 노치)

## iOS 네이티브 (UIKit / SwiftUI)

### UIKit
```swift
view.safeAreaLayoutGuide.topAnchor.constraint(equalTo: headerView.bottomAnchor)
let insets = view.safeAreaInsets // top, left, bottom, right
```

### SwiftUI
```swift
// .ignoresSafeArea()를 선택적으로 배경에만 적용
// 콘텐츠는 safe area 안에 유지
```

### 규칙
- 하단 20pt 이내에는 탭 타겟 배치 금지 (홈 인디케이터 제스처 영역)
- 회전·분할화면·키보드 등장 시 inset이 동적으로 변함 → 하드코딩 금지
- `contentInsetAdjustmentBehavior = .automatic` (ScrollView)으로 자동 처리 가능

## Android 네이티브 (Jetpack Compose / Views)

### Jetpack Compose
```kotlin
val insets = WindowInsets.safeDrawing
Box(Modifier.padding(insets)) { /* 콘텐츠 */ }
Modifier.statusBarsPadding()
Modifier.navigationBarsPadding()
```

### Views (WindowInsetsCompat)
```kotlin
ViewCompat.setOnApplyWindowInsetsListener(view) { v, insets ->
    val cutout = insets.getInsets(WindowInsetsCompat.Type.displayCutout())
    v.setPadding(cutout.left, cutout.top, cutout.right, cutout.bottom)
    WindowInsetsCompat.CONSUMED
}
```

### Display Cutout 모드 (Android 9+)
| 모드 | 의미 | 사용场景 |
|------|------|----------|
| `DEFAULT` | 플랫폼 기본 처리 | 표준 화면 |
| `SHORT_EDGES` | 짧은 변의 컷아웃 영역 사용 | 카메라 프리뷰, 비디오, 게임 |
| `NEVER` | 컷아웃 영역에 렌더링하지 않음 | 폼, 고위험 확인 플로우 |

- SDK 35 target + Android 15: `NEVER`가 non-floating window에서 `ALWAYS`로 해석됨
- `WindowInsetsCompat.getDisplayCutout()`으로 bounding box 조회 가능

### Edge-to-Edge (Android 15+ 강제)
- Android 15부터 edge-to-edge가 기본 → 앱이 시스템 바 아래로 그림
- `WindowInsets` API로 패딩 반드시 적용
- React Native: `edgeToEdgeEnabled=true` + `useSafeAreaInsets` hook

## 기기별 inset 참고값 (sanity check용 — 하드코딩 금지)

| 기기 | Top | Bottom | 특징 |
|------|-----|--------|------|
| iPhone 17 Pro Max / 16 Pro Max | 62pt | 34pt | Dynamic Island |
| iPhone 16 / 15 Pro Max | 59pt | 34pt | Dynamic Island |
| iPhone 14 Plus / 16e | 47pt | 34pt | Notch |
| iPhone 13 mini / 12 mini | 44pt | 34pt | Notch |
| iPhone SE (3rd gen) | 20pt | 0pt | 없음 |
| iPad Pro / Air / mini | 24pt | 20pt | Home indicator |
| Pixel 9 / Galaxy S24 | 48pt | 24pt | Punch hole |

## 최종 검수 체크리스트 (향후 파이프라인 반영)

1. `viewport-fit=cover` meta 태그 존재 확인 (웹앱)
2. 4방향 inset 모두 padding/margin으로 적용 확인
3. 브레이크포인트별(375/414/768px) 스크린샷 + vision_analyze
4. 설정 패널·모달 펼침 상태에서 safe area 침범 여부
5. landscape 회전 시 left/right inset 확인
6. 네이티브: `safeAreaInsets` / `WindowInsets` API 사용 여부 (하드코딩 없는지)
7. Android: cutout 모드 설정 확인, edge-to-edge 대응 확인
8. PWA: standalone 모드 별도 테스트

## 출처
- https://1440px.com/guides/safe-areas-in-practice/
- https://developer.android.com/develop/ui/views/layout/display-cutout
- https://www.floow.design/blog/how-to-handle-safe-areas-and-the-dynamic-island
- https://polypane.app/blog/using-safe-area-inset-to-build-mobile-safe-layouts/
- http://reactnavigation.org/docs/handling-safe-area/
- https://learn.microsoft.com/en-us/dotnet/maui/user-interface/safe-area
