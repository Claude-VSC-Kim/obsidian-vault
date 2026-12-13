---
created: 2026-12-06
tags: [hermes, claude-code, tokens, cost]
status: 승인
security: 일반
status_updated: 2026-12-07
---

# Claude Code CLI 토큰 절약

- 상위 카테고리: [[devtools]]
- 관련: [[Hermes 토큰 사용량 절약]]

## 1. 전제

- Claude Code CLI(`claude -p`)는 Hermes와 별도 프로세스다. Hermes의 컨텍스트 압축이나 `insights`가 CLI 내부 토큰에 적용되지 않는다.
- 비용은 두 층으로 나뉜다. ① CLI 내부 컨텍스트와 에이전트 루프(모델 과금/플랜 한도) ② Hermes로 반환되는 출력(Hermes 컨텍스트).
- 이 컨테이너에는 `claude` 바이너리가 없어 직접 측정은 못 했다. 아래 내용은 공식 문서와 공식 GitHub 저장소 기준(2026-12-06)이다. API 과금뿐 아니라 구독 계정 한도와, Claude Code CLI에 붙일 수 있는 오픈소스 도구도 포함한다.

## 2. 효과가 큰 순서

1. **실행 1회를 짧게**: `--max-turns`는 기본 무제한이다. 에이전트 루프는 턴마다 전체 대화와 도구 결과를 다시 보내므로 루프가 길어질수록 비용이 커진다. Hermes에서는 `--max-turns 5~15` + `--max-budget-usd`를 항상 붙인다.
2. **모델·노력·생각**: 현재 문서 기준으로 Sonnet이 대부분의 코딩에 충분하고 Opus보다 저렴하다. Opus/Fable은 복잡한 아키텍처/멀티스텝 추론에만, Haiku는 단순 작업/서브에이전트에는 더 적합하다. `--effort low`는 단순 작업에 쓴다. thinking 토큰은 출력 토큰으로 과금되며, 최신 모델은 사고를 끌 수 없어 effort로 조절한다. 고정 예산 모델은 `MAX_THINKING_TOKENS`로 낮출 수 있고, 적응형 모델은 그 값을 무시하고 effort를 쓴다.
3. **도구 제한**: `--tools Read`(리뷰), `Read,Edit`(수정), `""`(텍스트+stdin)를 쓴다. `--allowedTools`는 "승인 없이 실행"이지 제한이 아니다. 실제 제거는 `--tools`/`--disallowedTools`로 한다. `--tools`는 MCP 도구에는 적용되지 않는다.
4. **주변 컨텍스트**: CLAUDE.md는 세션마다 로드되므로 200줄 이하로 유지하고, 특정 워크플로 지침은 skills로 옮겨 필요할 때만 로드한다. MCP 도구 정의는 기본 지연 로딩이지만, 미사용 서버는 끄고 `gh`/`aws` 같은 CLI 도구를 우선한다. 코드 인텔리전스 플러그인은 타이핑 언어에서 파일 탐색을 줄여 오히려 토큰을 절감할 수 있다. 훅은 테스트 출력처럼 큰 결과를 잘라내는 데 쓴다.
5. **Hermes 반환 출력**: `--verbose`, `stream-json`, `--include-partial-messages`는 트랜스크립트를 Hermes에 넣는다. 자동화에서는 피한다. JSON은 파일로 저장하고 `.result`와 usage 요약만 출력한다. 코딩은 파일 수정 후 짧은 요약만 받고, Hermes가 이미 읽은 파일을 CLI 프롬프트에 다시 넣지 않는다.
6. **세션/압축**: print mode는 1회성이다. 무관한 작업에 `--continue`/`--resume`을 쓰면 과거 대화를 다시 읽는다. `/clear`는 새 세션이라 비용이 없고, `/compact`는 대화를 요약 요청으로 읽으므로 큰 요청이다. 1M 모델의 기본 auto-compact은 `auto`≈400K(실제 압축 ~367K), 200K 모델은 200K다.
7. **캐시**: 시스템 프롬프트/도구 정의/CLAUDE.md/settings의 prefix가 캐시된다. 모델·노력 변경, MCP/플러그인 토글, 도구 전체 거부, compaction, 이미지 누적, 업그레이드 시 무효화된다. 배치 작업에서는 이 prefix를 고정하고 작업 프롬프트만 바꾼다.

## 3. 구독 계정에서의 실제 의미

