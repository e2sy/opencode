#!/usr/bin/env bash
# persona-v install — backup -> copy -> merge -> verify.
# Cross-platform core. Tested with bash 4+/5. Windows uses lib/install.ps1.
set -euo pipefail

KIT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OCHOME="${OCHOME:-$HOME/.config/opencode}"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$OCHOME/.persona-v-backups/$STAMP"
FORCE_AGENTS_MD="${FORCE_AGENTS_MD:-0}"
SKIP_RESTART="${SKIP_RESTART:-0}"

msg()  { printf '  [ok] %s\n' "$1"; }
warn() { printf '  [warn] %s\n' "$1" >&2; }

[ -f "$KIT_ROOT/persona/v.md" ] || { echo "ERROR: run from the extracted kit folder (persona/ missing)." >&2; exit 1; }

mkdir -p "$OCHOME" "$BACKUP_DIR"

# --- 1. backup everything the install can touch ---
backup_if_exists() {
    local rel="$1" src="$OCHOME/$1"
    [ -e "$src" ] || return 0
    mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
    cp -a "$src" "$BACKUP_DIR/$rel"
    printf '%s\n' "$rel" >> "$BACKUP_DIR/manifest.list"
}
for rel in AGENTS.md opencode.json opencode.jsonc agents commands persona; do
    backup_if_exists "$rel"
done
touch "$BACKUP_DIR/manifest.list"   # always present — fresh machines back up nothing
msg "backup -> $BACKUP_DIR"

# --- 2. persona files (dual dir cover: agents/ is canonical, agent/ legacy) ---
install -d "$OCHOME/agents" "$OCHOME/commands" "$OCHOME/persona"
agent_count=0
for src in "$KIT_ROOT"/persona/*.md; do
    [ -e "$src" ] || continue
    f="$(basename "$src" .md)"
    [ "$f" = "AGENTS" ] && continue
    install -m 644 "$src" "$OCHOME/agents/$f.md"
    [ -d "$OCHOME/agent" ] && cp "$OCHOME/agents/$f.md" "$OCHOME/agent/$f.md"
    agent_count=$((agent_count + 1))
done
msg "agents installed: $agent_count"

# global AGENTS.md: install if missing; operator edits respected
if [ "$FORCE_AGENTS_MD" = "1" ] || [ ! -f "$OCHOME/AGENTS.md" ]; then
    cp "$KIT_ROOT/persona/AGENTS.md" "$OCHOME/AGENTS.md"
    msg "global AGENTS.md installed"
else
    warn "AGENTS.md exists — keeping operator copy (FORCE_AGENTS_MD=1 to overwrite)"
fi
cp "$KIT_ROOT/persona/AGENTS.md" "$OCHOME/persona/AGENTS.md"

# --- 3. commands ---
cmd_count=0
for src in "$KIT_ROOT"/commands/*.md; do
    [ -e "$src" ] || continue
    c="$(basename "$src" .md)"
    install -m 644 "$src" "$OCHOME/commands/$c.md"
    [ -d "$OCHOME/command" ] && cp "$OCHOME/commands/$c.md" "$OCHOME/command/$c.md"
    cmd_count=$((cmd_count + 1))
done
msg "commands installed: $cmd_count"

# --- 3b. skills (browser skill for the browse MCP channel) ---
skill_count=0
if [ -d "$KIT_ROOT/skills" ]; then
    install -d "$OCHOME/skills"
    for src in "$KIT_ROOT"/skills/*; do
        [ -d "$src" ] || continue
        s="$(basename "$src")"
        rm -rf "$OCHOME/skills/$s"
        cp -a "$src" "$OCHOME/skills/$s"
        skill_count=$((skill_count + 1))
    done
fi
msg "skills installed: $skill_count"

# --- 4. config merge ---
FRAG="$OCHOME/.persona-v.fragment.json"
cp "$KIT_ROOT/config/opencode.fragment.json" "$FRAG"
bash "$KIT_ROOT/lib/merge-config.sh" "$OCHOME" "$FRAG"
rm -f "$FRAG"

# --- 4b. browser tool: browse binary + MCP entry (shared by OpenCode & Arcode) ---
bash "$KIT_ROOT/lib/ensure-browse.sh" "$OCHOME"

# --- 5. install stamp ---
printf '{"kit":"persona-v","installed":"%s","kitRoot":"%s"}\n' "$STAMP" "$KIT_ROOT" \
    > "$OCHOME/.persona-v-install.json"

# --- 6. verify ---
bash "$KIT_ROOT/lib/status.sh" "$OCHOME"

if [ "$SKIP_RESTART" != "1" ]; then
    command -v opencode >/dev/null 2>&1 && { pkill -x opencode 2>/dev/null || true; sleep 1; echo "  [ok] opencode restarted (or start a new session)"; } \
        || echo "  [i] opencode not on PATH — start it manually"
fi
echo ""
echo "  [done] V is on the bench. Open a NEW session — the picker shows V."
