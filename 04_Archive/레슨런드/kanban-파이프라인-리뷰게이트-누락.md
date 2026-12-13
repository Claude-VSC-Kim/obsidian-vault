---
created: 2026-11-26
tags: [lesson, kanban, review-gate]
status: 승인
security: 일반
status_updated: 2026-12-07
---

# Kanban 파이프라인 리뷰 게이트 누락

- 상위 카테고리: [[레슨런드]]
- 관련 노트: [[software-factory 파이프라인 설정]], [[QA 시각 검증 누락]], [[대시보드-9119-안열림-인증게이트]]

## 증상
software-factory 보드에서 pm → designer → architect → dev → qa 파이프라인을 만들 때, 각 단계 완료 후 개발자님이 확인·승인하는 리뷰 게이트 없이 다음 단계로 자동 진행되었다. 중간에 의견도 못 내고 최종 결과물만 보고 판단해야 하는 구조가 되었다.

## 원인
1. `kanban_create` 시 `completion_contract`이나 review 라우팅 옵션을 설정하지 않음
2. 각 작업 카드의 body에 "완료 후 review 상태로 라우팅" 지시가 없음
3. kanban_link로 의존 관계만 연결하고 승인 게이트는 별도로 구성하지 않음

## 규칙
- 다단계 SDLC 파이프라인을 만들 때, 각 단계 완료 후 **개발자님 리뷰 게이트**를 기본으로 넣는다.
- 구현 방법: 각 작업의 body에 "작업 완료 후 `kanban_request_review`로 리뷰 게이트에 넘기라"고 명시하거나, orchestrator가 완료 알림을 받아 review 상태로 라우팅한다.
- 문서 기반 산출물(PRD, UI/UX, 아키텍처)은 특히 중간 확인이 필수다.
- 사용자가 별도 지시 없어도 리뷰 게이트를 제안하거나 기본 적용 여부를 확인한다.
