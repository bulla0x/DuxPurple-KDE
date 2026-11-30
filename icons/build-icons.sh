#!/usr/bin/env bash
# Finish the icon setup for Dux Purple.
#
# The icon theme itself is plain Colloid, installed as the Catppuccin scheme
# with grey folders (Colloid-Grey-Catppuccin-Dark). This script removes the
# older Papirus/hybrid experiment, installs a custom Catppuccin-grey sparkle
# icon as the application launcher glyph, and drops the little symbol overlays
# Colloid draws inside the standard XDG user-folder icons.
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
ICONS="$DATA/icons"

THEME="Colloid-Grey-Catppuccin-Dark"
VARIANTS=(
    "Colloid-Grey-Catppuccin"
    "Colloid-Grey-Catppuccin-Dark"
    "Colloid-Grey-Catppuccin-Light"
)
LAUNCHER="$SRC/start-here-grid.svg"

if [[ ! -f "$ICONS/$THEME/index.theme" ]]; then
    echo "! $THEME is not installed in $ICONS"
    echo "  Install it with:"
    echo "    git clone --depth 1 https://github.com/vinceliuice/Colloid-icon-theme.git"
    echo "    cd Colloid-icon-theme && ./install.sh -s catppuccin -t grey -p -a"
    exit 1
fi

# Remove everything from the previous Papirus-based hybrid theme.
rm -rf "$ICONS/DuxPurple" \
       "$ICONS/Papirus" \
       "$ICONS/Papirus-Dark" \
       "$ICONS/Colloid-Purple" \
       "$ICONS/Colloid-Purple-Dark" \
       "$ICONS/Colloid-Purple-Light"

# Drop any leftover D-monogram overrides from the old experiment.
find "$ICONS" -maxdepth 5 -type l \
     \( -lname '*start-here-dux.svg' -o -lname '*start-here-sparkle.svg' \) \
     -delete 2>/dev/null || true

# Wire the sparkle icon into every Catppuccin-grey Colloid variant.
for variant in "${VARIANTS[@]}"; do
    [[ -d "$ICONS/$variant" ]] || continue

    # Colloid ships unused purple folder variants; remove them completely.
    find "$ICONS/$variant" \( -type f -o -type l \) -iname '*purple*' -delete 2>/dev/null || true

    while IFS= read -r f; do
        ln -sfn "$LAUNCHER" "$f"
    done < <(find "$ICONS/$variant" \( -type f -o -type l \) \
                  \( -name start-here.svg \
                  -o -name start-here-kde.svg \
                  -o -name start-here-kde-plasma.svg \) -print)

    # Colloid decorates Desktop/Documents/Downloads/Music/Pictures/Public/
    # Templates/Videos with a small symbol inside the folder. Point every
    # name for those folders (including aliases and -symbolic variants) at
    # the plain folder glyph in the same directory, so all home folders look
    # the same.
    while IFS= read -r -d '' f; do
        base="$(basename "$f")"
        name="${base%.svg}"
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
            |folder-videos|folder-video) ;;
            *) continue ;;
        esac

        dir="$(dirname "$f")"
        if [[ -f "$dir/folder.svg" ]]; then
            plain="folder.svg"
        elif [[ -f "$dir/folder-symbolic.svg" ]]; then
            plain="folder-symbolic.svg"
        else
            continue
        fi
        [[ "$base" == "$plain" ]] || ln -sfn "$plain" "$f"
    done < <(find "$ICONS/$variant" \( -type f -o -type l \) -name '*.svg' -print0)

    gtk-update-icon-cache -qf "$ICONS/$variant" >/dev/null 2>&1 || true
done

echo "Icons: pure Colloid ($THEME), plain grey folders, app-grid launcher"
