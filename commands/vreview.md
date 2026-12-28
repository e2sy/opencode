---
description: Review the working diff — warden reports severity-ranked findings
agent: warden
---

Review the change: $ARGUMENTS

Scope is the diff named above, or the working-tree / staged changes when
empty. Correctness first, then edge cases, error paths, regressions,
missing tests. Every finding carries `path:line`, the failure scenario, and
the one-line fix. Close with `[warden] pass.` or `[warden] fail — <n> block,
<m> fix.`
