# Raspberry Pi backend (always-on, wacli)

The macOS backend reads WhatsApp Desktop's database with wacrawl. A Raspberry
Pi has no WhatsApp Desktop, so the Pi backend uses
[wacli](https://github.com/openclaw/wacli) instead: it pairs as a linked
device (QR code, like WhatsApp Web), syncs continuously into a local SQLite
store, and this repo only ever queries it in read-only mode.

## Read this first: the trade-off

- **Unofficial client.** wacli speaks the WhatsApp Web protocol via whatsmeow.
  WhatsApp's terms prohibit unofficial clients and accounts linked to them can
  be temporarily or permanently banned. Read-only sync is lower risk than
  automated sending, but it is not zero, and it is your real number.
- **Your messages live on the Pi.** The wacli store
  (`~/.local/state/wacli` on Linux) holds your session keys and message
  history in plain text. Anyone with the SD card or SSH access has your
  WhatsApp. Use a dedicated user, key-only SSH, and consider an encrypted
  disk. Never commit or back up the store anywhere untrusted.
- **Read-only is enforced here, not by wacli.** wacli can send. This repo
  always calls it with `--read-only` (or `WACLI_READONLY=1`) and the agent
  contract in `AGENTS.md` forbids sending, marking read, archiving or any
  other state change. If that is not a strong enough guarantee for you, stay
  on the macOS/wacrawl backend, which cannot send at all.

What you get in return: the Pi syncs 24/7 with your Mac off, so an agent that
can reach the Pi (for example over Tailscale + SSH) can answer "who haven't I
replied to?" at any time, with data that is never stale.

## Requirements

- Raspberry Pi with a 64-bit OS (Pi 3/4/5; check `uname -m` prints `aarch64`).
  wacli itself is light; Claude Code on the Pi additionally wants 4 GB+ RAM.
- Tailscale (recommended) if an agent on another machine will query the Pi.
  Do not expose SSH to the internet for this.

## Setup (once, on the Pi)

```bash
git clone https://github.com/albertnieto/whatsapp-reply-debt.git
cd whatsapp-reply-debt
bash scripts/setup-pi.sh
```

`setup-pi.sh` installs wacli (Homebrew on Linux if present, otherwise it
points you at the prebuilt Linux ARM64 archive from wacli's GitHub releases,
or a source build with Go 1.27+), checks the install, and stops before
pairing. Pairing links a device to your WhatsApp account, so you run it
yourself:

```bash
wacli auth        # scan the QR from WhatsApp → Linked devices
```

Then keep it syncing with the bundled systemd user service:

```bash
mkdir -p ~/.config/systemd/user
cp systemd/whatsapp-reply-debt-sync.service ~/.config/systemd/user/
systemctl --user daemon-reload
systemctl --user enable --now whatsapp-reply-debt-sync.service
loginctl enable-linger "$USER"   # keep syncing while logged out
```

Set the backend in your local config so scripts and agents pick wacli:

```bash
cp config.example.toml config.local.toml   # gitignored
# edit: backend = "wacli"
```

Check health any time with `bash scripts/check.sh`, and get the raw
candidate data with `bash scripts/pending.sh`. Both use `--read-only`.

## Letting an agent query the Pi

The agent does not need to run on the Pi. Anything that can SSH in can run
the read-only queries, for example:

```bash
ssh pi 'cd ~/whatsapp-reply-debt && bash scripts/pending.sh'
```

Keep that SSH access narrow: a dedicated unprivileged user, key-only login,
Tailscale ACLs that only allow the agent's machine to reach the Pi's SSH
port, and no sudo for the querying user. The sync service and the store stay
owned by the account that paired WhatsApp.

## Unpairing

Remove the device from WhatsApp → Linked devices on your phone, stop the
service (`systemctl --user disable --now whatsapp-reply-debt-sync.service`),
and delete the store (`rm -rf ~/.local/state/wacli`) to erase the local
archive and session keys.
