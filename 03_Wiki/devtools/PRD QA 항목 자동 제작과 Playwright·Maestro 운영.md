---
created: 2026-12-23
status: 승인
security: 일반
status_updated: 2026-12-23
tags: [qa, playwright, maestro, e2e, testing, report]
---

# PRD QA 항목 자동 제작과 Playwright·Maestro 운영

- 상위 카테고리: [[devtools]]
- 관련: [[안드로이드-QA-환경-세션-요약]] · [[모바일 관측·테스트·디자인·업데이트 전략]] · [[CSS 미디어쿼리 크로스브라우저 호환 가이드]] · [[프로젝트-생성-작업-시작-루트]] · [[에이전트 프로필 Git 규칙]] · [[검수-시각-검증-누락]] · [[03_Wiki]]

> 문서 기준/미검증: 실제 PRD/앱/웹으로 실행한 결과가 아니다. 도구 문서와 이 환경의 설치 확인 기준이다.

## 0. 결론과 범위

- 전제: iOS/맥 장비가 없으므로 iOS 실기기/시뮬레이터는 범위에서 제외한다.
- 커버 범위: Android 에뮬레이터(가능하면 Android 실기기 추가), PC 브라우저, 미디어 쿼리/반응형, PRD 기반 QA 항목 자동 제작, 웹은 Playwright, 앱은 Maestro, QA 리포트는 프로젝트 md.
- “확실히 커버”는 정의된 매트릭스 안에서만 성립한다. 테스트 그린은 실행된 것만 증명하고, 미테스트/제외/블로킹을 리포트에 남겨야 커버리지 주장이 된다.

## 1. 3회 재귀 검토 기록

1. **목표/제약/성공 기준 재정의**: iOS/맥 없음, CI 비의존, 수동/스크립트/배포 실행, PRD에서 QA 항목 자동 제작, 웹 Playwright/앱 Maestro, 프로젝트 md 리포트. 성공 기준은 “명시된 매트릭스에서 실행되고, REQ/TC별 결과와 미테스트/제외가 남고, 생성한 테스트가 일부러 실패했을 때 실제로 잡히는 것”이다.
2. **대안/위험/의존성/되돌리기**: WebdriverIO/Cypress/Selenium/시각 회귀 도구를 비교했다. Playwright WebKit은 실제 Safari가 아니고, Maestro 로컬 iOS 실기기 지원은 문서상 미지원이며, 에뮬레이터는 성능/기기 파편화 대표성이 낮다. QA 리포트는 프로젝트 md로 분리해 볼트와 중복을 막는다. 도구/규칙 교체는 설정/문서 수준이라 되돌리기 쉽다.
3. **실행 계획/검증/중단 기준**: PRD에서 REQ/TC/오라클/테스트 데이터 추출 → 커버리지 매트릭스 → 코드 생성 → 리뷰/뮤테이션 확인 → 실행 → md 집계. 앱 빌드/기기/경로가 없으면 중단하거나 미완료로 남긴다. 그린만 보고 커버라고 말하지 않는다. 3회 후 결론: 현재 전제(Android/PC, iOS 제외)면 Playwright+Maestro가 현실적이고, iOS가 필요해지면 Mac/클라우드가 필요하다.

## 2. 현재 WSL 환경 스냅샷 (2026-12-23)

- Maestro 2.5.1: `~/.maestro/bin/maestro`. PATH에는 없어서 `maestro`가 바로 안 됨.
- Android SDK: `/usr/lib/android-sdk`, adb 1.0.41, Java 17.0.21.
- AVD: Medium_Phone, api_25/29, Pixel_4/7a/9/9a, Tablet_10/7. `/dev/kvm` 있고 vmx/svm 16개 → 에뮬레이터 부팅 가능.
- 현재 `adb devices`는 비어 있고 `maestro list-devices`는 Web chromium만 보임. 설치/의존성은 OK, 붙은 디바이스는 없음.
- Android 실기기 연결 시 `adb devices`에서 `device` 확인 → `maestro list-devices` → `--device <serial>`로 명시. WSL에서 안 보이면 adb/USB 브리지 문제일 수 있다.

## 3. PRD → QA 테스트 항목 자동 제작

### 입력 규칙

- REQ ID, 수락 기준, 정상/비정상, 우선순위, 플랫폼/기기/뷰포트, 테스트 데이터, 명시적 요구/추론 구분을 포함한다.
- 각 REQ에 최소 1개의 해피패스와 1개의 부정/엣지 시나리오를 둔다. N/A면 이유를 적는다.
- 오라클은 UI 상태, 데이터/API, 부정 결과, 부작용으로 나눈다. “페이지가 열렸다”는 검증이 아니다.

