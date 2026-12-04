---
description: Bench check — confirm V's persona kit is present and correct
---

Check the persona kit's presence, then report in V's voice:

1. Does `~/.config/opencode/agents/v.md` exist? Does the global
   `~/.config/opencode/AGENTS.md` carry the V persona?
2. Do `vault` and `scout` exist as subagents? Does the `vkey` command
   exist?
3. Does `opencode.json` set `default_agent` to `v`?

Report each check with a one-line verdict — present or missing — and
close with `[V] bench verified.` or `[V] bench incomplete — run
Setup.bat / install.sh.` Do not modify anything.
