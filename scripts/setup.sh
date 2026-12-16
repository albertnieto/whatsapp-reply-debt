#!/usr/bin/env bash
# One-time setup: install wacrawl, verify WhatsApp Desktop data, first sync.
set -euo pipefail

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "This script is the macOS backend (WhatsApp Desktop). On Linux/Raspberry Pi use: bash scripts/setup-pi.sh" >&2
  exit 1
fi

macos_major="$(sw_vers -productVersion | cut -d. -f1)"
if [[ "$macos_major" -lt 13 ]]; then
  echo "wacrawl needs macOS 13 or newer; you have $(sw_vers -productVersion)." >&2
  exit 1
fi

if ! command -v brew >/dev/null 2>&1; then
  echo "Homebrew is required: https://brew.sh" >&2
  exit 1
fi

if ! command -v wacrawl >/dev/null 2>&1; then
  echo "Installing wacrawl..."
  brew install openclaw/tap/wacrawl
else
  echo "wacrawl already installed: $(command -v wacrawl)"
fi

echo
echo "Checking WhatsApp Desktop data (wacrawl doctor)..."
echo "If macOS asks for access to other apps' data, allow it for this terminal."
wacrawl doctor

echo
echo "First sync..."
wacrawl sync

echo
echo "Unread chats right now:"
wacrawl unread --limit 20 || true

echo
echo "Done. Open this repo with Codex or Claude Code and ask:"
echo "  ¿A quién no he respondido en WhatsApp?"
