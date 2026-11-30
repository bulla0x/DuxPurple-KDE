#!/usr/bin/env bash
# Dux Purple — installer for KDE Plasma 6
# Usage: ./install.sh [--no-apply] [--no-icons] [--blur|--no-blur]
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
APPLY=1
SKIP_ICONS=0
BLUR=""
for arg in "$@"; do
    case "$arg" in
        --no-apply) APPLY=0 ;;
        --no-icons) SKIP_ICONS=1 ;;  # useful for quick reinstalls
        --blur) BLUR=on ;;
        --no-blur) BLUR=off ;;
        *) echo "Unknown option: $arg" >&2; exit 2 ;;
    esac
done

echo ":: Installing Dux Purple into $DATA"

# Icon finishing step: pure Colloid (Catppuccin grey) + custom launcher glyph.
# Silently skipped if the Colloid variant is not installed.
if [[ $SKIP_ICONS -eq 0 && -x "$SRC/icons/build-icons.sh" ]]; then
    "$SRC/icons/build-icons.sh" || echo "  ! icon theme skipped (see icons/README.md)"
fi

install -d "$DATA/color-schemes" \
           "$DATA/plasma/desktoptheme" \
           "$DATA/plasma/look-and-feel" \
           "$DATA/konsole" \
           "$DATA/wallpapers/DuxPurple" \
           "$DATA/sddm/themes"

cp -f "$SRC/color-schemes/DuxPurple.colors" "$DATA/color-schemes/"
rm -f  "$DATA/konsole/DuxPurple.colors"          # Konsole 6 reads *.colorscheme
cp -f  "$SRC"/konsole/*.colorscheme              "$DATA/konsole/"
cp -f  "$SRC"/konsole/*.profile                  "$DATA/konsole/"

install -d "$DATA/dux-purple/bash" "$DATA/dux-purple/fastfetch"
cp -f "$SRC"/bash/* "$DATA/dux-purple/bash/"

# fastfetch: staged here; the apply step copies it into $XDG_CONFIG_HOME/fastfetch
# after backing up any config that is already there.
cp -f "$SRC"/fastfetch/config.jsonc "$SRC"/fastfetch/*.py "$DATA/dux-purple/fastfetch/"
# Optional user-local overrides (gitignored in the repo): API key and pinned city.
for f in api-key.txt city.txt; do
    if [[ -f "$SRC/fastfetch/$f" ]]; then
        cp -f "$SRC/fastfetch/$f" "$DATA/dux-purple/fastfetch/$f"
    fi
done

rm -rf "$DATA/plasma/desktoptheme/dux-purple" \
       "$DATA/plasma/look-and-feel/dev.dux.purple"
cp -r "$SRC/plasma/desktoptheme/dux-purple"    "$DATA/plasma/desktoptheme/"
cp -r "$SRC/plasma/look-and-feel/dev.dux.purple" "$DATA/plasma/look-and-feel/"

# JPEG wallpapers replace the old ~12 MB PNG samples.
for name in dux-purple abandoned-station anime-sakura nature-lake; do
    rm -f "$DATA/wallpapers/DuxPurple/$name.png"
done
cp -f "$SRC"/wallpapers/*.jpg "$DATA/wallpapers/DuxPurple/" 2>/dev/null || true
cp -f "$SRC"/wallpapers/*.png "$DATA/wallpapers/DuxPurple/" 2>/dev/null || true

# SDDM greeter: staged in the user data dir; ./install-sddm.sh makes it active.
rm -rf "$DATA/sddm/themes/DuxPurple"
cp -r "$SRC/sddm/DuxPurple" "$DATA/sddm/themes/"
if [[ -n "$BLUR" && -x "$SRC/sddm-blur.sh" ]]; then
    "$SRC/sddm-blur.sh" "$BLUR"
fi

# make sure Plasma re-reads the new theme packages
command -v kbuildsycoca6 >/dev/null && kbuildsycoca6 --noincremental >/dev/null 2>&1 || true

if [[ $APPLY -eq 1 ]]; then
    echo ":: Applying global theme"
    if command -v lookandfeeltool >/dev/null; then
        lookandfeeltool -a dev.dux.purple || true
    fi
    if command -v plasma-apply-wallpaperimage >/dev/null; then
        WALLPAPER="$DATA/wallpapers/DuxPurple/dux-purple.jpg"
        [[ -f "$WALLPAPER" ]] || WALLPAPER="$DATA/wallpapers/DuxPurple/dux-purple.png"
        plasma-apply-wallpaperimage "$WALLPAPER" || true
    fi
    if command -v kwriteconfig6 >/dev/null; then
        echo ":: Selecting the Konsole profile with light blur"
        kwriteconfig6 --file konsolerc --group "Desktop Entry" \
            --key DefaultProfile DuxPurple-Blur.profile
    fi

    # Smaller panel icon size keeps the dock icons close together.
    if command -v kwriteconfig6 >/dev/null; then
        echo ":: Setting panel icon size to 32 px (tighter dock icons)"
        kwriteconfig6 --file kdeglobals --group Icons --key Panel 32
    fi

    # Panel height matched to the smaller icons.
    PSHELLRC="$HOME/.config/plasmashellrc"
    if [[ -f "$PSHELLRC" ]]; then
        echo ":: Setting panel thickness to 46 px"
        sed -i -E '/^\[PlasmaViews\]\[Panel [0-9]+\]\[Defaults\]$/,/^\[/{
            s/^thickness=.*/thickness=46/
        }' "$PSHELLRC"
    fi

    BASHRC="$HOME/.bashrc"
    touch "$BASHRC"
    if ! grep -qF 'dux-purple.bash' "$BASHRC"; then
        echo ":: Adding the bash prompt to $BASHRC"
        cat >> "$BASHRC" <<EOF
