# [템플릿] AGENTS.md — QA/디버깅 도구 섹션

> 적용: `AI-지시-샘플/files/AGENTS.md`의 `## 경계` 위에 붙여넣기.
> `files/AGENTS.md`는 보호된 지시문 파일이라 이 세션에서 직접 쓰기가 차단됐다. 사용자/승인 후 반영하거나 사람이 직접 편집한다.
> 샘플 기준선이며 실제 프로젝트 로드/적용은 미검증.

## QA/디버깅 도구
- 디버깅/QA 자동화는 웹은 Playwright CLI+스킬(Test Agents), 앱은 Maestro를 기본으로 쓴다.
- MCP/브라우저 자동화는 탐색/실패 분석에만 쓰고, 스위트 일괄 실행은 CLI로 한다. MCP를 전체 스위트 실행 용도로 쓰지 않는다.
- iOS/맥 장비가 없으면 iOS 실기기/시뮬레이터는 범위에서 제외하고, QA 리포트에 미테스트/제외로 남긴다. Android는 에뮬레이터를 기본으로 하고 필요 시 실기기(USB 디버깅/ADB)를 쓴다.
- Playwright WebKit은 실제 Safari가 아니다. iOS Safari 커버라고 쓰지 않는다.
- QA 리포트는 프로젝트 md로 남기고 REQ/TC별 PASS/FAIL/SKIP/UNTESTED/BLOCKED와 실패 아티팩트 경로를 기록한다.
