#!/usr/bin/env bash
# One-time setup for the Raspberry Pi / Linux backend: install wacli and
# verify it. Pairing (wacli auth) is deliberately NOT run here: linking a
# device to your WhatsApp account is a step you take yourself, after reading
# docs/raspberry-pi.md (unofficial client, ban risk, store on the Pi).
set -euo pipefail

if [[ "$(uname -s)" != "Linux" ]]; then
  echo "This script is for Linux (Raspberry Pi). On macOS use: bash scripts/setup.sh" >&2
  exit 1
fi

arch="$(uname -m)"
case "$arch" in
  aarch64|arm64|x86_64) ;;
  *)
    echo "Unsupported architecture: $arch (need a 64-bit OS; aarch64 on a Pi)." >&2
    exit 1
    ;;
esac

if command -v wacli >/dev/null 2>&1; then
  echo "wacli already installed: $(command -v wacli)"
elif command -v brew >/dev/null 2>&1; then
  echo "Installing wacli with Homebrew..."
  brew install openclaw/tap/wacli
else
  cat >&2 <<'EOF'
wacli not found and Homebrew is not available. Install it one of these ways:

  1. Prebuilt archive (recommended on a Pi): download the Linux ARM64
     archive from https://github.com/openclaw/wacli/releases and put the
     wacli binary on your PATH, e.g. ~/.local/bin/wacli
  2. Source build (needs Go 1.27+ and a C compiler):
       CGO_ENABLED=1 go install -tags sqlite_fts5 github.com/openclaw/wacli/cmd/wacli@latest

Then re-run: bash scripts/setup-pi.sh
EOF
  exit 1
fi

echo
wacli --version || true
echo
echo "Checking wacli state (doctor)..."
wacli doctor || true

cat <<'EOF'

Next steps (yours to run, see docs/raspberry-pi.md for the trade-offs):

  1. Pair as a linked device:        wacli auth
  2. Keep syncing 24/7:
       mkdir -p ~/.config/systemd/user
       cp systemd/whatsapp-reply-debt-sync.service ~/.config/systemd/user/
       systemctl --user daemon-reload
       systemctl --user enable --now whatsapp-reply-debt-sync.service
       loginctl enable-linger "$USER"
  3. Select this backend: copy config.example.toml to config.local.toml
     and set backend = "wacli".
  4. Verify: bash scripts/check.sh && bash scripts/pending.sh
EOF