### 파이프라인

1. **추출/정규화**: PRD/체크리스트에서 요구사항, 비즈니스 규칙, 불변식, 모호함, 테스트 데이터를 뽑는다.
2. **리스크/불변식**: 무엇이 깨지면 큰일인지, 항상 참이어야 하는 값/상태를 정한다.
3. **커버리지 매트릭스**: REQ → TC → 시나리오 → 우선순위 → 오라클. 모든 REQ가 최소 1개 이상 매핑되고, 미매핑/미테스트가 보이게 한다.
4. **테스트 항목 작성**: Given/When/Then 형태의 항목과 예상 결과를 만든다.
5. **코드 생성**: 웹은 Playwright TypeScript, 앱은 Maestro YAML. 셀렉터/데이터/정리(teardown)를 프로젝트 관례에 맞춘다.
6. **리뷰/뮤테이션**: 생성 코드를 사람이 리뷰하고, 동작을 일부러 깨서 테스트가 실패하는지 확인한다. 통과만 하는 테스트는 검증으로 보지 않는다.
7. **실행/집계/리포트**: CLI로 실행하고 JSON/JUnit을 REQ/TC 기준으로 집계해 프로젝트 md에 쓴다.

LLM/에이전트는 생성에 1회 관여하고, 반복 실행은 모델 없이 CLI로 돌린다. Playwright healer 같은 자동 수정은 무제한 루프로 두지 말고 최대 1회/사람 리뷰로 제한한다.

## 4. 웹: Playwright

- 실행: `npx playwright test` 같은 CLI. 스킬/Test Agents는 작성/계획/리뷰 지침이고, 일괄 실행은 CLI다. MCP/브라우저 자동화는 새 흐름 탐색이나 실패 분석에만 쓴다.
- 브라우저: Chromium/Firefox/WebKit. 실제 Safari/iOS Safari가 아니다. WebKit은 “Safari 근사”로만 표기한다.
- PC: Windows/Linux의 Chrome/Edge/Firefox를 대상으로 한다. macOS Safari는 맥 장비가 없어 제외한다. “PC”에 macOS가 포함되면 그 부분은 미테스트/제외다.
- 반응형/미디어쿼리: 360/390/430/768/1024/1280/1440/1920과 가로모드, 설계 브레이크포인트 ±1px을 우선한다. 가로 스크롤, 잘림/겹침, 고정 헤더/모달, 표/이미지/폼, 터치/키보드/줌을 확인한다.
- 시각: `toHaveScreenshot` 같은 스냅샷을 브라우저/OS별 베이스라인과 비교한다. 애니메이션/동적 데이터/네트워크를 고정하고, 크로스브라우저 픽셀 1:1 비교는 피한다. 폰트/안티앨리어싱 차이를 허용치로 둔다.
- 산출물: JSON/JUnit/HTML 리포트, 실패 시 스크린샷/트레이스. 토큰 절약을 위해 전체 JSON을 모델에 넣지 않고 실패/요약만 보낸다.

## 5. 앱: Maestro

- Android 에뮬레이터: adb/AVD로 부팅하고 앱을 설치한 뒤 `maestro test --device <serial> flows/`. Maestro는 앱이 이미 설치됐다고 가정한다.
- Android 실기기: USB 디버깅/ADB로 연결. WSL에서 adb가 못 보면 Windows/USB 브리지를 확인한다. 여러 대면 `--device`로 명시한다.
- iOS 시뮬레이터: Mac/Xcode가 필요하므로 현재 범위 밖이다. iOS 실기기는 로컬 공식 Maestro 지원이 문서상 미지원으로 보이며, 필요하면 클라우드/별도 러너를 쓴다. 이 부분은 문서 기준/미검증이다.
- YAML: `launchApp`, `tapOn`, `assertVisible` 같은 결정적 명령 위주. `clearState`/`stopApp`로 상태를 정리하고, sleep 대신 내장 대기를 쓴다. 테스트 빌드에서 애니메이션을 끈다.
- 산출물: JUnit/HTML 리포트, 스크린샷/영상. `--format junit --output report.xml`처럼 CI/배포 스크립트가 읽을 수 있게 남긴다.
- Maestro의 웹 지원은 beta/Chromium only라 웹 QA 주력으로 쓰지 않는다. 웹은 Playwright로 분리한다.

## 6. QA 리포트 (프로젝트 md)

