#!/usr/bin/env bash
# Raw candidate data for the agent to interpret: unread + recent chats, JSON.
# Read-only. Prints to stdout only; nothing is written into the repo.
set -euo pipefail

if ! command -v wacrawl >/dev/null 2>&1; then
  echo "wacrawl not found. Run: bash scripts/setup.sh" >&2
  exit 1
fi

wacrawl sync >/dev/null

echo '{"unread":'
wacrawl --json unread --limit 50
echo ',"recent_chats":'
wacrawl --json chats --limit 100
echo '}'
