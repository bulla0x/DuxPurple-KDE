#!/usr/bin/env bash
# Dux Purple — one script for build, install, SDDM, blur and uninstall.
# Usage: ./dux-purple.sh <command> [options]
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
SELF="$SRC/dux-purple.sh"

usage() {
    cat <<EOF
Dux Purple — all-in-one manager

Usage:
  ./dux-purple.sh setup [--no-icons] [--blur|--no-blur]
      Regenerate assets, install into $DATA, then install SDDM system-wide.
  ./dux-purple.sh build
      Regenerate colour schemes, SVGs, SDDM theme and raster wallpapers.
  ./dux-purple.sh install [--no-apply] [--no-icons] [--blur|--no-blur]
      Stage the user-local theme (no root needed).
  ./dux-purple.sh sddm [--no-apply] [--blur|--no-blur]
      Install the greeter into /usr/share/sddm/themes (asks for root).
  ./dux-purple.sh blur on|off|status
      Toggle the greeter wallpaper blur in installed themes.
  ./dux-purple.sh uninstall
      Remove the user-local theme and restore previous configs.

The old entry points (install.sh, install-sddm.sh, sddm-blur.sh, uninstall.sh)
are kept as thin wrappers around this script.
EOF
}

parse_common() {
    # Sets APPLY, SKIP_ICONS and BLUR for the caller.
    APPLY=1
    SKIP_ICONS=0
    BLUR=""
    local arg
    for arg in "$@"; do
        case "$arg" in
            --no-apply) APPLY=0 ;;
            --no-icons) SKIP_ICONS=1 ;;
            --blur) BLUR=on ;;
            --no-blur) BLUR=off ;;
            *) echo "Unknown option: $arg" >&2; exit 2 ;;
        esac
    done
}

blur_targets() {
    TARGETS=()
    [[ -f "$DATA/sddm/themes/DuxPurple/theme.conf" ]] \
        && TARGETS+=("$DATA/sddm/themes/DuxPurple/theme.conf")
    local system="$SDDM_THEME_ROOT/DuxPurple/theme.conf"
    [[ -f "$system" && -w "$system" ]] && TARGETS+=("$system")
    if [[ ${#TARGETS[@]} -eq 0 ]]; then
        echo "! No installed Dux Purple SDDM theme found."
        echo "  Run './dux-purple.sh install' or './dux-purple.sh sddm' first."
        exit 1
    fi
}

cmd_blur() {
    local mode="${1:-status}"
    case "$mode" in
        on|off|status) ;;
        *) echo "Usage: $0 blur on|off|status" >&2; exit 2 ;;
    esac
    SDDM_THEME_ROOT="${SDDM_THEME_ROOT:-/usr/share/sddm/themes}"
    blur_targets

    local conf value
    case "$mode" in
        on|off)
            [[ "$mode" == on ]] && value=true || value=false
            for conf in "${TARGETS[@]}"; do
                if grep -q '^blurBackground=' "$conf"; then
                    sed -i -E "s/^blurBackground=.*/blurBackground=$value/" "$conf"
                else
                    printf '\nblurBackground=%s\n' "$value" >> "$conf"
                fi
                echo ":: $conf -> blurBackground=$value"
            done
            echo ":: Restart SDDM or reboot to see the change"
            ;;
        status)
            for conf in "${TARGETS[@]}"; do
                value="$(grep -m1 '^blurBackground=' "$conf" | cut -d= -f2 || true)"
                echo "$conf: ${value:-true (default)}"
            done
            ;;
    esac
}

cmd_build() {
    echo ":: Regenerating Dux Purple assets"
    python3 "$SRC/build.py"
}

