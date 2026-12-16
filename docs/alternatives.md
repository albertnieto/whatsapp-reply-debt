# Alternatives considered

## wacli / whatsapp-mcp (unofficial linked device)

Tools like [wacli](https://github.com/openclaw/wacli) and the various
`whatsapp-mcp` servers pair as an extra linked device (QR code, like WhatsApp
Web) using the unofficial WhatsApp Web protocol. They can search, read and
**send**, and whatsapp-mcp registers as an MCP server in Codex and Claude Code
(`codex mcp add …` / `claude mcp add …`).

Update: wacli is now wired up as the **opt-in Raspberry Pi backend** (see
[raspberry-pi.md](raspberry-pi.md)), because a Pi has no WhatsApp Desktop for
wacrawl to read and an always-on node is exactly what a linked device is good
at. It is queried read-only (`--read-only`) and pairing is a manual step. On
macOS it stays rejected, for these reasons:

- **Account risk.** WhatsApp's terms prohibit unofficial clients, and accounts
  linked to them can be temporarily or permanently banned. Read-only use is
  lower risk than automated sending, but it is not zero, and it is your real
  number at stake.
- **Prompt-injection surface.** An agent that reads private messages *and* can
  send is the classic lethal trifecta: a crafted message could try to make it
  exfiltrate data or write to someone. Read-only removes the sharpest edge.
- **Platform fit.** wacli's official macOS binaries require macOS 15 or newer,
  which excludes older Macs that this repo still supports (macOS 13+).
- **More moving parts.** A bridge process, a session to keep alive, and an MCP
  registration per agent — for a job a CLI already does.

whatsapp-mcp remains deliberately not wired up anywhere: an MCP server that
can send, reachable by any agent session, is a bigger surface than a CLI the
contract restricts to `--read-only` queries. If you ever need sending, add it
knowingly, with manual confirmation for every send.

## Official WhatsApp Business Platform API

Meta's official API is for business numbers: templates, per-message pricing,
no access to your personal chats or groups. It cannot answer "who haven't I
replied to?" on a personal account.

## WhatsApp Web scraping

Driving WhatsApp Web in an automated browser is fragile, still unofficial, and
reads far more than necessary. The local database is simpler and quieter.
