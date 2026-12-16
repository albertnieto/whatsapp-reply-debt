#!/usr/bin/env bash
# Quick health check: source, archive status, unread count.
set -euo pipefail

if ! command -v wacrawl >/dev/null 2>&1; then
  echo "wacrawl not found. Run: bash scripts/setup.sh" >&2
  exit 1
fi

wacrawl doctor
echo
wacrawl status
echo
wacrawl unread --limit 20
