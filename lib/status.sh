#!/usr/bin/env bash
# persona-v status — what is installed, what is bound, what is off.
set -euo pipefail

OCHOME="${OCHOME:-$HOME/.config/opencode}"
ok=0; warn_count=0; bad=0
mark() { # mark <good|warn|bad> <label> <detail>
    case "$1" in
        good) printf '  \033[32m●\033[0m %-14s %s\n' "$2" "$3"; ok=$((ok+1)) ;;
        warn) printf '  \033[33m●\033[0m %-14s %s\n' "$2" "$3"; warn_count=$((warn_count+1)) ;;
        bad)  printf '  \033[31m●\033[0m %-14s %s\n' "$2" "$3"; bad=$((bad+1)) ;;
    esac
}

[ -d "$OCHOME/agents" ] || mkdir -p "$OCHOME/agents"

v_agent="$OCHOME/agents/v.md"
if [ -f "$v_agent" ]; then
    bytes=$(wc -c < "$v_agent")
    mark good "agent" "agents/v.md present ($bytes bytes)"
else
    mark bad "agent" "agents/v.md MISSING"
fi

for f in scout vault forge probe warden; do
    if [ -f "$OCHOME/agents/$f.md" ]; then mark good "subagent" "$f present"
    else mark warn "subagent" "$f missing"; fi
done

for c in vkey vbench vship vfast vplan vreview vfix vmap; do
    if [ -f "$OCHOME/commands/$c.md" ]; then mark good "command" "/$c present"
    else mark warn "command" "/$c missing"; fi
done

if [ -f "$OCHOME/AGENTS.md" ]; then
    if grep -qE "the carrier|the bench" "$OCHOME/AGENTS.md" 2>/dev/null; then
        mark good "global" "AGENTS.md carries the V persona"
    else
        mark warn "global" "AGENTS.md exists but is not V's (operator copy kept)"
    fi
else
    mark warn "global" "no global AGENTS.md"
fi

if [ -f "$OCHOME/opencode.json" ]; then
    if python3 - "$OCHOME/opencode.json" <<'PY' 2>/dev/null
import json, sys
try:
    c = json.load(open(sys.argv[1], encoding='utf-8-sig'))
except Exception:
    sys.exit(1)
agents = set(((c.get('agents') or {}) | (c.get('agent') or {})).keys())
need = {'v', 'scout', 'vault', 'forge', 'probe', 'warden'}
sys.exit(0 if c.get('default_agent') == 'v' and need <= agents else 1)
PY
    then
        mark good "config" "default_agent = v · 6 agents registered"
    else
        mark warn "config" "default_agent or agents registry incomplete"
    fi
else
    mark bad "config" "no opencode.json"
fi

# --- browser tool (browse MCP) ---
browse_bin=""
if command -v browse >/dev/null 2>&1; then
    browse_bin="$(command -v browse)"
elif [ -x "${XDG_BIN_HOME:-$HOME/.local/bin}/browse" ]; then
    browse_bin="${XDG_BIN_HOME:-$HOME/.local/bin}/browse"
elif [ -x "$HOME/.local/bin/browse" ]; then
    browse_bin="$HOME/.local/bin/browse"
fi
if [ -n "$browse_bin" ]; then
    mark good "browser" "browse binary present ($browse_bin)"
else
    mark warn "browser" "browse binary missing (run install or https://opencode.ai/browse)"
fi
if [ -f "$OCHOME/opencode.json" ]; then
    if python3 - "$OCHOME/opencode.json" <<'PY' 2>/dev/null
import json, sys
try:
    c = json.load(open(sys.argv[1], encoding='utf-8-sig'))
except Exception:
    sys.exit(1)
m = c.get('mcp') or {}
ok = isinstance(m.get('servers'), dict) and 'browse' in m['servers'] or 'browse' in m
sys.exit(0 if ok else 1)
PY
    then
        mark good "browser" "browse MCP registered in opencode.json"
    else
        mark warn "browser" "browse MCP not registered in opencode.json"
    fi
fi
if [ -f "$OCHOME/skills/browser/SKILL.md" ]; then
    mark good "browser" "skills/browser/SKILL.md present"
else
    mark warn "browser" "skills/browser/SKILL.md missing"
fi

if [ -f "$OCHOME/.persona-v-install.json" ]; then
    mark good "stamp" "install stamp present"
else
    mark warn "stamp" "no install stamp (fresh install not run?)"
fi

if command -v opencode >/dev/null 2>&1; then
    mark good "binary" "opencode on PATH"
else
    mark warn "binary" "opencode not on PATH"
fi

echo ""
echo "  $ok ok · $warn_count warn · $bad missing"
[ "$bad" -eq 0 ] && echo "  Enforcement: INSTALLED — open a session and check the picker." \
              || echo "  Run install.sh (or Setup.bat on Windows) first."
