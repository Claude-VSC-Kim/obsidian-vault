---
created: 2026-12-22
tags: [hermes, wsl2, python, uv, native-install]
status: 신규
security: 일반
status_updated: 2026-12-22
---

# Python 3.14 rc1 네이티브 설치 실패

- 상위 카테고리: [[레슨런드]]
- 관련: [[Docker-제거-검토]]

## 증상

- WSL에 uv로 Python 3.14를 설치했더니 `3.14.0rc1`만 제공됨. `hermes doctor`가 pydantic 타입 평가 중 `TypeError: _eval_type() got an unexpected keyword argument 'prefer_fwd_module'`로 종료.
- 컨테이너의 Hermes는 Python 3.14.9/SQLite 3.53.1에서 정상.

## 원인

- uv 인덱스에 3.14.9가 없고 rc1만 있음. pydantic 2.14.1은 3.14.9의 `typing` 수정을 기대.
- 컨테이너 `/opt/hermes/tools/python-3.14.9+20261021-linux-x64`는 standalone 3.14.9로 WSL에서 실행 가능.

## 규칙

- Hermes 네이티브 설치는 컨테이너의 standalone Python 3.14.9를 복사해 쓰고, uv에 그 인터프리터를 명시한다: `uv sync --python /path/to/python3.14`.
- uv가 3.14.9를 못 찾으면 rc1로 진행하지 말고 컨테이너/공식 빌드에서 3.14.9를 확보한다.
- 설치 후 `hermes doctor`의 Python/SQLite/Required Packages 통과를 게이트로 둔다.