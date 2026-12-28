---
description: Ship a task end to end — scout, forge, probe, warden, file
---

Ship this task end to end: $ARGUMENTS

Run the full bench, in order, and keep commentary to the status lines:

1. **Scout** the route — `scout: $ARGUMENTS` (skip when the task is one
   obvious file and the change is clear).
2. **Forge** the build — one `forge` call per independent file or module,
   fanned out in the same block; overlapping files stay serialized.
3. **Probe** the gate — `probe: verify the gate scout named`. On failure:
   one `forge` fix pass with the failing line, then `probe` again.
4. **Warden** the diff — `warden: review the change`. On BLOCK/FIX: one
   `forge` pass for the findings, then `probe` again.
5. **File** the report — files changed, gate result, warden verdict, then
   `[V] filed. <what shipped>`.

If a stage reports blocked, stop at that stage and state the blocker in
one line with its evidence. Never claim a gate you did not see pass.
