#!/usr/bin/env bash
# Toggle the blur on the Dux Purple SDDM greeter wallpaper.
# Usage: ./sddm-blur.sh on|off|status
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
STAGED="$DATA/sddm/themes/DuxPurple/theme.conf"
SYSTEM="${SDDM_THEME_ROOT:-/usr/share/sddm/themes}/DuxPurple/theme.conf"

MODE="${1:-status}"
case "$MODE" in
    on|off|status) ;;
    *) echo "Usage: $0 on|off|status" >&2; exit 2 ;;
esac

targets=()
[[ -f "$STAGED" ]] && targets+=("$STAGED")
[[ -f "$SYSTEM" && -w "$SYSTEM" ]] && targets+=("$SYSTEM")

if [[ ${#targets[@]} -eq 0 ]]; then
    echo "! No installed Dux Purple SDDM theme found."
    echo "  Run ./install.sh (staged) or sudo ./install-sddm.sh (system-wide) first."
    exit 1
fi

set_value() {
    local file="$1" mode="$2" value
    [[ "$mode" == on ]] && value=true || value=false
    if grep -q '^blurBackground=' "$file"; then
        sed -i -E "s/^blurBackground=.*/blurBackground=$value/" "$file"
    else
        printf '\nblurBackground=%s\n' "$value" >> "$file"
    fi
}

case "$MODE" in
    on|off)
        for conf in "${targets[@]}"; do
            set_value "$conf" "$MODE"
            echo ":: $conf -> blurBackground=$(grep -m1 '^blurBackground=' "$conf" | cut -d= -f2)"
        done
        echo ":: SDDM wallpaper blur set to '$MODE' (restart SDDM or reboot to see it)"
        ;;
    status)
        for conf in "${targets[@]}"; do
            value="$(grep -m1 '^blurBackground=' "$conf" | cut -d= -f2 || true)"
            echo "$conf: ${value:-true (default)}"
        done
        ;;
esac
