#!/usr/bin/env bash
# merge-config — union persona-v fragment into opencode.json without clobbering user keys.
# Usage: merge-config.sh <ochome> <fragment-path>
set -euo pipefail

OCHOME="${1:?ochome required}"
FRAG="${2:?fragment path required}"
JSON="$OCHOME/opencode.json"
JSONC="$OCHOME/opencode.jsonc"

if [ ! -f "$JSON" ] && [ -f "$JSONC" ]; then
    echo "  [warn] only opencode.jsonc found; writing merged opencode.json (jsonc left as-is)"
fi

python3 - "$JSON" "$FRAG" "$OCHOME" <<'PY'
import json, os, sys

json_path, frag_path, ochome = sys.argv[1], sys.argv[2], sys.argv[3]

def load(path):
    if not os.path.exists(path) or os.path.getsize(path) == 0:
        return {}
    with open(path, encoding="utf-8-sig") as f:
        return json.load(f)

base = load(json_path)
frag = load(frag_path)
base.setdefault("$schema", "https://opencode.ai/config.json")
home = os.path.expanduser("~")
default_oc = os.path.join(home, ".config", "opencode")

def expand(p):
    # Absolutize ~/ entries; map ~/.config/opencode -> $OCHOME so an
    # overridden OCHOME keeps kit paths pointing at the real target.
    if isinstance(p, str) and p.startswith("~/"):
        p = os.path.join(home, p[2:])
    if isinstance(p, str) and ochome != default_oc and p.startswith(default_oc + os.sep):
        p = ochome + p[len(default_oc):]
    return p

def merge_list(base_list, frag_list):
    # Kit-owned entries are dead-path pruned; user entries are kept as-is.
    out, seen = [], set()
    frag_items = [expand(i) for i in frag_list]
    for item in list(base_list):
        s = item  # user entries: untouched
        if s not in seen:
            out.append(s); seen.add(s)
    for s in frag_items:
        if isinstance(s, str) and s.startswith("/") and not os.path.exists(s):
            print(f"  [fix] dropping dead instruction entry: {s}")
            continue
        if s not in seen:
            out.append(s); seen.add(s)
    return out

for key, value in frag.items():
    if key in base and isinstance(base[key], dict) and isinstance(value, dict):
        base[key].update(value)
    elif key in base and isinstance(base[key], list) and isinstance(value, list):
        base[key] = merge_list(base[key], value)
    else:
        base[key] = value

with open(json_path, "w", encoding="utf-8") as f:
    json.dump(base, f, indent=2, ensure_ascii=False)
    f.write("\n")
print(f"  [ok] merged fragment into {json_path}")
PY
