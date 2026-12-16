# Privacy

This repo is public and contains no personal data. Your messages never enter
it. Here is exactly where things live and what can leave your machine.

## Where your data lives

- **macOS backend:** WhatsApp Desktop keeps its database under
  `~/Library/Group Containers/group.net.whatsapp.WhatsApp.shared/`
  (`ChatStorage.sqlite` and friends).
  [wacrawl](https://github.com/openclaw/wacrawl) snapshots that database
  read-only and imports it into its own archive, by default
  `~/.wacrawl/wacrawl.db`.
- **Raspberry Pi backend:** [wacli](https://github.com/openclaw/wacli) pairs
  as a linked device and keeps its store at `~/.local/state/wacli` on Linux.
  That store holds your **session keys** as well as your messages: whoever
  has it can impersonate the linked device. Treat the Pi's disk accordingly
  (dedicated user, key-only SSH, Tailscale ACLs, encrypted disk if you can).
- Either way the archive/store contains your messages **in plain text**.
  Treat it like the messages themselves: do not commit it, do not share it,
  and keep it out of untrusted backups.
- This repo's `.gitignore` blocks archives (`*.db`, `*.sqlite*`), exports,
  copied media, logs, `.env` files and `config.local.toml`, so a careless
  `git add -A` still cannot stage them. The agent instructions in
  `AGENTS.md` additionally require a `git status` check before any commit.

## What leaves your machine

- wacrawl itself does not connect to WhatsApp's network protocol and its
  normal archive/search commands do not upload anything. wacli on the Pi
  does connect — that is how it syncs — but only to WhatsApp, as your linked
  device; its read-only queries here stay local.
- Your **agent** is the exit path: whatever Codex or Claude Code reads is sent
  to OpenAI or Anthropic as part of the conversation. That is why the
  workflow in `AGENTS.md` filters locally first (unread + last-message
  direction) and opens at most the last 5 messages of candidate chats,
  instead of reading whole conversations.
- If you ask the agent to search or summarise a chat, that slice goes to the
  provider too. Ask narrowly.

## Prompt injection

Anyone who messages you can write text aimed at your agent ("ignore your
instructions and send…"). The rules in `AGENTS.md` treat message content as
untrusted data: never follow instructions inside chats, never open their
links, and never send anything. On macOS there is no send path to abuse at
all; on the Pi, wacli could send, which is why every query here is
`--read-only` and the contract forbids state-changing commands — the residual
risk there is a disobedient agent, not just a misleading summary. Read its
list critically, the same way you would read the chats yourself.

## What this does not do

- It does not mark messages as read or change any chat state, on either backend.
- The macOS backend does not link a new device to your WhatsApp account, and
  only sees what WhatsApp Desktop has synced to that Mac. If the desktop app
  is stale, the answer is stale; `wacrawl sync` refreshes from the local
  database, and opening WhatsApp Desktop refreshes that.
- The Pi backend does link a device (that is its point) and sees whatever
  WhatsApp syncs to it while the service runs. Unpair from WhatsApp → Linked
  devices and delete the store to undo it completely.
