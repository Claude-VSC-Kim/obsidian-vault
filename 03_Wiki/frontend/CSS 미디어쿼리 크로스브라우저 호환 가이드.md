---
created: 2026-11-26
tags: [frontend, css, media-query, cross-browser, responsive]
status: 승인
security: 일반
status_updated: 2026-12-07
---

# CSS 미디어쿼리 크로스브라우저 호환 가이드

- 상위 카테고리: [[03_Wiki]] → frontend
- 관련: [[Safe Area 대응 가이드]]
- 용도: 브라우저별로 호환되도록 미디어쿼리와 반응형 CSS를 작성하는 방법

## 핵심 원칙

1. **브라우저 스니핑 금지** — "어떤 브라우저인가"가 아니라 "이 기능을 지원하는가"를 묻는다
2. **Progressive Enhancement** — 가장 오래된 지원 브라우저에서 동작하는 베이스라인부터 작성, 그 위에 기능 추가
3. **Fallback layering** — 안전한 값을 먼저, 현대적 값을 나중에 선언 (브라우저가 이해 못 하면 무시)
4. **Mobile-first** — 좁은 화면 스타일을 기본으로, 넓은 화면을 `@media`로 추가

## 미디어쿼리 문법 호환성

### 레거시 문법 (모든 브라우저 지원)
```css
@media screen and (min-width: 768px) {
  /* ... */
}
@media screen and (min-width: 768px) and (max-width: 1023px) {
  /* ... */
}
```
- Chrome, Firefox, Safari, Edge 전부 지원
- **최소 지원 브라우저를 고려할 때 이게 safest**

### Range syntax (Media Queries Level 4)
```css
@media (width >= 768px) {
  /* ... */
}
@media (768px <= width < 1024px) {
  /* ... */
}
```

| 브라우저 | 지원 버전 |
|-----------|-----------|
| Chrome / Edge | 104+ (2022-08) |
| Firefox | 63+ (name-first), 102+ (완전 range) |
| Safari / iOS Safari | 16.4+ (2023-03) |

- 약 96% 글로벌 사용률 커버
- **Chrome 103 이하, Safari 16.3 이하를 지원해야 하면 레거시 문법 사용**
- 구 브라우저는 range query를 통째로 무시함("not all"로 대체) — 부분 적용 없음
- 빌드 도구(PostCSS 등)가 `<` `>`를 자동 변환할 수 있지만, 일부 rewrite는 픽셀 갭을 만들거나 구 브라우저가 읽지 못하는 문법을 생성할 수 있음

### 권장 전략
```css
/* 베이스라인: 모든 브라우저 (mobile-first) */
.container { display: flex; flex-wrap: wrap; }

/* 레거시 호환 브레이크포인트 */
@media screen and (min-width: 768px) {
  .container { display: grid; grid-template-columns: repeat(3, 1fr); }
}

/* 또는 range syntax (최신 브라우저만 타겟이면) */
@media (width >= 768px) {
  .container { display: grid; grid-template-columns: repeat(3, 1fr); }
}
```

## @supports (Feature Query) — 기능 기반 분기

미디어쿼리가 "화면이 이 정도 너비인가"를 묻는다면, `@supports`는 "브라우저가 이 CSS 기능을 아는가"를 묻는다.

### 기본 패턴
```css
/* Fallback: 모든 브라우저 */
.box {
  display: flex;
  flex-wrap: wrap;
}

/* Enhancement: grid 지원하는 브라우저만 */
@supports (display: grid) {
  .box {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 1rem;
  }
}
```

### 조합 (미디어쿼리 + @supports)
```css
@media (min-width: 768px) {
  @supports (display: grid) {
    .container {
      display: grid;
      grid-template-columns: repeat(3, 1fr);
    }
  }
}
```

### vendor prefix 감지
```css
@supports (text-stroke: 2px red) or (-webkit-text-stroke: 2px red) {
  .outline {
    -webkit-text-stroke: 2px red;
    text-stroke: 2px red;
  }
}
```

### 네거티브 (@supports not)
```css
@supports not (backdrop-filter: blur(10px)) {
  .glass { background: rgba(255, 255, 255, 0.9); }
}
```

## Fallback Layering (선언 순서)

브라우저는 이해하지 못하는 선언을 무시하므로, **안전한 값 → 현대적 값** 순서로 쓰면 자동으로 fallback된다.

