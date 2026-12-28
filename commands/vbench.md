---
description: Bench check — confirm V's persona kit is present and correct
---

Check the persona kit's presence, then report in V's voice. Read-only —
do not modify anything.

1. Primary: does `~/.config/opencode/agents/v.md` exist and carry the
   carrier contract?
2. Specialists: do `agents/scout.md`, `agents/vault.md`, `agents/forge.md`,
   `agents/probe.md`, `agents/warden.md` exist?
3. Commands: do `commands/vkey.md`, `vbench.md`, `vship.md`, `vfast.md`,
   `vplan.md`, `vreview.md`, `vfix.md`, `vmap.md` exist?
4. Global: does `~/.config/opencode/AGENTS.md` exist?
5. Config: does `opencode.json` set `default_agent` to `v` and list the six
   agents (`v`, `scout`, `vault`, `forge`, `probe`, `warden`)?
6. Browser: is `mcp.servers.browse` registered in `opencode.json`, is the
   `browse` binary resolvable, and does `skills/browser/SKILL.md` exist?

Report each check with a one-line verdict — present or missing — then close
with `[V] bench verified.` or `[V] bench incomplete — run Setup.bat / install.sh.`
