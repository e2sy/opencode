---
description: Browser task — drive the real browser via the browse MCP server
---

Run the named web task in the operator's real browser through the `browse`
MCP server. Load the `browser` skill first.

1. `browse_status`. If the extension is not connected, report that in one line
   and stop with the Web Store link from the skill.
2. `browse_navigate` to the target URL (no `tab` opens a background tab and
   returns its id).
3. `browse_snapshot`, then act on refs. Re-snapshot after every page change.
4. Verify the result with a fresh snapshot or screenshot before claiming it.
5. Close tabs you opened unless the operator asked to keep them.
6. Report what happened, quote the page evidence, close with
   `[V] filed. <what the browser did>`.
