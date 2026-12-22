---
created: 2026-12-20
status: 신규
security: 일반
status_updated: 2026-12-20
tags: [ai, rules, model-neutral, agents-md, workflow]
---

# AI 규칙 모델 중립 기준

- 상위 카테고리: [[devtools]]
- 관련: [[AI 설정 인덱스]] · [[에이전트 위임과 검증]] · [[코딩 규칙]] · [[하네스와-워크트리-지원-매트릭스]] · [[AI-지시-샘플]] · [[Claude]] · [[ChatGPT 작동 방식·사용·확장 정리]] · [[모델 중립 개발 루프-개념도]] · [[규칙-파일-명령-사용법-분리]] · [[프로젝트-생성-개발-루트-ChatGPT-비교-보고서]]

> 문서 기준/미검증: 2026-12-20 공식 문서 확인. 실제 제품/플랜/지역/버전에 따라 기능/UI/한도가 다를 수 있다. 런타임 로드/도구 접근은 새 세션/환경에서 확인한다. 비밀/자격증명/개인경로는 넣지 않는다.

## 1. 목적/범위

- 이 노트는 AI 코딩 에이전트 공통 규칙의 원본이다. Hermes 없이도 동작한다. Hermes는 이 Markdown 규칙 파일을 만들고 관리하는 도구일 뿐, 규칙 자체가 Hermes 전용이 아니다.
- 프로필의 모델만 바꿔도 같은 규칙을 쓴다. 모델 차이는 모델 설정(config.yaml)과 모델 어댑터에서만 다룬다.
- 3-pass 검토는 Hermes 전용이다. 공통 규칙에는 넣지 않는다. 다른 모델은 실행 검증으로 대체한다.

## 2. 공통 원칙

1. 한 원본, 얇은 어댑터
   - 공통 규칙/명령/보안 경계는 이 노트나 공통 노트에 원자적으로 쓴다.
   - AI별 파일명/자동 로드/문법/맥락 방식은 어댑터/설정에서만 바꾼다.
   - 같은 내용을 여러 AI 파일에 복사하지 않는다. 링크/공통 ID로 참조한다.
2. 자명한 것은 쓰지 않는다
   - 저장소/문서에서 알 수 있는 내용, 아키텍처를 반복하지 않는다.
   - 항상 로드되는 지침은 짧게. 다단계/경로별/도메인별 절차는 스킬/규칙/별도 파일로 분리해 필요할 때 로드한다.
   - 공식 권장: CLAUDE.md는 세션마다 로드되므로 짧게, 200줄 이하 목표. AGENTS.md도 공통 기준으로 쓰되 만능이 아니다.
3. 구체적이고 검증 가능하게
   - “코드 정리” 대신 “이 파일/이 명령/이 기준을 통과”처럼 쓴다.
   - 명령, 기대 출력, 완료 기준, 실패 시 중단/에스컬레이션을 적는다.
   - 애매한 요구는 질문/범위 확인 후 진행한다.
4. 안내와 강제를 구분
   - 일반 규칙/AGENTS/CLAUDE/프로젝트 지침은 모델이 따르는 안내다. 강제 설정이 아니다.
   - 예외 없는 규칙(보호 파일, main 직접 푸시 금지, 비밀 금지, 배포 구조)은 훅/권한/CI/브랜치 보호 같은 결정적 계층에 둔다.
   - 모델은 안내, 하네스는 결정. 같은 것을 양쪽에 중복시키지 않는다.
5. 검증은 통과/실패로
   - 좁은 명령(린트/포맷/타입/빌드/테스트)을 실행하고 명령+결과를 남긴다.
   - 공유/광범위 변경은 전체 테스트/회귀. 문법 검사만으로 로직을 증명하지 않는다.
   - 구현 확인 검증은 작업자가 같은 브랜치/맥락에서. 실패 시 수정/재작업/재검증. 통과 전 PR 금지.
   - PR에는 AC/파일/검증/위험/증거만. PR 단계 별도 검증 호출 없음.
   - 병합 후 필요시 사용자 직접 또는 별도 검증 도구가 전체/지정 영역 검증/보고. 검증은 보고/반려만; 수정/재푸시는 작업자/소유자.
   - 저위험은 검증 생략 가능해도 최종 diff/AC/핵심 회귀 확인은 남긴다.
6. 병렬/격리
   - 독립 파일/모듈, 동시 수정, 장시간/격리 테스트/리뷰일 때만 병렬/워크트리.
   - 읽기/조사, 같은 파일/공유 상태/순차 의존/모호한 요구는 순차/파일 소유권/통합 조정.
   - 브랜치만 분리해도 같은 디렉터리 동시 수정은 격리되지 않는다. 동시 편집이면 별도 워크트리/세션.
   - DB/캐시/시크릿/서비스/네트워크는 워크트리로 격리되지 않는다. 별도/순차.
   - 공유 상태는 격리 대상이 아니다. 정상 종료는 clean/pushed; PR 후/종료 시 워크트리/브랜치/원격 정리. 자동 보존/force 금지.
7. PR/병합 소유
   - 작업자: 브랜치/구현/구현 확인 검증/보고/자기 브랜치 push/수정/재푸시.
   - 위임 상위 에이전트: PR 생성/갱신/리뷰 조정/CI 확인/충돌/병합/롤백. 작업자/소유자는 PR 병합/롤백하지 않는다.
   - main 직접 푸시 금지. 자동 커밋/푸시는 정책상 허용된 `default/<task>` 등만.
   - 병합 후 최신 main 확인/스모크. 필요시 최종 검증.