- 하나의 구독(Pro/Max/Ultra)이 웹·데스크톱·모바일과 Claude Code에 함께 적용되고 **같은 사용 풀**을 공유한다. CLI도 웹과 같은 5시간 세션/주간 한도를 쓴다.
- Pro/Max는 5시간 세션 + 주간, Ultra는 주간만(검증 계정). Max/Ultra는 Fable 별도 주간 한도가 있다. 한도는 메시지 수가 아니라 모델/노력/도구/대화 길이/파일/멀티스텝에 따라 달라진다.
- 구독 잔여는 `/status`와 `Settings > Usage`에서 본다. `/cost`는 API 과금 세션의 토큰/금액 표시라 구독 잔여와 혼동하면 안 된다.
- `ANTHROPIC_API_KEY`가 있으면 Claude Code가 구독 대신 API 과금으로 갈 수 있다. `/login`으로 구독 계정으로 전환하고, Console 자격증명/자동 충전과 섞지 않는다.
- Max/Ultra의 월 API 크레딧은 Claude Code/앱에서 쓸 수 없고 usage credits와도 별개다. usage credits는 포함 한도 후 표준 API 요율로 전환되며, 월 지출 한도/잔액으로 제한하고 자동 충전은 웹에서만 가능하다. 구매 시 만료를 확인한다.
- 한도에 걸리면 업그레이드, usage credits, Console API 구매, 대기 중 선택이다. 5시간 한도에서 진행 중인 응답은 "wrapping up"으로 짧게 마무리될 수 있으며 주간 한도를 소모한다(Pro/Max/Ultra 예외 동작이 다름).
- 구독은 토큰당 청구가 아니므로 "토큰 절약"의 직접 효과는 한도/레이트/사용량 크레딧 소모 감소다. 모델/노력/도구/컨텍스트는 여전히 한도를 소모하므로 1~2번 항목은 유효하다.

## 4. 오픈소스 보조 도구

- **RTK** (`rtk-ai/rtk`, 88,067 stars/5,669 forks/519 releases, 2026-01-22 생성): Claude Code 훅으로 셸 명령 출력을 압축한다. 테스트/빌드/로그/ diff를 100+ 명령에서 줄이고 `rtk gain`으로 절약을 본다. `rtk init -g`로 설치, `rtk claude`로 프록시 실행, 파이프라인으로 비셸 출력/대용량 읽기/프록시/간결한 출력까지 확장 가능. 단, 90%는 **명령 출력** 기준이고 전체 토큰/청구액이 아니다. 토큰 수는 `bytes/4` 추정이라 비율은 신뢰해도 절대치는 근사치다. 공식 Anthropic 도구가 아니며, Apache-2.0 + BUSL-1.1(`rtk-oss-*`는 Apache-2.0만, 프록시는 BUSL-1.1), 상용 재배포는 별도 문의. 텔레메트리는 기본 off, 명령/파일 내용 미수집, 옵트인. Claude Code CLI 훅에는 적용되고, Hermes도 `rtk init --agent hermes` 플러그인으로 지원하지만 **터미널/셸 출력 한정**이다. Read/Grep/Write 같은 도구 결과 전체는 대상이 아니다.
- **LLMLingua** (`microsoft/LLMLingua`, 6,946 stars/465 forks, MIT, 2023-07-07): 프롬프트/KV 캐시를 최대 20x 압축하는 라이브러리(EMNLP'23/ACL'24). Claude Code CLI에 자동 적용되는 드롭인이 아니라, 파이프라인/프록시로 프롬프트와 도구 출력을 가로채 직접 연결해야 한다. 적용 전후 품질을 측정해야 한다.
- **ccusage** (`ccusage/ccusage`, 19,741 stars/960 forks, MIT, 2025-05-29): 토큰을 줄이는 도구가 아니라 로컬 사용량 데이터를 집계하는 도구다. `npx ccusage claude daily`, `ccusage hermes daily`, `ccusage weekly/monthly/session`, `ccusage blocks`(5시간 청구 구간)를 써서 A/B 전후를 확인한다. Anthropic 플랜 잔여 한도와는 별개다.

### Hermes 적용 범위 (2026-12-07 추가)

