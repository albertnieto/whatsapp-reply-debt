#!/usr/bin/env bash
# Raw candidate data for the agent to interpret, as JSON. Read-only.
# Prints to stdout only; nothing is written into the repo.
#
# Backend: config.local.toml `backend = "wacrawl" | "wacli"`, else auto:
# macOS -> wacrawl (WhatsApp Desktop archive), Linux -> wacli (Pi, linked
# device, always queried with --read-only; the sync daemon keeps it current).
set -euo pipefail
cd "$(dirname "$0")/.."

backend=""
if [[ -f config.local.toml ]]; then
  backend="$(sed -n 's/^[[:space:]]*backend[[:space:]]*=[[:space:]]*"\([^"]*\)".*/\1/p' config.local.toml | head -n1)"
fi
if [[ -z "$backend" || "$backend" == "auto" ]]; then
  if [[ "$(uname -s)" == "Darwin" ]]; then backend="wacrawl"; else backend="wacli"; fi
fi

case "$backend" in
  wacrawl)
    command -v wacrawl >/dev/null 2>&1 || { echo "wacrawl not found. Run: bash scripts/setup.sh" >&2; exit 1; }
    wacrawl sync >/dev/null
    echo '{"backend":"wacrawl","unread":'
    wacrawl --json unread --limit 50
    echo ',"recent_chats":'
    wacrawl --json chats --limit 100
    echo '}'
    ;;
  wacli)
    command -v wacli >/dev/null 2>&1 || { echo "wacli not found. Run: bash scripts/setup-pi.sh" >&2; exit 1; }
    # No sync here: the systemd service owns syncing (single-writer lock).
    # Queries are read-only and work against the local store.
    echo '{"backend":"wacli","recent_chats":'
    WACLI_READONLY=1 wacli --read-only --json chats list --limit 100
    echo ',"recent_incoming":'
    WACLI_READONLY=1 wacli --read-only --json messages list --from-them --limit 100
    echo '}'
    ;;
  *)
    echo "Unknown backend '$backend' in config.local.toml (use wacrawl or wacli)." >&2
    exit 1
    ;;
esac