cmd_install() {
    parse_common "$@"
    echo ":: Installing Dux Purple into $DATA"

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

    cp -f "$SRC"/fastfetch/config.jsonc "$SRC"/fastfetch/*.py "$DATA/dux-purple/fastfetch/"
    for f in api-key.txt city.txt; do
        if [[ -f "$SRC/fastfetch/$f" ]]; then
            cp -f "$SRC/fastfetch/$f" "$DATA/dux-purple/fastfetch/$f"
        fi
    done

    rm -rf "$DATA/plasma/desktoptheme/dux-purple" \
           "$DATA/plasma/look-and-feel/dev.dux.purple"
    cp -r "$SRC/plasma/desktoptheme/dux-purple"      "$DATA/plasma/desktoptheme/"
    cp -r "$SRC/plasma/look-and-feel/dev.dux.purple" "$DATA/plasma/look-and-feel/"

    for name in dux-purple abandoned-station anime-sakura nature-lake; do
        rm -f "$DATA/wallpapers/DuxPurple/$name.png"
    done
    cp -f "$SRC"/wallpapers/*.jpg "$DATA/wallpapers/DuxPurple/" 2>/dev/null || true
    cp -f "$SRC"/wallpapers/*.png "$DATA/wallpapers/DuxPurple/" 2>/dev/null || true

    rm -rf "$DATA/sddm/themes/DuxPurple"
    cp -r "$SRC/sddm/DuxPurple" "$DATA/sddm/themes/"
    if [[ -n "$BLUR" ]]; then
        local old_root="${SDDM_THEME_ROOT:-/usr/share/sddm/themes}"
        SDDM_THEME_ROOT="$DATA/sddm" cmd_blur "$BLUR"
        SDDM_THEME_ROOT="$old_root"
    fi

    command -v kbuildsycoca6 >/dev/null \
        && kbuildsycoca6 --noincremental >/dev/null 2>&1 || true

    if [[ $APPLY -eq 1 ]]; then
        echo ":: Applying global theme"
        if command -v lookandfeeltool >/dev/null; then
            lookandfeeltool -a dev.dux.purple || true
        fi
        if command -v plasma-apply-wallpaperimage >/dev/null; then
            local wallpaper="$DATA/wallpapers/DuxPurple/dux-purple.jpg"
            [[ -f "$wallpaper" ]] || wallpaper="$DATA/wallpapers/DuxPurple/dux-purple.png"
            plasma-apply-wallpaperimage "$wallpaper" || true
        fi
        if command -v kwriteconfig6 >/dev/null; then
            echo ":: Selecting the Konsole profile with light blur"
            kwriteconfig6 --file konsolerc --group "Desktop Entry" \
                --key DefaultProfile DuxPurple-Blur.profile
            echo ":: Setting panel icon size to 32 px (tighter dock icons)"
            kwriteconfig6 --file kdeglobals --group Icons --key Panel 32
        fi

        local pshellrc="$HOME/.config/plasmashellrc"
        if [[ -f "$pshellrc" ]]; then
            echo ":: Setting panel thickness to 46 px"
            sed -i -E '/^\[PlasmaViews\]\[Panel [0-9]+\]\[Defaults\]$/,/^\[/{
                s/^thickness=.*/thickness=46/
            }' "$pshellrc"
        fi

        local bashrc="$HOME/.bashrc"
        touch "$bashrc"
        if ! grep -qF 'dux-purple.bash' "$bashrc"; then
            echo ":: Adding the bash prompt to $bashrc"
            cat >> "$bashrc" <<EOF
# >>> dux-purple bash >>>
source "$DATA/dux-purple/bash/dux-purple.bash"
# <<< dux-purple bash <<<
EOF
        fi

        local ff_dir="${XDG_CONFIG_HOME:-$HOME/.config}/fastfetch"
        install -d "$ff_dir"
        if [[ -f "$ff_dir/config.jsonc" && ! -f "$ff_dir/config.jsonc.dux-purple.bak" ]]; then
            echo ":: Backing up existing fastfetch config to $ff_dir/config.jsonc.dux-purple.bak"
            cp -p "$ff_dir/config.jsonc" "$ff_dir/config.jsonc.dux-purple.bak"
        fi
        echo ":: Installing the Dux Purple fastfetch config into $ff_dir"
        cp -f "$DATA/dux-purple/fastfetch/"*.py \
              "$DATA/dux-purple/fastfetch/config.jsonc" "$ff_dir/"
        for f in api-key.txt city.txt; do
            if [[ -f "$DATA/dux-purple/fastfetch/$f" ]]; then
                cp -f "$DATA/dux-purple/fastfetch/$f" "$ff_dir/$f"
            fi
        done
        [[ ! -f "$ff_dir/api-key.txt" ]] || chmod 600 "$ff_dir/api-key.txt"
    fi

    echo
    echo "Done. Dux Purple is available in:"
    echo "  System Settings → Appearance → Global Theme"
    echo "  System Settings → Colors        → Dux Purple"
    echo "  System Settings → Plasma Style  → Dux Purple"
    echo
    echo "Optional:"
    echo "  • ./dux-purple.sh sddm        — use it on the login screen (needs root)"
    echo "  • ./dux-purple.sh blur off    — crisp greeter wallpaper"
    echo "  • Panel edit mode: Floating + Adaptive opacity"
    echo "  • Desktop Effects → Blur for Konsole's blur profile"
}

cmd_sddm() {
    parse_common "$@"
    local theme=DuxPurple
    local theme_root="${SDDM_THEME_ROOT:-/usr/share/sddm/themes}"
    local conf_dir="${SDDM_CONF_DIR:-/etc/sddm.conf.d}"

    if [[ $EUID -ne 0 ]]; then
        if ! command -v sudo >/dev/null; then
            echo ":: This command needs root. Run it as root or install sudo." >&2
            exit 1
        fi
        echo ":: Root is required to install an SDDM theme — re-running with sudo"
        exec sudo -E "$SELF" sddm "$@"
    fi

    echo ":: Installing SDDM theme $theme into $theme_root"
    install -d "$theme_root/$theme" "$conf_dir"
    rm -rf "$theme_root/$theme"
    cp -r "$SRC/sddm/$theme/." "$theme_root/$theme/"
    if [[ -n "$BLUR" ]]; then
        SDDM_THEME_ROOT="$theme_root" cmd_blur "$BLUR"
    fi

    if [[ $APPLY -eq 1 ]]; then
        echo ":: Selecting $theme as the login screen theme"
        cp -f "$SRC/sddm/10-dux-purple.conf" "$conf_dir/10-dux-purple.conf"
    else
        echo ":: Installed without applying — pick it in"
        echo "   System Settings → Appearance → Login Screen (SDDM)"
    fi

    echo
    echo "Done. Preview before rebooting with:"
    echo "  sddm-greeter-qt6 --test-mode --theme $theme_root/$theme"
}