- **squeez** (`claudioemmanuel/squeez`, Apache-2.0, 258★/33 fork, 2026-11-24 갱신): 7개 CLI 훅. Hermes는 `transform_terminal_output` 훅을 쓰는 `squeez-fallback` 플러그인으로 opt-in. 터미널/명령 출력을 압축하고 원문은 `$HERMES_HOME/cache/squeez-raw/`에 가역 보관. Read/Grep 제한은 미지원. `SQUEEZ_OUTPUT_MIN_CHARS=4000`, `SQUEEZ_OUTPUT_DISABLE=1`. 자체 측정 7일/27세션 323,964토큰 회피(chars/4 추정).
- **ctxprune** (`riceharvest/ctxprune`, 0BSD, 0★/1 fork, 2026-11-21 갱신): Hermes 지원. `safe` 모드는 내용을 버리지 않는 lossless. MCP 헤비 8.7%, Opus 12.0%, 일반 코딩 0.3~4%. 0★/1 fork라 유지보수 상태를 직접 확인.
- **Headroom** (`headroomlabs-ai/headroom`, Apache-2.0, 81,675★/6,450, 2026-12-07 갱신): 라이브러리/프록시/MCP. 입력 21~57%↓(자체, 4개 시나리오), 반복 JSON/로그 90%+. README 지원 목록에 Hermes가 없어 통합 방식 확인 전 도입 보류.
- **context-mode** (`mksglu/context-mode`, Elastic-2.0): MCP 서버/11개 에이전트, 10KB+ 출력 중앙값 99.4% 보존(자체). Hermes 미확인. ELv2는 OSI 오픈소스가 아니므로 라이선스 확인 필요.
- **sqz** (`ojuschugh1/sqz`, Apache-2.0, 681★/45, 2026-11-12 갱신): MCP 클라이언트용, 평균 24.7%·반복 최대 92%. Hermes 목록에 없음.

위 수치는 대부분 제작자 자기 측정이고 토큰 수는 `chars/4` 추정이다. 압축률보다 재조회/실패/품질을 함께 본다. RTK는 2026-12-07 기준 89,040★/5,759 fork, 2026-12-06 갱신. 상세 비교는 [[RTK 대체 오픈소스 비교]].

## 5. Hermes용 명령 템플릿

```bash
claude -p "<구체적 작업: 파일/함수/완료 조건/출력 형식>" \
  --model sonnet --effort medium \
  --tools Read,Edit \
  --max-turns 10 --max-budget-usd 1 \
  --output-format json > /tmp/claude-last.json
jq -r '.result' /tmp/claude-last.json
jq '{num_turns,total_cost_usd,usage}' /tmp/claude-last.json >> ~/.hermes/claude-usage.log
```

- 리뷰: `--tools Read --effort low --max-turns 5`.
- 텍스트만: `cat file | claude -p "..." --tools "" --max-turns 1` (MCP가 있으면 `--bare`/`--strict-mcp-config`로 분리).
- `--max-budget-usd`는 클라이언트 추정치라 초과할 수 있고 서브에이전트 지출도 포함한다. 여유를 둔다.
- Hermes `timeout`은 프로세스만 끊을 뿐 이미 쓴 토큰은 청구된다. 예산 상한을 함께 둔다.

## 6. 측정/주의

- 같은 작업으로 baseline과 최적화를 비교한다. `usage`의 입력/출력/cache 토큰, `num_turns`, `total_cost_usd`를 본다. 일반적인 절감률보다 이 비교가 낫다.
- 구독이면 `/status`와 `Settings > Usage`로 잔여/한도를 보고, API 과금이면 `/cost`와 `/usage`를 쓴다. `/cost`는 API 과금 세션 기준이다. 캐시 적중률과 추천(CLAUDE.md 크기 등)을 확인한다.
- `--bare`와 도구 비활성화는 품질을 떨어뜨릴 수 있다. 토큰만 보지 말고 결과 품질도 비교한다.
- 구독 플랜은 토큰당 청구가 아니므로 "토큰 절약"은 한도/레이트/사용량 크레딧 소모 감소로 해석한다.

## 7. 출처

- Anthropic Help Center(2026-12-06 접근): "Use Claude Code with your Pro, Max, or Ultra plan", "Manage usage credits for paid Claude plans", "Usage limit best practices", "Models, usage, and limits in Claude Code".
- Claude Code 공식 문서(2026-12-06 접근): Manage costs effectively, Model configuration, How Claude Code uses prompt caching, Explore the context window, Run Claude Code programmatically, CLI reference.
- GitHub(2026-12-06 접근): `rtk-ai/rtk`, `microsoft/LLMLingua`, `ccusage/ccusage`. RTK/LLMLingua/ccusage는 제3자 도구이며 Anthropic의 공식 추천이 아니다. RTK는 Claude Code CLI 훅, LLMLingua는 프롬프트 압축 라이브러리, ccusage는 측정 도구다.
- GitHub API 메타데이터/각 README(2026-12-07 접근): `rtk-ai/rtk`, `claudioemmanuel/squeez`, `riceharvest/ctxprune`, `headroomlabs-ai/headroom`, `mksglu/context-mode`, `ojuschugh1/sqz`. RTK의 Hermes 플러그인 행은 README에서 확인했다.
- Hermes `claude-code` 스킬 v2.2.1: Hermes에서 CLI를 호출하는 통합 가이드.
- CLI 플래그/모델명은 버전마다 바뀌므로 `claude --version`, `claude --help`, `/usage`/`/status`로 확인한다.