# >>> dux-purple bash >>>
source "$DATA/dux-purple/bash/dux-purple.bash"
# <<< dux-purple bash <<<
EOF
    fi

    FF_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/fastfetch"
    install -d "$FF_DIR"
    if [[ -f "$FF_DIR/config.jsonc" && ! -f "$FF_DIR/config.jsonc.dux-purple.bak" ]]; then
        echo ":: Backing up existing fastfetch config to $FF_DIR/config.jsonc.dux-purple.bak"
        cp -p "$FF_DIR/config.jsonc" "$FF_DIR/config.jsonc.dux-purple.bak"
    fi
    echo ":: Installing the Dux Purple fastfetch config into $FF_DIR"
    cp -f "$DATA/dux-purple/fastfetch/"*.py \
          "$DATA/dux-purple/fastfetch/config.jsonc" "$FF_DIR/"
    for f in api-key.txt city.txt; do
        if [[ -f "$DATA/dux-purple/fastfetch/$f" ]]; then
            cp -f "$DATA/dux-purple/fastfetch/$f" "$FF_DIR/$f"
        fi
    done
    if [[ -f "$FF_DIR/api-key.txt" ]]; then
        chmod 600 "$FF_DIR/api-key.txt"
    fi
fi

echo
echo "Done. Dux Purple is available in:"
echo "  System Settings → Appearance → Global Theme"
echo "  System Settings → Colors        → Dux Purple"
echo "  System Settings → Plasma Style  → Dux Purple"
echo
echo "Optional extras (not applied automatically):"
echo "  • Panel: right-click panel → Enter Edit Mode → set 'Floating' + 'Adaptive' opacity"
echo "  • Konsole blur: profile 'Dux Purple (Light Blur)' is the default; enable Desktop Effects → Blur once"
echo "  • Blur:   System Settings → Desktop Effects → Blur"
echo "  • Bash:   open a new terminal (or run 'source ~/.bashrc') for the new prompt"
echo "  • Fastfetch: run 'fastfetch' (any previous config.jsonc is kept as config.jsonc.dux-purple.bak)"
echo "  • SDDM:   run 'sudo ./install-sddm.sh' to use Dux Purple on the login screen"
echo "            (required! picking the staged theme in System Settings alone"
echo "            falls back to Breeze because SDDM only reads /usr/share/sddm/themes)"
