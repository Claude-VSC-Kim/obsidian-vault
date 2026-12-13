---
created: 2026-12-07
tags: [hermes, tokens, rtk, alternatives]
status: 승인
security: 일반
status_updated: 2026-12-07
---

# RTK 대체 오픈소스 비교

- 상위 카테고리: [[devtools]]
- 관련: [[Hermes 토큰 절약 설정]] · [[Hermes 토큰 사용량 절약]] · [[Claude Code CLI 토큰 절약]]

> 실행 요약은 [[Claude Code CLI 토큰 절약]] 4절과 [[Hermes 토큰 절약 설정]]의 "도구 출력 압축" 절에 있다. 이 노트는 상세 비교와 출처다.

## 1. 먼저 바로잡을 점: RTK도 Hermes를 지원한다

기존 [[Claude Code CLI 토큰 절약]]의 "Hermes 네이티브 도구 호출에는 직접 적용되지 않는다"는 낡았다. RTK README의 에이전트 표에 `Hermes | rtk init --agent hermes | plugin`이 있다. 다만 대상은 **셸/터미널 출력**이고, Hermes의 Read/Grep/Write 등 모든 도구 결과를 압축하는 것은 아니다. 즉 "Hermes에 못 씀"이 아니라 "터미널 출력 한정"으로 읽어야 한다.

## 2. 비교 (2026-12-07 확인)

| 도구 | 라이선스/규모 | 방식 | Hermes | 자체 측정(주의: 자기 보고) |
|---|---|---|---|---|
| **squeez** (`claudioemmanuel/squeez`) | Apache-2.0, 258★/33 fork, 2026-11-24 갱신 | 7개 CLI 훅. 가역 저장, 순감소 거부, 실패 시 통과(fail-open) | **지원**: output hook + `squeez-fallback` 플러그인(opt-in). Read/Grep 제한은 미지원 | 7일/27세션 323,964 tokens 회피(chars/4 추정) |
| **ctxprune** (`riceharvest/ctxprune`) | 0BSD, 0★/1 fork, 2026-11-21 갱신 | 손실 없는(`safe`) 도구 출력 압축, MCP JSON→행, 중복 참조 | **지원**(README에 Hermes 명시) | MCP 헤비 8.7%, Opus 12.0%, 일반 코딩 0.3~4% |
| **Headroom** (`headroomlabs-ai/headroom`) | Apache-2.0, 81,675★/6,450 fork, 2026-12-07 갱신 | Python/TS 라이브러리·프록시·MCP. 도구 출력/로그/RAG/파일 | **미확인**: README 지원 목록에 Hermes 없음 | 4개 시나리오 입력 21~57%↓, 반복 JSON/로그 90%+ |
| **context-mode** (`mksglu/context-mode`) | Elastic-2.0(OSI 오픈소스 아님), 35,023★/2,421, 2026-12-07 갱신 | MCP 서버, 도구 출력 샌드박스 + SQLite FTS5 검색 | **미확인**: 11개 에이전트 지원, Hermes 없음 | 10KB+ 출력 중앙값 99.4% 보존(자체 벤치) |
| **sqz** (`ojuschugh1/sqz`) | Apache-2.0, 681★/45, 2026-11-12 갱신 | Rust, MCP 클라이언트, 반복 출력 13토큰 참조 | **목록에 없음** | 3,003회 압축 평균 24.7%, 반복 최대 92% |
| LLMLingua (`microsoft/LLMLingua`) | MIT, 6,946★ | 프롬프트/KV 압축 라이브러리(자동 적용 아님) | 파이프라인 직접 연결 필요 | 벤치마크 최대 20x(과제 의존) |
| ccusage (`ccusage/ccusage`) | MIT, 19,741★ | 측정/집계 도구(압축 아님) | `ccusage hermes` 지원 | — |

- 별점은 채택 신호일 뿐 품질/정확성 근거가 아니다. 대부분 벤치는 제작자 자기 측정이고, 토큰 수는 `bytes/4` 또는 `chars/4` 추정이다.
- 압축률 60~90%는 **명령/도구 출력** 기준이다. 시스템 프롬프트·도구 스키마·모델 출력은 줄지 않는다.
- context-mode의 ELv2는 OSI가 인정한 오픈소스 라이선스가 아니다. 상용/서비스 제공 조건을 별도 확인해야 한다.

## 3. 이 환경 권고

1. **1순위 시험: squeez.** Hermes의 `transform_terminal_output` 훅을 쓰는 `squeez-fallback` 플러그인 경로가 있고, 압축이 가역적이며 순감소를 거부하고 실패 시 통과한다. 기본 임계 `SQUEEZ_OUTPUT_MIN_CHARS=4000`, 해제는 `SQUEEZ_OUTPUT_DISABLE=1`. 새 세션에서 설치·등록 후 터미널 출력 위주 작업 3건으로 A/B.
2. **2순위: ctxprune.** 내용을 절대 버리면 안 되는 작업(감사/디버깅 로그)에 적합. MCP 헤비 8.7%, Opus 12.0%, 일반 코딩 0.3~4%라 비용 대비 효과는 작다. 0★/1 fork라 유지보수 상태는 직접 확인.
3. **보류: Headroom/context-mode/sqz.** README 지원 목록에 Hermes가 없다. Headroom은 프록시라 Hermes의 OpenAI 호환 엔드포인트 경로 확인 후, context-mode는 라이선스 확인 후.
4. RTK를 이미 쓸 거라면 터미널 출력에는 유효하다. 단 `rtk init --agent hermes` 적용 후 `rtk gain`과 실제 재조회 횟수를 같이 본다.

## 4. 측정 규칙

- 같은 작업 3회, 압축 전/후 비교: `hermes prompt-size --platform telegram`, `hermes insights`의 입력 토큰, 재조회/실패 횟수, 결과 품질.
- 압축률보다 "재조회가 늘지 않았는가"가 중요. 압축으로 핵심이 잘리면 다음 턴에서 다시 읽어 총토큰이 늘어난다.
- 설정/도구셋 변경은 이 노트가 아니라 새 세션에서. 승인 문서([[Hermes 토큰 절약 설정]])는 사용자 지시 시에만 수정한다.

## 출처

- GitHub API 메타데이터(2026-12-07): squeez, ctxprune, headroom, rtk, context-mode, sqz
- 각 저장소 README(2026-12-07): squeez(7개 호스트/Hermes 플러그인), ctxprune(Hermes/손실 없음), headroom(에이전트 목록/수치), context-mode(ELv2/11개 에이전트), rtk(`rtk init --agent hermes`)
- 이전 조사: [[Claude Code CLI 토큰 절약]] 4절