cmd_uninstall() {
    echo ":: Removing Dux Purple"

    local ff_dir="${XDG_CONFIG_HOME:-$HOME/.config}/fastfetch"
    if grep -qF 'Dux Purple — fastfetch' "$ff_dir/config.jsonc" 2>/dev/null; then
        echo ":: Removing Dux Purple fastfetch config"
        rm -f "$ff_dir/config.jsonc" "$ff_dir/osage.py" "$ff_dir/openweather.py"
        for f in api-key.txt city.txt; do
            if [[ -f "$ff_dir/$f" ]] && cmp -s "$ff_dir/$f" "$DATA/dux-purple/fastfetch/$f"; then
                rm -f "$ff_dir/$f"
            fi
        done
        if [[ -f "$ff_dir/config.jsonc.dux-purple.bak" ]]; then
            mv "$ff_dir/config.jsonc.dux-purple.bak" "$ff_dir/config.jsonc"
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
    while IFS= read -r -d '' f; do
        local name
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
    rm -f "$DATA/color-schemes/DuxPurple.colors" \
          "$DATA/konsole/DuxPurple.colors" \
          "$DATA/konsole/DuxPurple.colorscheme" \
          "$DATA/konsole/DuxPurple-Blur.colorscheme" \
          "$DATA/konsole/DuxPurple-Blur.profile"

    local bashrc="$HOME/.bashrc"
    [[ ! -f "$bashrc" ]] || sed -i '/^# >>> dux-purple bash >>>$/,/^# <<< dux-purple bash <<<$/d' "$bashrc"

    if command -v kwriteconfig6 >/dev/null; then
        local fallback
        fallback="$(find "$DATA/konsole" -maxdepth 1 -name '*.profile' ! -name 'DuxPurple*' -printf '%f\n' 2>/dev/null | head -1 || true)"
        [[ -z "$fallback" ]] || kwriteconfig6 --file konsolerc --group "Desktop Entry" --key DefaultProfile "$fallback"
    fi
    if command -v lookandfeeltool >/dev/null; then
        echo ":: Restoring Breeze Dark"
        lookandfeeltool -a org.kde.breezedark.desktop || true
    fi

    local sddm_root="${SDDM_THEME_ROOT:-/usr/share/sddm/themes}"
    local sddm_conf="${SDDM_CONF_DIR:-/etc/sddm.conf.d}"
    if [[ -d "$sddm_root/DuxPurple" && -w "$sddm_root" ]]; then
        echo ":: Removing system-wide SDDM theme"
        rm -rf "$sddm_root/DuxPurple"
    fi
    if [[ -f "$sddm_conf/10-dux-purple.conf" && -w "$sddm_conf" ]]; then
        echo ":: Removing SDDM config drop-in"
        rm -f "$sddm_conf/10-dux-purple.conf"
    fi
    if [[ -d "$sddm_root/DuxPurple" || -f "$sddm_conf/10-dux-purple.conf" ]]; then
        echo "  ! system SDDM files remain — remove them with sudo"
    fi

    command -v kbuildsycoca6 >/dev/null && kbuildsycoca6 --noincremental >/dev/null 2>&1 || true
    echo "Done."
}

cmd_setup() {
    local install_args=() sddm_args=() arg
    for arg in "$@"; do
        case "$arg" in
            --no-icons) install_args+=("$arg") ;;
            --no-apply) install_args+=("$arg"); sddm_args+=("$arg") ;;
            --blur|--no-blur) install_args+=("$arg"); sddm_args+=("$arg") ;;
            *) echo "Unknown option: $arg" >&2; exit 2 ;;
        esac
    done
    cmd_build
    cmd_install "${install_args[@]}"
    cmd_sddm "${sddm_args[@]}"
}

command_name="${1:-help}"
[[ $# -eq 0 ]] || shift

case "$command_name" in
    setup|all)     cmd_setup "$@" ;;
    build)         cmd_build "$@" ;;
    install)       cmd_install "$@" ;;
    sddm)          cmd_sddm "$@" ;;
    blur)          cmd_blur "$@" ;;
    uninstall)     cmd_uninstall "$@" ;;
    help|-h|--help) usage ;;
    *) echo "Unknown command: $command_name" >&2; usage >&2; exit 2 ;;
esac
