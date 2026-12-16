#!/usr/bin/env bash
# Quick health check for the configured backend. Read-only.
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
    wacrawl doctor
    echo
    wacrawl status
    echo
    wacrawl unread --limit 20
    ;;
  wacli)
    command -v wacli >/dev/null 2>&1 || { echo "wacli not found. Run: bash scripts/setup-pi.sh" >&2; exit 1; }
    wacli doctor
    echo
    wacli auth status || true
    echo
    echo "Sync service (if installed):"
    systemctl --user status whatsapp-reply-debt-sync.service --no-pager 2>/dev/null | head -n 5 || echo "  not running under systemd --user"
    ;;
  *)
    echo "Unknown backend '$backend' in config.local.toml (use wacrawl or wacli)." >&2
    exit 1
    ;;
esac
