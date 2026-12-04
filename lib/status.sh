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

for f in vault scout; do
    if [ -f "$OCHOME/agents/$f.md" ]; then mark good "subagent" "$f present"
    else mark warn "subagent" "$f missing"; fi
done

for c in vkey vbench; do
    if [ -f "$OCHOME/commands/$c.md" ]; then mark good "command" "/$c present"
    else mark warn "command" "/$c missing"; fi
done

if [ -f "$OCHOME/AGENTS.md" ]; then
    if grep -q "the carrier" "$OCHOME/AGENTS.md" 2>/dev/null; then
        mark good "global" "AGENTS.md carries the V persona"
    else
        mark warn "global" "AGENTS.md exists but is not V's (operator copy kept)"
    fi
else
    mark warn "global" "no global AGENTS.md"
fi

if [ -f "$OCHOME/opencode.json" ]; then
    if python3 -c "
import json,sys
try: c=json.load(open('$OCHOME/opencode.json'))
except Exception: sys.exit(1)
sys.exit(0 if c.get('default_agent')=='v' else 1)" 2>/dev/null; then
        mark good "config" "default_agent = v"
    else
        mark warn "config" "default_agent not set to v"
    fi
else
    mark bad "config" "no opencode.json"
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