```css
.overlay {
  background: rgb(0 0 0 / 0.4);  /* fallback: 모든 브라우저 */
  background: color-mix(in oklch, var(--brand), transparent 60%); /* modern */
}

.hero {
  min-height: 100vh;    /* fallback */
  min-height: 100dvh;   /* dynamic viewport (Chrome 108+, Safari 15.4+) */
}

.toolbar {
  padding-bottom: 16px;  /* fallback */
  padding-bottom: calc(1rem + env(safe-area-inset-bottom, 0px)); /* safe area */
}
```

### viewport height 단위 호환
| 단위 | 의미 | 지원 |
|------|------|------|
| `100vh` | 초기 viewport (모바일 Safari 주소바 포함 문제) | 모든 브라우저 |
| `100svh` | smallest viewport | Chrome 108+, Safari 15.4+ |
| `100dvh` | dynamic viewport (주소바 열림/닫힘 따라 변동) | Chrome 108+, Safari 15.4+ |
| `100lvh` | largest viewport | Chrome 108+, Safari 15.4+ |

```css
.fullscreen {
  height: 100vh;   /* fallback */
  height: 100dvh;  /* modern */
}
```

## 4가지 Fallback 패턴 (Baseline 기준)

| 패턴 | 언제 쓰나 | 예시 |
|------|-----------|------|
| Progressive enhancement (fallback 코드 없음) | 장식적·추가적 기능 — 미지원 시 레이아웃 깨지지 않음 | `text-decoration-thickness`, `scroll-snap-type` |
| `@supports` feature detection | 레이아웃·위치가 바뀌는 기능 — 부분 적용 시 깨짐 | `display: grid`, `subgrid`, `container-type` |
| Lightweight JS | 인터랙티브 HTML 속성/API 복제 | `:has()` 폴백 class 토글 |
| 조건부 polyfill | 큰 CSS/JS 기능 — 동적 로드 | `container queries` JS 폴백 |

## Container Queries (참고)

뷰포트 기반(`@media`) 대신 컴포넌트 컨테이너 기준으로 반응형 처리.

```css
.card-container { container-type: inline-size; }

@container (inline-size >= 400px) {
  .card { flex-direction: row; }
}
```

- Chrome 105+, Safari 16+, Firefox 110+
- 구 브라우저 폴백: JS로 브레이크포인트 class 토글 + 동일 스타일 중복 선언

## 자주 발생하는 크로스브라우저 문제 & 해결

| 증상 | 원인 | 해결 |
|------|------|------|
| Flex item이 content보다 작게 줄지 않아 overflow | `min-width: auto` 기본값 | `min-width: 0` 추가 |
| 구 Safari에서 flex `gap` 미작동 | Safari 14 미만 | `@supports (gap: 1px)` + margin fallback |
| iPhone에서 full-height hero가 스크롤됨 | `100vh`가 숨겨진 주소바 포함 | `100svh`/`100dvh` + `100vh` fallback |
| Sticky header가 테이블 안에서 안 됨 | `position: sticky`가 table part에서 비호환 | 셀에 sticky 적용 |
| `:has()` 스타일이 안 씀 | 구 브라우저 미지원 | JS로 class/attribute 설정 fallback |
| Media query range syntax가 무시됨 | Chrome <104, Safari <16.4 | `min-width`/`max-width` 레거시 문법 사용 |

## 최종 검수 체크리스트

1. 지원 브라우저 매트릭스 정의 (예: Chrome 104+, Safari 16.4+, Firefox 102+)
2. 미디어쿼리 문법이 매트릭스와 일치하는지 확인 (range vs legacy)
3. 모든 modern property에 fallback 선언이 위쪽에 있는지
4. `@supports`로 레이아웃 변경이 격리되어 있는지 (부분 적용 방지)
5. Viewport height 단위가 모바일 Safari에서 올바른지 (`100dvh`)
6. Flex/Grid의 `gap`이 target 브라우저에서 동작하는지
7. Safe area inset이 `viewport-fit=cover`와 함께 적용되는지 ([[Safe Area 대응 가이드]])
8. 실제 기기(최소 2종) + DevTools 리스폰시브 모드에서 최종 확인

## 출처
- https://developer.chrome.com/blog/cross-browser-by-default
- https://developer.mozilla.org/en-US/docs/Web/CSS/Guides/Media_queries/Using
- https://caniuse.com/css-media-range-syntax
- https://css-tricks.com/the-new-css-media-query-range-syntax/
- https://css-tricks.com/using-feature-detection-to-write-css-with-cross-browser-support/
- https://www.virtuosoqa.com/post/css-cross-browser-compatibility
- https://web.dev/blog/how-to-use-container-queries-now