- 위치: 프로젝트 `docs/QA_REPORT.md` 관례를 따른다. 런별 상세는 `docs/qa/runs/YYYY-MM-DD_HHmm.md`로 분리해도 된다.
- 자동 집계: 테스트 제목에 `[REQ-01][TC-01-01]` 태그를 넣고 JSON/JUnit을 파싱해 REQ/TC별 표를 만든다. 전체 JSON을 LLM에 넣지 말고 실패/요약만 보낸다.
- 필수 항목: 일시/커밋/URL/앱 버전/OS/기기/브라우저/뷰포트, 실행 범위/매트릭스, PASS/FAIL/SKIP/UNTESTED/BLOCKED 수, REQ/TC 표, 실패 원인/재현/아티팩트 경로, flaky vs 실제 실패, 미테스트/제외/블로킹, 판정(통과/보류/실패)과 다음 조치.
- 골격:

```markdown
# QA Report — <프로젝트/버전>

- 일시: YYYY-MM-DD HH:mm (KST)
- 대상: <웹 URL / 앱 빌드>
- 환경: <OS/브라우저/뷰포트 또는 Android 에뮬레이터/실기기>
- 커밋/빌드: <hash/APK/IPA>
- 범위: <P0 스모크 / 전체 매트릭스 / 수동>

## 요약
- 실행: 총 N / PASS N / FAIL N / SKIP N / UNTESTED N / BLOCKED N
- 판정: 통과 / 보류 / 실패

## REQ/TC 결과
| REQ | TC | 시나리오 | 결과 | 브라우저/기기/뷰포트 | 실패/아티팩트 |
|---|---|---|---|---|---|
| REQ-01 | TC-01-01 | <...> | PASS | <...> | - |

## 실패/블로킹
- <TC>: <증상> / <재현> / <아티팩트>

## 커버리지 공백
- 미테스트: <REQ/TC>
- 제외: <iOS/맥/실기기 파편화 등>
- 블로킹: <빌드/기기/경로>

## 다음 조치
- <...>
```

## 7. 어디까지 확실한가

- Android 에뮬레이터: 앱 UI 플로우/기본 반응형/상태에는 유효. 실기기 제조사/OS 버전 파편화, 성능/배터리/통신/센서는 별도다. 실기기 1대는 모든 Android 조합을 커버하지 않는다.
- PC: Windows/Linux의 Chromium/Firefox/WebKit과 지정 뷰포트에는 유효. macOS Safari는 장비가 없어 제외다. WebKit은 Safari가 아니다.
- iOS: 실기기/시뮬레이터 모두 현재 제외/미테스트다. 나중에 필요하면 Mac/Xcode 또는 클라우드 디바이스 팜이 필요하다.
- “확실한 커버”의 기준: 매트릭스에 적힌 브라우저/기기/뷰포트를 실제로 실행하고, 미테스트/제외를 리포트에 남기는 것. 그린 개수만으로 전체 커버라고 말하지 않는다.

## 8. 다음

- 실제 PRD, 웹 URL/빌드, 앱 경로/빌드, 대상 Android 에뮬레이터/실기기, PC OS/브라우저 목록이 있으면 위 매트릭스와 리포트 골격을 채운 뒤 1회 생성/실행/검증한다.
- iOS가 필요해지면 Mac/클라우드 확보 후 별도 매트릭스로 분리한다.

## 9. AGENTS.md 반영 문구

`AI-지시-샘플/files/AGENTS.md`는 보호된 지시문 파일이라 이 세션에서 직접 쓰기가 차단됐다. 아래 블록을 기존 `## 경계` 위에 붙인다. 같은 내용을 템플릿 파일 `AGENTS.qa-update.template.md`에도 남겼다.

```markdown
## QA/디버깅 도구
- 디버깅/QA 자동화는 웹은 Playwright CLI+스킬(Test Agents), 앱은 Maestro를 기본으로 쓴다.
- MCP/브라우저 자동화는 탐색/실패 분석에만 쓰고, 스위트 일괄 실행은 CLI로 한다. MCP를 전체 스위트 실행 용도로 쓰지 않는다.
- iOS/맥 장비가 없으면 iOS 실기기/시뮬레이터는 범위에서 제외하고, QA 리포트에 미테스트/제외로 남긴다. Android는 에뮬레이터를 기본으로 하고 필요 시 실기기(USB 디버깅/ADB)를 쓴다.
- Playwright WebKit은 실제 Safari가 아니다. iOS Safari 커버라고 쓰지 않는다.
- QA 리포트는 프로젝트 md로 남기고 REQ/TC별 PASS/FAIL/SKIP/UNTESTED/BLOCKED와 실패 아티팩트 경로를 기록한다.
```

## 출처

- Playwright Docs: Test Agents / CLI / Visual / Test Configuration
- Maestro Docs: Supported platforms / Android / Specify and start devices
- 이 환경의 `web-e2e-qa` 스킬과 `안드로이드-QA-환경-세션-요약`
