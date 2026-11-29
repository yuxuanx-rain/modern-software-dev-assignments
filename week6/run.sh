#!/usr/bin/env bash
# Launch one Codex session through the course-configured gateway.
set -euo pipefail

TASK_FILE="${1:?usage: ./run.sh <task-file>}"
cd "$(dirname "$0")"

exec codex exec --model gpt-6.1-terra \
  --dangerously-bypass-approvals-and-sandbox --skip-git-repo-check \
  --json "$(cat "$TASK_FILE")"
