#!/usr/bin/env bash
# Remove Dux Purple from the user's Plasma installation.
set -euo pipefail

DATA="${XDG_DATA_HOME:-$HOME/.local/share}"

echo ":: Removing Dux Purple"
rm -rf "$DATA/plasma/desktoptheme/dux-purple" \
       "$DATA/plasma/look-and-feel/dev.dux.purple" \
       "$DATA/wallpapers/DuxPurple" \
       "$DATA/icons/DuxPurple" \
       "$DATA/sddm/themes/DuxPurple" \
       "$DATA/dux-purple"
find "$DATA/icons" -maxdepth 5 -type l \
     \( -lname '*start-here-sparkle.svg' -o -lname '*start-here-grid.svg' \) \
     -delete 2>/dev/null || true
rm -f  "$DATA/color-schemes/DuxPurple.colors" \
       "$DATA/konsole/DuxPurple.colors" \
       "$DATA/konsole/DuxPurple.colorscheme" \
       "$DATA/konsole/DuxPurple-Blur.colorscheme" \
       "$DATA/konsole/DuxPurple-Blur.profile"

BASHRC="$HOME/.bashrc"
if [[ -f "$BASHRC" ]]; then
    sed -i '/^# >>> dux-purple bash >>>$/,/^# <<< dux-purple bash <<<$/d' "$BASHRC"
fi

if command -v kwriteconfig6 >/dev/null; then
    fallback="$(find "$DATA/konsole" -maxdepth 1 -name '*.profile' ! -name 'DuxPurple*' -printf '%f\n' | head -1)"
    if [[ -n "$fallback" ]]; then
        kwriteconfig6 --file konsolerc --group "Desktop Entry" --key DefaultProfile "$fallback"
    fi
fi

if command -v lookandfeeltool >/dev/null; then
    echo ":: Restoring Breeze Dark"
    lookandfeeltool -a org.kde.breezedark.desktop || true
fi

# System-wide SDDM theme: only remove files we own and can write to.
SDDM_THEME_ROOT="${SDDM_THEME_ROOT:-/usr/share/sddm/themes}"
SDDM_CONF_DIR="${SDDM_CONF_DIR:-/etc/sddm.conf.d}"
if [[ -d "$SDDM_THEME_ROOT/DuxPurple" && -w "$SDDM_THEME_ROOT" ]]; then
    echo ":: Removing system-wide SDDM theme"
    rm -rf "$SDDM_THEME_ROOT/DuxPurple"
fi
if [[ -f "$SDDM_CONF_DIR/10-dux-purple.conf" && -w "$SDDM_CONF_DIR" ]]; then
    echo ":: Removing SDDM config drop-in"
    rm -f "$SDDM_CONF_DIR/10-dux-purple.conf"
fi
if [[ -d "$SDDM_THEME_ROOT/DuxPurple" || -f "$SDDM_CONF_DIR/10-dux-purple.conf" ]]; then
    echo "  ! system SDDM files remain — remove them with sudo if needed"
fi

command -v kbuildsycoca6 >/dev/null && kbuildsycoca6 --noincremental >/dev/null 2>&1 || true
echo "Done."
