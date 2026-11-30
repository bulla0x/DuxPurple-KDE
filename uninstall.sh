#!/usr/bin/env bash
# Remove Dux Purple from the user's Plasma installation.
set -euo pipefail

DATA="${XDG_DATA_HOME:-$HOME/.local/share}"

echo ":: Removing Dux Purple"

# Only touch fastfetch files that still carry our header; restore the old config.
# Do this before $DATA/dux-purple is deleted, so the staged copies can be compared.
FF_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/fastfetch"
if grep -qF 'Dux Purple — fastfetch' "$FF_DIR/config.jsonc" 2>/dev/null; then
    echo ":: Removing Dux Purple fastfetch config"
    rm -f "$FF_DIR/config.jsonc" "$FF_DIR/osage.py" "$FF_DIR/openweather.py"
    for f in api-key.txt city.txt; do
        if [[ -f "$FF_DIR/$f" ]] && cmp -s "$FF_DIR/$f" "$DATA/dux-purple/fastfetch/$f"; then
            rm -f "$FF_DIR/$f"
        fi
    done
    if [[ -f "$FF_DIR/config.jsonc.dux-purple.bak" ]]; then
        mv "$FF_DIR/config.jsonc.dux-purple.bak" "$FF_DIR/config.jsonc"
        echo ":: Restored your previous fastfetch config"
    fi
fi

rm -rf "$DATA/plasma/desktoptheme/dux-purple" \
       "$DATA/plasma/look-and-feel/dev.dux.purple" \
       "$DATA/wallpapers/DuxPurple" \
       "$DATA/icons/DuxPurple" \
       "$DATA/sddm/themes/DuxPurple" \
       "$DATA/dux-purple"
find "$DATA/icons" -maxdepth 5 -type l \
     \( -lname '*start-here-sparkle.svg' -o -lname '*start-here-grid.svg' \) \
     -delete 2>/dev/null || true
# Undo the plain-folder overrides only; Colloid's own symlinks that happen to
# point at folder.svg (gnome-folder, stock_folder, ...) are left untouched.
while IFS= read -r -d '' f; do
    name="$(basename "$f" .svg)"
    name="${name%-symbolic}"
    case "$name" in
        desktop|user-desktop|folder-desktop \
        |folder-documents|folders-documents \
        |folder-download|folder-downloads|folder_download|folder_downloads \
        |folders-downloads \
        |folder-music|folder-sound|folders-music \
        |folder-pictures|folder-image|folder-images \
        |folder-public|folder-publicshare \
        |folder-templates \
        |folder-videos|folder-video) rm -f "$f" ;;
    esac
done < <(find "$DATA/icons" -type l \
              \( -lname 'folder.svg' -o -lname 'folder-symbolic.svg' \) -print0 2>/dev/null || true)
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
