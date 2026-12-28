#!/usr/bin/env bash
# ensure-browse (Linux/macOS). Resolves the browse binary and merges the browse
# MCP server into opencode.json (shared by OpenCode and the Arcode engine).
# Non-fatal: a missing binary never aborts the persona install.
set -euo pipefail

OCHOME="${1:?ochome required}"
QUIET="${BROWSE_QUIET:-0}"

say() { [ "$QUIET" = "1" ] || printf '  %s\n' "$1"; }

find_browse() {
    if command -v browse >/dev/null 2>&1; then command -v browse; return 0; fi
    local c
    for c in "${XDG_BIN_HOME:-$HOME/.local/bin}/browse" "$HOME/.local/bin/browse" \
             "$HOME/bin/browse" "/usr/local/bin/browse" "/usr/bin/browse"; do
        if [ -x "$c" ]; then printf '%s\n' "$c"; return 0; fi
    done
    return 1
}

BROWSE="$(find_browse || true)"

if [ -z "$BROWSE" ] && [ "${BROWSE_AUTO_INSTALL:-1}" != "0" ]; then
    if command -v curl >/dev/null 2>&1; then
        say "[i] browse not found - fetching the official installer"
        for attempt in 1 2; do
            tmp="$(mktemp 2>/dev/null || printf '%s' "${TMPDIR:-/tmp}/browse-install-$$.sh")"
            if curl -fsSL --connect-timeout 15 --max-time 60 https://opencode.ai/browse/install -o "$tmp" 2>/dev/null; then
                bash "$tmp" --no-setup >/dev/null 2>&1 || say "[warn] browse installer returned non-zero (attempt $attempt)"
            else
                say "[warn] browse download failed (offline or blocked) - attempt $attempt"
            fi
            rm -f "$tmp" 2>/dev/null || true
            BROWSE="$(find_browse || true)"
            [ -n "$BROWSE" ] && break
        done
    else
        say "[warn] curl not found - skipping browse download"
    fi
fi

if [ -n "$BROWSE" ]; then
    say "[ok]   browser      browse binary: $BROWSE"
else
    say "[warn] browser      browse binary not found - mcp entry uses PATH fallback 'browse'"
fi

CMD_PATH="${BROWSE:-browse}"

if ! command -v python3 >/dev/null 2>&1; then
    say "[warn] browser      python3 missing - install mcp config manually (command: [\"$CMD_PATH\", \"mcp\"])"
    exit 0
fi

python3 - "$OCHOME/opencode.json" "$CMD_PATH" "$HOME" "$QUIET" <<'PY'
import json, os, sys

json_path, cmd_path, home, quiet = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4] == "1"
os.makedirs(os.path.dirname(json_path) or ".", exist_ok=True)
base = {}
if os.path.exists(json_path) and os.path.getsize(json_path) > 0:
    try:
        with open(json_path, encoding="utf-8-sig") as f:
            base = json.load(f)
        if not isinstance(base, dict):
            base = {}
    except Exception as exc:
        print(f"  [warn] browser      opencode.json unreadable: {exc}")
        sys.exit(0)

base.setdefault("$schema", "https://opencode.ai/config.json")
mcp = base.get("mcp")
if not isinstance(mcp, dict):
    mcp = {}
    base["mcp"] = mcp
servers = mcp.get("servers")
if not isinstance(servers, dict):
    servers = {}
    mcp["servers"] = servers

servers["browse"] = {
    "type": "local",
    "command": [cmd_path, "mcp"],
    "cwd": home,
    "environment": {"OPENCODE_BROWSER_RUNTIME": "auto-update"},
    "pool": True,
}

with open(json_path, "w", encoding="utf-8") as f:
    json.dump(base, f, indent=2, ensure_ascii=False)
    f.write("\n")
if not quiet:
    print(f"  [ok]   browser      mcp.servers.browse registered in {json_path}")
PY
