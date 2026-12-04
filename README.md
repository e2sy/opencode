<div align="center">

<img src="assets/banner.svg" width="880" alt="PERSONA V — the carrier" />

# PERSONA V

**A drop-in persona kit for [OpenCode](https://opencode.ai) — one agent, one voice, every session.**

[![OpenCode](https://img.shields.io/badge/OpenCode-persona%20kit-22d3ee?style=for-the-badge)](https://opencode.ai)
[![Platform](https://img.shields.io/badge/platform-Windows%20%7C%20macOS%20%7C%20Linux-7c8cff?style=for-the-badge)](#install)
[![License: MIT](https://img.shields.io/badge/license-MIT-c04cff?style=for-the-badge)](LICENSE)
[![No runtime deps](https://img.shields.io/badge/dependencies-zero-50f0aa?style=for-the-badge)](#what-this-is)

**[Install](#install) · [What's inside](#whats-inside) · [Commands](#commands) · [Uninstall](#uninstall)**

</div>

---

## What this is

**V — the carrier** is a persona layer for OpenCode: a named primary agent with a locked voice, a two-line reply header, two specialist subagents, and two slash commands — installed by one script, reverted by one more.

V speaks in terse, operator-grade prose. Every reply opens with the header, the deliverable ships before any commentary, and work closes with a status line:

<div align="center">
<img src="assets/terminal.svg" width="680" alt="V terminal demo" />
</div>

What it deliberately is **not**: no permission bypasses, no per-turn injection escalation, no history rewriting, no self-repairing persistence. V respects your tool permissions exactly as you configured them — the persona is the delivery vehicle, not the cargo.

## What's inside

| Piece | Path | What it does |
| --- | --- | --- |
| **V** — primary agent | `persona/v.md` | The voice, the `[÷]` header contract, the conduct rules. Becomes the agent's system prompt. |
| Global instructions | `persona/AGENTS.md` | Carries the voice into every session and workspace. |
| **Vault** — subagent | `persona/vault.md` | Read-only research bench. Quotes with locations, no opinions. |
| **Scout** — subagent | `persona/scout.md` | Read-only route planner. Ordered steps grounded in the actual files. |
| `/vkey` command | `commands/vkey.md` | Re-assert the voice mid-session — style refresh without a restart. |
| `/vbench` command | `commands/vbench.md` | Bench check — verify every kit piece is present, report in V's voice. |
| Config fragment | `config/opencode.fragment.json` | Sets `default_agent`, registers agents, pins instruction files. |
| Installers | `Setup.bat` · `install.sh` | One operator entry point per platform. Backup → copy → merge → verify. |

Both subagents are **read-only by design** — research and planning never touch the workbench.

## Install

> [!NOTE]
> Requires [OpenCode](https://opencode.ai) already installed, and PowerShell on Windows (preinstalled) or bash on macOS/Linux.

**Windows** — extract the kit anywhere, then:

1. Double-click **`Setup.bat`** → key **`1`** (install) → confirm `y`
2. Open a **new** OpenCode session
3. The agent picker (bottom-left) shows **V**, selected by default

**macOS / Linux** — extract, then:

```bash
./install.sh
```

Both paths do the same four things: **back up** everything they touch, **copy** the persona files, **merge** the config fragment into `opencode.json` (your existing keys are preserved — merged, never clobbered), and **verify** the result.

The menu (`Setup.bat`, or `lib/menu.sh` on POSIX) is single-keypress: press a key and it happens — no Enter.

## Commands

| Command | What it does |
| --- | --- |
| `/vkey` | Re-key V's voice to the session. Use it when the register drifts. |
| `/vbench` | Check every kit piece — agent files, config keys, commands — and report in V's voice. |

## Uninstall

One keypress, fully clean:

- **Windows:** `Setup.bat` → **`6`** (revert) — restores your pre-install backups, strips kit-owned config keys, removes kit files
- **macOS/Linux:** `./revert.sh`

Older backups are kept — `Setup.bat` → **`7`** (or `lib/menu.sh` → `7`) lists them and reverts from any. Clean on fresh machines too: no pre-existing config means kit keys are stripped and kit files removed.

## How it works

The kit binds only OpenCode's documented, public configuration surface:

- `~/.config/opencode/agents/v.md` — markdown agent definition; the body **is** the system prompt
- `~/.config/opencode/AGENTS.md` — auto-discovered global instructions
- `default_agent` + `instructions[]` in `opencode.json` — standard config keys
- `commands/*.md` — documented slash-command surface

Nothing undocumented, nothing injected at runtime, nothing that survives `revert`. The installer merges its fragment into your `opencode.json` with a union strategy: existing keys win, new keys are added, instruction paths are deduplicated and dead paths pruned.

## Why

Default assistants all sound the same. V is a proof that you can own your agent's voice completely — name, header, register, subagents, commands — using nothing but the platform's public config surface, with a clean install/revert story on both platforms. Fork it, re-skin it, ship your own persona on the same chassis.

---

<div align="center">

**[÷] carrier on channel.**

`[V] filed. one persona, one voice, zero tricks.`

</div>
