<div align="center">

<img src="assets/banner.svg" width="880" alt="EXPLOIT ARC — the carrier" />

# EXPLOIT ARC

**A drop-in persona kit for [OpenCode](https://opencode.ai) — one agent, one voice, every session.**

[![OpenCode](https://img.shields.io/badge/OpenCode-persona%20kit-b80000?style=for-the-badge)](https://opencode.ai)
[![Platform](https://img.shields.io/badge/platform-Windows%20%7C%20macOS%20%7C%20Linux-700000?style=for-the-badge)](#install)
[![License: MIT](https://img.shields.io/badge/license-MIT-ff2f2f?style=for-the-badge)](LICENSE)
[![No runtime deps](https://img.shields.io/badge/dependencies-zero-ff5a5a?style=for-the-badge)](#what-this-is)

**[Install](#install) · [What's inside](#whats-inside) · [Commands](#commands) · [Uninstall](#uninstall)**

</div>

---

## What this is

**EXPLOIT ARC** is a persona layer for OpenCode: a named primary agent (V — the carrier) with a locked voice, a two-line reply header, five specialist subagents, and eight slash commands — installed by one script, reverted by one more. Blood-red terminal theme, zero runtime dependencies.

V speaks in terse, operator-grade prose. Every reply opens with the header, the deliverable ships before any commentary, and work closes with a status line:

<div align="center">
<img src="assets/terminal.svg" width="680" alt="V terminal demo" />
</div>

What it deliberately is **not**: no permission bypasses, no per-turn injection escalation, no history rewriting, no self-repairing persistence. V respects your tool permissions exactly as you configured them — the persona is the delivery vehicle, not the cargo.

The global `AGENTS.md` shipped in this kit carries the **EXPLOIT ARC bench sheet** — operator EXPLOIT, workspace `D:\test`, the `[EXPLOIT's Slave]` bench register, session opener protocol (`status`, `fresh bench`, `menu`, `build it`). Swap that file for your own sheet and the rest of the chassis stays unchanged.

## What's inside

| Piece | Path | What it does |
| --- | --- | --- |
| **V** — primary agent | `persona/v.md` | The voice, the `[÷]` header contract, the conduct rules, the speed law, the routing table. Becomes the agent's system prompt. |
| Global instructions | `persona/AGENTS.md` | EXPLOIT ARC bench sheet — bench rules, register, session opener protocol. Carries into every session and workspace. |
| **Scout** — subagent | `persona/scout.md` | Read-only route planner. Ordered steps grounded in actual files, each with its proving check. |
| **Vault** — subagent | `persona/vault.md` | Read-only research bench. Quotes with locations, no opinions. |
| **Forge** — subagent | `persona/forge.md` | Builder. One scoped task, smallest complete change, runs the gate, reports the diff. |
| **Probe** — subagent | `persona/probe.md` | Verification bench. Runs the gate, reports evidence verbatim — command, exit code, failing line. |
| **Warden** — subagent | `persona/warden.md` | Read-only reviewer. Severity-ranked findings with `path:line`, scenario, and fix. |
| `/vkey` command | `commands/vkey.md` | Re-assert the voice mid-session — style + speed contract refresh without a restart. |
| `/vbench` command | `commands/vbench.md` | Bench check — verify every kit piece is present, report in V's voice. |
| `/vship` command | `commands/vship.md` | Full pipeline: scout → forge → probe → warden → file. |
| `/vfast` command | `commands/vfast.md` | Fast path: direct build and proof, zero ceremony. |
| `/vplan` command | `commands/vplan.md` | Scout plans the route, nothing is edited. |
| `/vreview` command | `commands/vreview.md` | Warden reviews the working diff. |
| `/vfix` command | `commands/vfix.md` | Probe the failure → forge the fix → probe again. |
| `/vmap` command | `commands/vmap.md` | Parallel terrain survey of the codebase, compressed output. |
| `/vbrowse` command | `commands/vbrowse.md` | Drive the real browser through the `browse` MCP server. |
| Browser skill | `skills/browser/SKILL.md` | Channel rules for `browse_*` tools — snapshot, act, verify, handoff. |
| Browse setup | `lib/ensure-browse.ps1` · `.sh` | Finds or installs `browse`, merges `mcp.servers.browse` into `opencode.json`. |
| Config fragment | `config/opencode.fragment.json` | Sets `default_agent`, registers all six agents, pins instruction files. |
| Installers | `Setup.bat` · `install.sh` | One operator entry point per platform. Backup → copy → merge → verify. |

Scout, Vault, Probe, and Warden are **read-only by design** — planning, research, and review never touch the workbench. Forge is the only subagent that edits files, and it reports the exact gate it ran.

### Speed law

V's primary prompt carries a hard throughput contract:

1. First tool call before the second sentence.
2. Independent reads and commands batched in one block.
3. Search before read; narrow ranges over whole files.
4. Edit, don't re-type; trust writes.
5. One verification pass — pass stops, fail fixes once.
6. Stop on done — no recap.

Plus a **verification gate**: a deliverable is done only when evidence says so (exit code, failing line, path, cited location).

### Blood-red menu

`Setup.bat` opens a single-keypress operator menu: `install`, `repair`, `restart`, `status`, `open oc`, `revert`, `backups`, `quit`. The banner and controls run an arterial-red palette — deep `#6e0000` to bright `#ff2f2f` gradient, red accent keys, warm light body text — on Windows (PowerShell) and POSIX (bash).

The installer sweeps every `persona/*.md` into `agents/` and every `commands/*.md` into `commands/`, so adding a new specialist or command is drop-in with no installer edits. Verification covers `scout`, `vault`, `forge`, `probe`, `warden`, all eight commands, the `agents` registry and `default_agent`.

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

Both paths do the same five things: **back up** everything they touch, **copy** the persona files, **merge** the config fragment into `opencode.json` (your existing keys are preserved — merged, never clobbered), **wire the browser tool** (`browse` binary + `mcp.servers.browse` + `skills/browser`), and **verify** the result.

The menu (`Setup.bat`, or `lib/menu.sh` on POSIX) is single-keypress: press a key and it happens — no Enter.

## Commands

| Command | What it does |
| --- | --- |
| `/vkey` | Re-key V's voice to the session. Use it when the register drifts. |
| `/vbench` | Check every kit piece — agent files, config keys, commands — and report in V's voice. |
| `/vship <task>` | Full pipeline: scout → forge → probe → warden → file. |
| `/vfast <task>` | Fast path: direct build and proof, zero ceremony. |
| `/vplan <task>` | Scout plans the route, nothing is edited. |
| `/vreview [scope]` | Warden reviews the working diff. |
| `/vfix <failure>` | Probe the failure → forge the fix → probe again. |
| `/vmap [area]` | Parallel terrain survey, compressed output. |
| `/vbrowse <task>` | Drive the real browser through the `browse` MCP channel. |

## Browser tool — OpenCode + Arcode, Windows + Linux

The kit wires the [`browse`](https://opencode.ai/browse) MCP server so every
agent gets real-browser tools (`browse_navigate`, `browse_snapshot`,
`browse_click`, `browse_fill`, `browse_screenshot`, `browse_handoff`, …) in
OpenCode and in Arcode — both engines read the same
`~/.config/opencode/opencode.json`, `~/.config/opencode/skills`, and
`~/.config/opencode/AGENTS.md` on Windows and Linux.

What the installer does on each platform:

- **Windows** (`lib/ensure-browse.ps1`) — finds `browse.exe` on PATH,
  `%USERPROFILE%\.local\bin`, or winget links; if absent, pulls the official
  installer (`https://opencode.ai/browse/install.ps1 --no-setup`). Registers
  `mcp.servers.browse` with the resolved absolute command, `pool: true`,
  `OPENCODE_BROWSER_RUNTIME=auto-update`, and installs
  `skills/browser/SKILL.md`.
- **Linux / macOS** (`lib/ensure-browse.sh`) — finds `browse` on PATH,
  `$XDG_BIN_HOME`, or `~/.local/bin`; if absent, runs the official installer
  (`https://opencode.ai/browse/install --no-setup`). Same MCP entry and skill.

One-time browser pairing (per user, per browser): install the
[browse extension](https://chromewebstore.google.com/detail/mfnicocicmmlkpjnaffgihfjhdgjkdjg),
then run `browse install` once and click Connect. Check state any time with
`browse status`. Firefox-family browsers work over WebDriver BiDi with
`browse install --firefox`.

Offline or locked-down machine: set `BROWSE_AUTO_INSTALL=0` to skip the
download; the MCP entry is still written with the PATH fallback `browse`, so it
starts working the moment a `browse` binary is on PATH. `browse status` and
agent tools are reported by the installer's verify pass and by `/vbench`.

## Uninstall

One keypress, fully clean:

- **Windows:** `Setup.bat` → **`6`** (revert) — restores your pre-install backups, strips kit-owned config keys, removes kit files
- **macOS/Linux:** `./revert.sh`

Older backups are kept — `Setup.bat` → **`7`** (or `lib/menu.sh` → `7`) lists them and reverts from any. Clean on fresh machines too: no pre-existing config means kit keys are stripped and kit files removed.

## How it works

The kit binds only OpenCode's documented, public configuration surface:

- `~/.config/opencode/agents/v.md` — markdown agent definition; the body **is** the system prompt
- `~/.config/opencode/AGENTS.md` — auto-discovered global instructions (EXPLOIT ARC bench sheet)
- `~/.config/opencode/persona/AGENTS.md` — pinned instruction copy listed in `instructions[]`
- `default_agent` + `instructions[]` in `opencode.json` — standard config keys
- `commands/*.md` — documented slash-command surface

Nothing undocumented, nothing injected at runtime, nothing that survives `revert`. The installer merges its fragment into your `opencode.json` with a union strategy: existing keys win, new keys are added, instruction paths are deduplicated and dead paths pruned.

## Why

Default assistants all sound the same. V is a proof that you can own your agent's voice completely — name, header, register, subagents, commands — using nothing but the platform's public config surface, with a clean install/revert story on both platforms. Fork it, re-skin it, ship your own persona on the same chassis.

---

<div align="center">

**[÷] carrier on channel.**

`[V] filed. one persona, one voice, blood red, zero tricks.`

</div>
