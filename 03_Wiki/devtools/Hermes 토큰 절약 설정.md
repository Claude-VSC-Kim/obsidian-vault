---
created: 2026-12-06
tags: [hermes, tokens, settings]
status: 승인
security: 일반
status_updated: 2026-12-07
---

# Hermes 토큰 절약 — 운영 설정

- 상위 카테고리: [[devtools]]
- 관련: [[Hermes 토큰 사용량 절약]]

## 규칙
1. 세션은 작업 단위로 분리. 긴 세션은 `/compress`를 한계 전에 수동 실행.
2. 병렬 조사는 `delegate_task`로 넘기고 요약만 받기.
3. 여러 파일/명령은 `execute_code` 스크립트로 한 번에 처리.
4. 파일 전체 `cat` 금지. `grep`/`head`/`tail`/스크립트로 필요한 범위만 출력.
5. 세션 중 시스템 프롬프트·컨텍스트 파일·메모리·모델을 바꾸지 않기. 설정 변경은 새 세션에서.
6. 측정은 `hermes prompt-size --platform <플랫폼>`, `hermes insights`. `/usage`는 제공자에 따라 없을 수 있음.
7. `/title`로 세션을 구분하고 끝난 세션은 정리.

## 적용 제외
- 칸반/텔레그램 도구셋 비활성화 (사용 중)
- `micro_compact`, `tool_output.max_bytes` 하향, `proactive_prune` (캐시/재조회 비용 대비 이득 불확실)

## 도구 출력 압축 (2026-12-07 추가)

- RTK류는 셸/터미널 출력만 압축한다. Hermes는 `rtk init --agent hermes` 플러그인으로 지원하지만 Read/Grep/Write는 대상이 아니다.
- squeez는 Hermes `transform_terminal_output` 훅의 `squeez-fallback` 플러그인으로 opt-in한다. 원문은 가역 보관되고, `SQUEEZ_OUTPUT_MIN_CHARS=4000` 미만은 통과, `SQUEEZ_OUTPUT_DISABLE=1`로 해제한다.
- Read/Grep/Write는 압축 도구가 아니라 범위 읽기와 `execute_code` 배치로 줄인다.
- 압축 도구 도입/설정 변경은 새 세션에서 하고, 작업 전 해제 경로를 확인한다.
- 상세 비교: [[RTK 대체 오픈소스 비교]]

## 참고
- 모델별 설정값은 컨텍스트 창에 비례하므로 수치를 고정하지 않음. 상세: [[Hermes 토큰 사용량 절약]]