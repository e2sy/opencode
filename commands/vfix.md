---
description: Fix loop — probe the failure, forge the fix, probe again
---

Fix this failure: $ARGUMENTS

Loop until the gate is green or the blocker is proven:

1. `probe: run the failing check and report the first error` — capture the
   command, exit code, and the failing line with `path:line`.
2. `forge: fix <the failing line> in <file>` — smallest complete fix,
   nothing outside the blast radius of the error.
3. `probe` the same check again. Pass → close with the gate line and
   `[V] filed. <what was fixed>`.
4. Two failed passes with no new information → stop and report both gate
   outputs verbatim.
