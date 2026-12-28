#!/usr/bin/env bash
# persona-v revert — restores backups, strips kit-owned keys, removes stamps.
set -euo pipefail

OCHOME="${OCHOME:-$HOME/.config/opencode}"
STAMP="${1:-}"
BACKUP_ROOT="$OCHOME/.persona-v-backups"

pick_backup() {
    if [ -n "$STAMP" ]; then
        printf '%s\n' "$BACKUP_ROOT/$STAMP"
    else
        local latest
        latest="$(ls -1 "$BACKUP_ROOT" 2>/dev/null | sort -r | head -1)"
        [ -n "$latest" ] && printf '%s\n' "$BACKUP_ROOT/$latest" || true
    fi
}

BACKUP_DIR="$(pick_backup)"
[ -n "${BACKUP_DIR:-}" ] && [ -f "$BACKUP_DIR/manifest.list" ] || {
    echo "ERROR: no backup manifest found — nothing to revert from." >&2; exit 1; }

# --- restore every backed-up path ---
while IFS= read -r rel; do
    [ -e "$BACKUP_DIR/$rel" ] || continue
    mkdir -p "$OCHOME/$(dirname "$rel")"
    rm -rf "$OCHOME/$rel"
    cp -a "$BACKUP_DIR/$rel" "$OCHOME/$rel"
    printf '  [restored] %s\n' "$rel"
done < "$BACKUP_DIR/manifest.list"

# --- paths the kit created but never backed up (fresh-machine install) ---
while IFS= read -r rel; do
    case "$rel" in
        agents|commands|persona)
            if [ ! -e "$BACKUP_DIR/$rel" ] && [ -e "$OCHOME/$rel" ]; then
                rm -rf "$OCHOME/$rel"
                printf '  [removed] %s (no pre-install backup)\n' "$rel"
            fi ;;
    esac
done < "$BACKUP_DIR/manifest.list"
# fresh-machine: no manifest entry at all for these dirs — remove kit files
for f in v scout vault forge probe warden; do rm -f "$OCHOME/agents/$f.md" "$OCHOME/agent/$f.md"; done
for c in vkey vbench vship vfast vplan vreview vfix vmap; do rm -f "$OCHOME/commands/$c.md" "$OCHOME/command/$c.md"; done
rm -f "$OCHOME/persona/AGENTS.md"
rm -rf "$OCHOME/skills/browser"
rmdir "$OCHOME/persona" "$OCHOME/agents" "$OCHOME/commands" "$OCHOME/skills" 2>/dev/null || true

# kit-created global AGENTS.md (no pre-install backup): remove only if verifiably ours
if [ ! -e "$BACKUP_DIR/AGENTS.md" ] && [ -f "$OCHOME/AGENTS.md" ]; then
    if grep -qE "the carrier|the bench" "$OCHOME/AGENTS.md" 2>/dev/null; then
        rm -f "$OCHOME/AGENTS.md"
        printf '  [removed] AGENTS.md (kit-created, no pre-install backup)\n'
    fi
fi

# --- strip kit-owned keys if the config was kit-made (no opencode.json in backup) ---
if [ ! -e "$BACKUP_DIR/opencode.json" ] && [ -f "$OCHOME/opencode.json" ]; then
    python3 - "$OCHOME/opencode.json" <<'PY'
import json, os, sys
p = sys.argv[1]
try:
    cfg = json.load(open(p))
except Exception:
    sys.exit(0)
changed = False
if cfg.get("default_agent") == "v":
    del cfg["default_agent"]; changed = True
for key in ("agents",):
    a = cfg.get(key)
    if isinstance(a, dict):
        for gid in ("v", "scout", "vault", "forge", "probe", "warden"):
            if gid in a: del a[gid]; changed = True
        if not a: del cfg[key]; changed = True
mcp = cfg.get("mcp")
if isinstance(mcp, dict):
    servers = mcp.get("servers")
    if isinstance(servers, dict) and "browse" in servers:
        del servers["browse"]; changed = True
        if not servers: del mcp["servers"]
    if "browse" in mcp:
        del mcp["browse"]; changed = True
    if not mcp: del cfg["mcp"]
instr = cfg.get("instructions")
if isinstance(instr, list):
    kept = [i for i in instr if "persona" not in str(i) and not str(i).rstrip("/").endswith(("/.config/opencode/AGENTS.md", "/config/opencode/AGENTS.md"))]
    if len(kept) != len(instr):
        if kept: cfg["instructions"] = kept
        else: del cfg["instructions"]
        changed = True
if changed:
    json.dump(cfg, open(p, "w"), indent=2, ensure_ascii=False)
    print("  [stripped] kit-owned keys from opencode.json")
# fresh machine: nothing user-owned left -> remove the kit-made config entirely
if set(cfg.keys()) <= {"$schema"}:
    os.remove(p)
    print("  [removed] opencode.json (kit-made, nothing user-owned left)")
PY
fi

rm -f "$OCHOME/.persona-v-install.json"
echo "  [ok] reverted. Restart OpenCode — the bench is clean."
