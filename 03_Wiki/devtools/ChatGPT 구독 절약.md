---
created: 2026-12-06
tags: [chatgpt, subscription, usage, tokens, saving]
status: 승인
security: 일반
status_updated: 2026-12-16
---

# ChatGPT 구독 절약

- 상위 카테고리: [[devtools]]
- 관련: [[Claude Code CLI 토큰 절약]] · [[Claude/CLAUDE]] · [[ChatGPT 작동 방식·사용·확장 정리]]

## 1. 전제

- ChatGPT 구독은 토큰당 청구가 아니라 월간 플랜 + 사용량 허용량(allowance) 방식이다. Plus/Pro/Business는 12월부터 ChatGPT와 Codex가 허용량을 공유하고, 토큰 기준으로 소모된다.
- 더 비싼 모델/복잡한 작업/긴 대화/도구 사용/정보 검색/추론/속도 모드일수록 허용량을 더 쓴다. Instant chat은 사용량에서 제외된다.
- `Settings → Usage`에서 합산 잔여/리셋을 본다. 한도에 걸리면 대기/업그레이드/크레딧 구매다. Support는 한도를 리셋할 수 없고, 설정으로 우회할 수 없다.
- API 사용과 별개다. Plus의 API usage는 별도 과금이고, Pro 일부 티어에는 앱/에이전트용 월 API 크레딧이 포함되지만 구독 허용량과 같지 않다.

## 2. 플랜/한도

- Plus는 $20/월로 더 많은 메시지/모델/추론/도구를 준다. API usage는 별도다.
- Pro 100/200/500은 각각 $100/$200/$500이다. Pro 200이 Pro 100보다 많은 Work/Codex 허용량을 주고, Pro 500이 최대다. 더 큰 허용량이 두 배의 작업을 보장하지 않는다.
- 주간 GPT-6 Pro 메시지 한도는 Work/Codex 허용량과 별도다.
- 모델별 허용량이 다르고, 모델 한도에 도달하면 리셋 전까지 그 모델이 안 될 수 있다. 다른 모델로 전환할 수 있지만 모델별 허용량은 따로다.
- Pro 200은 GPT-6.2 Sol Codex에서만 Ultrafast를 주고, Pro 500은 Ultrafast를 포함한다. Pro 100은 미포함이다.
- Ultrafast는 GPT-6 Astra/6.1 Sol에서 표준 사용량의 8배(이후 크레딧은 6배 요율), Fast는 Standard의 2.5배를 쓴다. 속도가 정말 필요할 때만 쓴다.

## 3. 모델/속도 선택

- 기본은 Standard다. 응답이 충분하면 Fast/Ultrafast를 쓰지 않는다. Fast는 2.5배, GPT-6 Astra/Sol Ultrafast는 8배 허용량이다.
- 간단한 질문/요약/포맷팅은 작은 모델이나 Instant chat을 쓴다. 큰 추론/에이전트/코딩은 강한 모델을 쓴다.
- 모델 피커에서 현재 가용 모델과 한도를 확인한다. 모델마다 한도가 다르다.
- 공식 안내상 Instant chat은 사용량에서 제외된다. 가용한 경우 간단한 질문은 그 모드를 활용한다.

## 4. 컨텍스트/도구

- 같은 파일/문맥을 반복 업로드하거나 재입력하지 않는다. Projects에 파일/인스트럭션을 모아 재사용한다.
- 프로젝트 인스트럭션은 그 프로젝트에만 적용되고 전역 custom instructions를 덮어쓴다. 프로젝트별 규칙은 여기에 두고, 전역 custom instructions는 짧게 유지한다.
- Custom instructions는 모든 대화에 적용되고, memory는 관련 대화에서 참조된다. 둘 다 검토/삭제할 수 있고, 공유/격리 프로젝트에는 project-only memory를 쓴다.
- 딥리서치/파일/이미지/데이터 분석/이미지 생성/Codex/Work 등은 별도 허용량이나 추가 소모를 쓸 수 있다. 간단한 질문에 딥리서치를 쓰지 말고 필요한 도구만 켠다.
- 관련 질문을 한 메시지로 묶고, 맥락을 처음부터 구체적으로 제공해 되묻는 라운드/재시도를 줄인다. (실무 팁)
- 긴 작업은 중간 산출물로 나눠 재작업과 반복 추론을 줄인다. (실무 팁)

## 5. 크레딧/자동 충전

- 포함 허용량을 먼저 쓰고, 초과 시 크레딧을 쓴다. 크레딧은 Codex/Work/Word/Excel/PowerPoint 등 지원 기능에 한정된 pay-as-you-go다. 모든 모델/기능에 추가 용도는 아니다.
- 자동 충전은 잔액이 최소치 이하면 목표치까지 자동 구매한다. 월 지출 한도로 제한한다. 크레딧은 지갑과 별개다.
- 크레딧은 구매 후 12개월 만료(일본은 2026-11-13 이후 구매 180일), 미사용 이월 없음, 원칙적 환불 불가, 현금 가치/양도 없음이다.
- "크레딧 사용 전 물어봐" 같은 저장 인스트럭션은 청구 승인 단계를 추가하지 않는다. 자동 충전을 쓸 때는 실제 잔액/한도 설정을 확인한다.
- 자동 충전은 사용 크레딧을 구매하고 지갑을 채우지 않는다. (설정 확인 필요)

## 6. 체크리스트

- [ ] `Settings → Usage`에서 합산 잔여/리셋 확인
- [ ] 단순 작업은 Standard/작은 모델/Instant chat
- [ ] Fast/Ultrafast는 속도가 정말 필요할 때만
- [ ] 같은 자료 재업로드/재입력 제거, Projects 활용
- [ ] 프로젝트 인스트럭션은 프로젝트에만, 전역 custom instructions는 짧게
- [ ] 딥리서치/파일/도구/코드 실행은 필요한 때만
- [ ] Pro 티어는 실제 사용량 보고 선택(허용량이 선형 증가한다고 가정 금지)
- [ ] 자동 충전/월 지출 한도/만료 확인. "물어봐" 인스트럭션만 믿지 않기
- [ ] API 구독 허용량과 ChatGPT 구독 허용량 혼동 금지

## 7. 출처

- OpenAI Help Center, "Understanding ChatGPT and Codex usage limits" (2026-12-06 접근)
- "About ChatGPT Pro tiers" (2026-12-06 접근)
- "Using Credits for Flexible Usage in ChatGPT (Personal plans)" (2026-12-06 접근)
- "What is ChatGPT Plus?" (2026-12-06 접근)
- "Projects in ChatGPT", "ChatGPT Custom Instructions", "Memory in ChatGPT" (2026-12-06 접근)