---
name: example-procedure
description: [특정 트리거] 시 [결과]. [핵심 검사] 실행.
---

# [SAMPLE] 예시 절차

1. 전제 조건: <...>. 미충족 시 중단/확인.
2. 실행: `<command>`.
3. 검증: `<pass/fail command>`.
4. 실패 시: <오류 읽고, 최소 변경 후 재실행>.
5. 보고: 변경 파일/실행 검사/남은 위험.

<out of scope> 사용 안 함.

부작용 있으면 `disable-model-invocation: true` 추가; `/example-procedure`로 사람이 실행.
