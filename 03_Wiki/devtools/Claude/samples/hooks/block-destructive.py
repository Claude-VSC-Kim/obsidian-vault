#!/usr/bin/env python3
"""PreToolUse 훅: 시크릿/보호 경로와 파괴적 명령을 차단한다."""

import json
import re
import subprocess
import sys


def deny(reason):
    print(json.dumps({
        "hookSpecificOutput": {
            "hookEventName": "PreToolUse",
            "permissionDecision": "deny",
            "permissionDecisionReason": reason,
        }
    }, ensure_ascii=False))
    sys.exit(0)


def is_secret_path(path):
    if not path:
        return False
    normalized = path.replace("\\", "/")
    base = normalized.rsplit("/", 1)[-1]

    if base in {".env", ".env.local", ".env.production"}:
        return True
    if re.search(r"(^|/)\.env(\.|$)", normalized) and not re.search(r"\.(example|sample|template)$", normalized):
        return True
    if re.search(r"(^|/)credentials/", normalized):
        return True
    if base.startswith("id_rsa") and not base.endswith(".pub"):
        return True
    if re.search(r"\.(pem|p12|pfx)$", normalized, re.I):
        return True
    return False


def git_output(args):
    try:
        return subprocess.check_output(["git", *args], text=True, stderr=subprocess.DEVNULL)
    except (subprocess.CalledProcessError, FileNotFoundError):
        return ""


def main():
    try:
        data = json.load(sys.stdin)
    except json.JSONDecodeError:
        return 0

    tool = data.get("tool_name") or ""
    tool_input = data.get("tool_input") or {}
    command = tool_input.get("command") or ""
    file_path = tool_input.get("file_path") or ""

    if file_path and is_secret_path(file_path):
        deny(f"시크릿/키 파일은 수정하거나 새로 만들 수 없습니다: {file_path}")

    if tool == "Bash" and re.search(r"(^|[;&|]\s*)git\s+commit", command):
        for staged_file in git_output(["diff", "--cached", "--name-only"]).splitlines():
            if staged_file.strip() and is_secret_path(staged_file):
                deny(f"커밋에 시크릿/키 파일이 포함되어 있습니다: {staged_file}")

        diff = git_output(["diff", "--cached"])
        if re.search(
            r"AKIA[0-9A-Z]{16}|ghp_[A-Za-z0-9]{36}|sk_live_[0-9A-Za-z]{24,}|"
            r"BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY",
            diff,
        ):
            deny("커밋 내용에 시크릿 패턴이 포함되어 있습니다")

    if re.search(r"rm -rf|rm -fr|git reset --hard|git push --force|git push -f|DROP TABLE|TRUNCATE TABLE", command):
        deny("복구 불가능한 파괴적 명령은 훅이 차단했습니다")

    if re.search(r"DELETE\s+FROM", command, re.I) and not re.search(r"WHERE", command, re.I):
        deny("WHERE 없는 DELETE는 훅이 차단했습니다")

    return 0


if __name__ == "__main__":
    sys.exit(main())