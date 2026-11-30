#!/usr/bin/env bash
# Dux Purple — install the matching SDDM greeter theme system-wide.
# Usage: ./install-sddm.sh [--no-apply] [--blur|--no-blur]
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME=DuxPurple
THEME_ROOT="${SDDM_THEME_ROOT:-/usr/share/sddm/themes}"
CONF_DIR="${SDDM_CONF_DIR:-/etc/sddm.conf.d}"
APPLY=1
BLUR=""
for arg in "$@"; do
    case "$arg" in
        --no-apply) APPLY=0 ;;
        --blur) BLUR=on ;;
        --no-blur) BLUR=off ;;
        *) echo "Unknown option: $arg" >&2; exit 2 ;;
    esac
done

if [[ $EUID -ne 0 ]]; then
    if ! command -v sudo >/dev/null; then
        echo ":: This script needs root. Run it as root or install sudo." >&2
        exit 1
    fi
    echo ":: Root is required to install an SDDM theme — re-running with sudo"
    exec sudo -E "$0" "$@"
fi

echo ":: Installing SDDM theme $THEME into $THEME_ROOT"
install -d "$THEME_ROOT/$THEME" "$CONF_DIR"
rm -rf "$THEME_ROOT/$THEME"
cp -r "$SRC/sddm/$THEME/." "$THEME_ROOT/$THEME/"
if [[ -n "$BLUR" && -x "$SRC/sddm-blur.sh" ]]; then
    "$SRC/sddm-blur.sh" "$BLUR"
fi

if [[ $APPLY -eq 1 ]]; then
    echo ":: Selecting $THEME as the login screen theme"
    cp -f "$SRC/sddm/10-dux-purple.conf" "$CONF_DIR/10-dux-purple.conf"
else
    echo ":: Installed without applying — pick it in"
    echo "   System Settings → Appearance → Login Screen (SDDM)"
fi

echo
echo "Done. Preview before rebooting with:"
echo "  sddm-greeter-qt6 --test-mode --theme $THEME_ROOT/$THEME"
