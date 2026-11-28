#!/usr/bin/env bash
# Finish the icon setup for Dux Purple.
#
# The icon theme itself is plain Colloid, installed as the Catppuccin scheme
# with grey folders (Colloid-Grey-Catppuccin-Dark). This script removes the
# older Papirus/hybrid experiment and installs a custom Catppuccin-grey
# sparkle icon as the application launcher glyph.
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
    gtk-update-icon-cache -qf "$ICONS/$variant" >/dev/null 2>&1 || true
done

echo "Icons: pure Colloid ($THEME), Catppuccin grey folders, app-grid launcher"