8. 배포/링크
   - 내부 문서/이미지/에셋은 문서 위치 기준 상대 경로. 외부 URL은 절대 주소.
   - 배포 루트 = URL 루트 1:1. 설치 폴더 하나 정하고 원래 구조 그대로 복사.
   - 파일 이동/이름 변경/경로 수정 없음. 평탄화/절대 파일 경로/URL 구조와 다른 배포 디렉터리 금지.
   - 배포 후 다른 설치 위치에 복사해 링크/이미지/에셋 확인.
9. 보안/데이터
   - 비밀/키/토큰/개인경로/자격증명을 규칙/샘플/노트에 넣지 않는다. 환경변수/시크릿 저장소.
   - 메모리/프로젝트 맥락에는 지속 선호/사실만. 큰 문서/비밀/개인데이터 금지. 링크/요약/발췌.
   - 공용 저장소에 개인 오버라이드(CLAUDE.local 등)는 커밋하지 않는다.

## 3. 공식 문서 근거

- Claude Code: CLAUDE.md/AGENTS.md, auto memory, `.claude/rules/`, skills/agents; CLAUDE.md 세션마다 로드/200줄 이하 목표; `/context all`, `/doctor prompt-audit`; best practices의 deterministic vs non-deterministic; hooks/deny/CI for exceptions.
  - https://code.claude.com/docs/en/memory
  - https://code.claude.com/docs/en/best-practices
- ChatGPT: Custom instructions 1,500자(Free/Go)/5,000자(그 외); 프로젝트 지침이 전역 지침을 덮어씀; Projects는 default/project-only memory 선택 가능, shared projects는 project-only; Memory는 대화/저장 메모리/지시/파일/연결 앱에서 관련 정보를 참조. GitHub 앱은 읽기 전용, 생성/편집/푸시는 별도 실행기(Codex 등)/외부 자동화. 현재 기본 경로는 Codex 미사용. Codex CLI worktrees는 실험/버전 확인.
  - https://help.openai.com/en/articles/8096356-custom-instructions
  - https://help.openai.com/en/articles/8590148-memory-and-projects
  - https://help.openai.com/en/articles/10169521-projects-in-chatgpt
  - https://help.openai.com/en/articles/11145903-connecting-github-to-chatgpt
  - https://help.openai.com/en/articles/11369540-using-codex-with-your-chatgpt-plan
- Codex/CLI worktrees: release notes 2026-09-09: Codex CLI 0.154.0 experimental worktrees; local execution/조합 제한 확인.
  - https://help.openai.com/en/articles/10128477-chatgpt-enterprise-and-edu-release-notes

## 4. 공통 vs 모델별

| 구분 | 여기/룰 파일에 둘 것 | 모델 설정/어댑터에 둘 것 |
|---|---|---|
| 규칙/워크플로 | 공통 원칙, 검증/검수 시점, PR 소유, 배포/링크, 병렬 원칙 | - |
| 파일/로드 | “이 규칙이 필요하다”는 사실만 | 파일명/경로/자동 로드/우선순위/메모리 |
| 도구 | 검증 명령/완료 기준/중단 기준 | CLI 플래그/worktree 명령/플러그인/MCP/권한 |
| 모델/과금 | - | provider/model/reasoning/tool capability/속도/한도 |

- 모델별 상세: [[AI 설정 인덱스]], [[CLAUDE-문서-후보]], [[ChatGPT 작동 방식·사용·확장 정리]], [[하네스와-워크트리-지원-매트릭스]]. 명령/플래그는 매트릭스/실행 스크립트에 두고, 룰 파일은 결정/확인/중단/책임/검증 기준만 둔다.
- [[모델 중립 개발 루프-개념도]] — 개념도/룰 vs 어댑터/매트릭스/Git·GitHub 규칙
- [[규칙-파일-명령-사용법-분리]] — 사용자 교훈
- 공통 파일: `AGENTS.md`는 여러 AI가 지원하는 출발점일 뿐, 만능이 아니다. Copilot 전체 Chat은 별도 파일, Claude는 `.claude/rules/`, Windsurf/Cline은 규칙 디렉터리 등 예외가 있다.

## 5. Hermes 관련

- Hermes를 쓰지 않아도 이 규칙 파일은 Markdown/AGENTS.md 형태로 사용할 수 있다.
- Hermes를 쓰면 프로필의 모델/provider/tooling 설정만 바꾸고, 규칙 원문은 공통 노트를 참조하게 한다.
- 3-pass는 Hermes 전용. 공통 규칙/다른 AI에는 적용하지 않는다.

## 6. 검증/미검증

- 공식 문서 접근 2026-12-20. 문서 기준.
- 실제 로드/도구 접근/권한/워크트리 동작은 새 세션/CLI/플랜/지역에서 확인.
- 모델/버전 업그레이드 시 `/doctor prompt-audit` 또는 동등 도구로 지시문/도구/플래그 감사.

## 관련

- [[AI 설정 인덱스]] — AI별 첫 읽기/어댑터/설정 축적
- [[에이전트 위임과 검증]] — 위임/검증/QA 시점/컨텍스트 핸드오프
- [[코딩 규칙]] — 언어/빌드/테스트/린트/포맷 세부
- [[하네스와-워크트리-지원-매트릭스]] — 도구별 worktree/기본값/실험 상태
- [[AI-지시-샘플]] — AI별 샘플/어댑터/파일 지도
- [[Claude]] — Claude Code/CLAUDE.md 운영 노트
- [[ChatGPT 작동 방식·사용·확장 정리]] — ChatGPT 제품/표면/도구/확장 정리