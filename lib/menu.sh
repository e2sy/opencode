#!/usr/bin/env bash
# persona-v menu (POSIX). Single-keypress operator UI. Mirrors lib/menu.ps1.
set -u

KIT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OCHOME="${OCHOME:-$HOME/.config/opencode}"
BACKUP_ROOT="$OCHOME/.persona-v-backups"

B_KEY=$'\033[38;2;255;42;42m'; B_TXT=$'\033[38;2;238;214;214m'
B_DIM=$'\033[38;2;168;96;96m'; B_OK=$'\033[38;2;255;90;90m'
B_WARN=$'\033[38;2;255;150;90m'; B_R=$'\033[0m'

read_key() { IFS= read -rsn1 key; printf '%s' "$key"; }

banner() {
    clear 2>/dev/null || true
    echo ""
    # block letters: blood red gradient
    python3 - "$KIT_ROOT" <<'PY'
import shutil, sys
font = {
    'E': ['11111','10000','11110','10000','10000','11111'],
    'X': ['10001','10001','01010','00100','01010','10001'],
    'P': ['11110','10001','10001','11110','10000','10000'],
    'L': ['10000','10000','10000','10000','10000','11111'],
    'O': ['01110','10001','10001','10001','10001','01110'],
    'I': ['11111','00100','00100','00100','00100','11111'],
    'T': ['11111','00100','00100','00100','00100','00100'],
    'A': ['01110','10001','10001','11111','10001','10001'],
    'R': ['11110','10001','10001','11110','10100','10010'],
    'C': ['01111','10000','10000','10000','10000','01111'],
    ' ': ['00000','00000','00000','00000','00000','00000'],
}
banner = 'EXPLOIT ARC'
cols = shutil.get_terminal_size((100, 34)).columns
unit = 2 if (len(banner) * 12 + 2) <= cols else 1
grad = [(110,0,0),(145,0,0),(180,0,0),(215,8,8),(242,22,22),(255,50,50)]
for row in range(6):
    line = ''
    for ch in banner:
        g = font.get(ch, font[' '])
        line += g[row].replace('1', '\u2588'*unit).replace('0', ' '*unit) + ' '*unit
    r, g, b = grad[row]
    print(f'  \033[38;2;{r};{g};{b}m{line}\033[0m')
PY
    echo ""
    echo "  ${B_DIM}EXPLOIT ARC - persona kit for OpenCode${B_R}"
    echo ""
}

show_menu() {
    printf '  %s[1]%s %sinstall%s    %s[2]%s %srepair%s\n'  "$B_KEY" "$B_R" "$B_TXT" "$B_R" "$B_KEY" "$B_R" "$B_TXT" "$B_R"
    printf '  %s[3]%s %srestart%s   %s[4]%s %sstatus%s\n'   "$B_KEY" "$B_R" "$B_TXT" "$B_R" "$B_KEY" "$B_R" "$B_TXT" "$B_R"
    printf '  %s[5]%s %sopen oc%s   %s[6]%s %srevert%s\n'   "$B_KEY" "$B_R" "$B_TXT" "$B_R" "$B_KEY" "$B_R" "$B_TXT" "$B_R"
    printf '  %s[7]%s %sbackups%s   %s[Q]%s %squit%s\n'     "$B_KEY" "$B_R" "$B_TXT" "$B_R" "$B_KEY" "$B_R" "$B_TXT" "$B_R"
    echo ""
}

pause_key() { echo ""; echo "  ${B_DIM}any key to return${B_R}"; IFS= read -rsn1; }

show_backups() {
    echo ""
    [ -d "$BACKUP_ROOT" ] || { echo "  no backups yet"; return; }
    local dirs pick idx
    dirs="$(ls -1 "$BACKUP_ROOT" 2>/dev/null | sort -r | head -9)"
    [ -n "$dirs" ] || { echo "  no backups yet"; return; }
    echo "  ${B_KEY}backups${B_R}  ${B_DIM}newest first — press its number to revert${B_R}"
    local i=1
    while IFS= read -r d; do echo "    [$i] $d"; i=$((i+1)); done <<< "$dirs"
    echo "    [any other key] cancel"
    pick="$(read_key)"
    case "$pick" in
        [1-9])
            idx=$((i-1))
            mapfile -t arr <<< "$dirs"
            if [ "$((pick-1))" -lt "${#arr[@]}" ]; then
                echo ""
                echo "  reverting from ${arr[$((pick-1))]}..."
                bash "$KIT_ROOT/revert.sh" "${arr[$((pick-1))]}"
            fi ;;
    esac
}

while true; do
    banner
    show_menu
    k="$(read_key)"
    case "$k" in
        1)
            echo ""
            echo "  full install: backup, files, config. sure? [y/N]"
            [ "$(read_key)" = "y" ] && bash "$KIT_ROOT/install.sh" || echo "  cancelled"
            pause_key ;;
        2)
            echo ""
            echo "  repair: re-apply agents + commands + config. overwrite live AGENTS.md too? [y/N]"
            if [ "$(read_key)" = "y" ]; then
                FORCE_AGENTS_MD=1 SKIP_RESTART=1 bash "$KIT_ROOT/install.sh"
            else
                SKIP_RESTART=1 bash "$KIT_ROOT/install.sh"
            fi
            echo "  ${B_OK}[ok]${B_R} repaired — restart OpenCode to reload"
            pause_key ;;
        3)
            echo ""
            pkill -x opencode 2>/dev/null; sleep 1
            if command -v opencode >/dev/null 2>&1; then
                (opencode >/dev/null 2>&1 &) ; echo "  ${B_OK}[ok]${B_R} opencode relaunched"
            else
                echo "  ${B_WARN}[warn]${B_R} opencode not on PATH"
            fi
            pause_key ;;
        4) echo ""; bash "$KIT_ROOT/lib/status.sh"; pause_key ;;
        5)
            if command -v opencode >/dev/null 2>&1; then
                (opencode >/dev/null 2>&1 &) ; echo "  ${B_OK}[ok]${B_R} opencode launched"
            else
                echo "  ${B_WARN}[warn]${B_R} opencode not on PATH"
            fi
            pause_key ;;
        6)
            echo ""
            echo "  full revert from latest backup (files + config keys). sure? [y/N]"
            [ "$(read_key)" = "y" ] && bash "$KIT_ROOT/revert.sh" || echo "  cancelled"
            pause_key ;;
        7) show_backups; pause_key ;;
        q|Q) exit 0 ;;
        *) ;;
    esac
done
