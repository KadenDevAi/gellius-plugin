# Gellius for Claude

Let Claude search and read what you saved in [Gellius](https://gellius.app), the private
save-and-find app for your Mac: web pages, PDFs, documents, screenshots, photos, voice
recordings and copied text. Ask "what was that article about sleep and memory I saved?" and
Claude finds it in your library and tells you which save it came from.

This plugin works in **Claude Code** and in **Cowork** on your Mac. In ordinary Claude chat on the
desktop app, install [Gellius.mcpb](https://github.com/KadenDevAi/gellius-releases/releases/latest/download/Gellius.mcpb)
instead.

## What you need

- A Mac with Apple silicon and macOS 14 or later.
- [Gellius](https://gellius.app) 0.2.6 or later, free, in Applications. Open it.
- In Gellius, **Settings ▸ AI Apps ▸ Let AI apps read my library** turned on. It's off until you
  turn it on.

If Gellius isn't in Applications or ~/Applications, set `GELLIUS_APP` to the full path of
Gellius.app.

## Install

In Claude Code:

```
/plugin install gellius --marketplace KadenDevAi/gellius-plugin
```

## What it does

The plugin starts Gellius's own program (`Gellius.app/Contents/MacOS/cortive-desktop --mcp`).
That program talks only to the Gellius app running on your Mac, over a private socket that only
your account can use. It opens no network port and connects to no server. The plugin holds no
copy of Gellius: just a short launcher script, readable in [`scripts/gellius-mcp.sh`](scripts/gellius-mcp.sh),
and a skill that tells Claude when to search.

Three tools, all read-only:

| Tool | What it does |
| --- | --- |
| `gellius_search` | Find saves by meaning or by words, with optional kind, date and group filters. |
| `gellius_get` | Read one save in full. |
| `gellius_collections` | See what's in your library: what you saved, when, and in which collections. |

Gellius finds what you saved; it doesn't write anything for you, and Claude can't change or
delete your saves.

## Privacy

- Collections, sites and kinds you keep out in **Settings ▸ AI Apps** never reach Claude, not
  even their titles.
- Passwords, keys and card numbers are masked before Claude sees a save.
- **Settings ▸ What AI Apps Read** shows the saves AI apps read most recently. The record stays on your Mac for 90 days.
- What Claude reads goes to Claude and Anthropic like anything else in your conversation, so
  turn AI apps on only if you're happy with that.

Gellius's full privacy policy, listing every connection it makes, is
[PRIVACY.md](https://github.com/KadenDevAi/gellius-releases/blob/main/PRIVACY.md).

## Help

If Claude says Gellius isn't ready, it tells you why: Gellius isn't installed, is too old, isn't
open, or AI apps are turned off in its Settings. Report anything else in
[Issues](https://github.com/KadenDevAi/gellius-releases/issues) or to support@gellius.app.

The files in this repository are MIT licensed. Gellius itself is a separate, free app with its own
[terms](https://gellius.app/terms).
