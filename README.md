# Dux Purple — KDE Plasma 6 Global Theme

A Material You (Material Design 3) dark global theme for **KDE Plasma 6.8**, built
around the exact **"Purple" palette from Dux Shell** (the niri/hyprland shell,
formerly DankMaterialShell).

![Preview](plasma/look-and-feel/dev.dux.purple/contents/previews/fullscreenpreview.jpg)

*Plasma global theme preview. [SDDM greeter preview](sddm/DuxPurple/preview.png).*

## Palette

Straight from `quickshell/Common/StockThemes.js` → `DARK.purple`:

| Role                | Hex       |
| ------------------- | --------- |
| Primary             | `#D0BCFF` |
| Primary container   | `#4F378B` |
| Secondary           | `#CCC2DC` |
| Surface / background| `#141218` |
| Surface container   | `#211F24` |
| Surface high        | `#2B292F` |
| Surface highest     | `#36343A` |
| Outline             | `#948F99` |
| On surface          | `#E6E0E9` |

Everything else (buttons, headers, tooltips, selections, links, terminal ANSI
colors) is derived from those roles so the whole desktop stays on-palette.

## What you get

| Component | Details |
| --------- | ------- |
| **Global theme** | `Dux Purple` — applies colours, Plasma style, icons, cursor, decoration and splash in one click |
| **Colour scheme** | `Dux Purple` — full KDE scheme (Window, View, Button, Header, Selection, Tooltip, Complementary, WM) |
| **Plasma style** | `Dux Purple` — nine-slice rounded surfaces (14 px panel, 16 px popups, 12 px tooltips), translucent with adaptive transparency |
| **Splash screen** | `Dux Purple` — dark Material glow, gradient "D" monogram, purple spinner |
| **SDDM theme** | `DuxPurple` — matching greeter with aurora wallpaper, centered bold clock, rounded password card with a plain username field, session/power controls |
| **Wallpaper** | 3840×2160 procedural aurora (JPEG, ~3.5 MB total), generated from the same palette |
| **Konsole schemes** | `Dux Purple` (solid) and `Dux Purple (Light Blur)` — matching ANSI palette; the blur scheme uses 88 % opacity + Konsole's native `Blur=true` |
| **Window decoration** | Breeze (Tiny borders) — follows the scheme, so the titlebar is the same `#1A181E` |
| **Icons** | `Colloid-Grey-Catppuccin-Dark` — plain Colloid with unmarked Catppuccin grey folders (no overlay symbols on Desktop/Documents/Downloads/etc.) and a custom full-size Catppuccin-grey app-grid launcher (see [icons/README.md](icons/README.md)) |
| **Bash prompt** | `Dux Purple` — two-line Catppuccin prompt with git status, Mocha `ls` colours and man-page colours |
| **Fastfetch** | `Dux Purple` — gradient D monogram, sectioned system/hardware/extras cards, palette swatches; installed to `~/.config/fastfetch` |
| **Cursor** | Breeze cursors |

## Install

One script does everything — `dux-purple.sh`:

```bash
cd ~/DuxPurple-KDE
./dux-purple.sh setup            # build + user install + system SDDM + select
```

`setup` is **interactive**: it regenerates assets, then asks yes/no for every
feature — apply to Plasma, set wallpaper, Konsole profile, panel tightening,
bash prompt, fastfetch, icon finishing, SDDM login screen and **login-screen
wallpaper blur**. Add `--non-interactive` (or `--yes`) to accept defaults.
Run just parts of it:

```bash
./dux-purple.sh build            # regenerate assets only
./dux-purple.sh install          # user-local Plasma theme, no root
./dux-purple.sh install --no-apply
./dux-purple.sh sddm             # system-wide SDDM greeter, needs root
./dux-purple.sh blur off         # crisp greeter wallpaper
./dux-purple.sh uninstall        # remove it again
```

`install` copies everything into `~/.local/share`, applies the global theme and
sets the wallpaper; `--no-apply` only stages the files. `--no-icons` skips the
(comparatively slow) icon-finishing pass on reinstalls. Then pick the theme in
**System Settings → Appearance → Global Theme**. `setup` accepts
`--non-interactive`, `--no-build`, `--no-apply`, `--no-icons`, `--no-wallpaper`,
`--no-konsole`, `--no-panel`, `--no-bash`, `--no-fastfetch`, `--no-sddm`,
`--blur` / `--no-blur`. `dux-purple.sh` is the only shell script.

## SDDM login screen

The matching greeter lives in [`sddm/DuxPurple`](sddm/DuxPurple).
`dux-purple.sh install` stages it in `~/.local/share/sddm/themes` (useful for
testing), but SDDM only reads `/usr/share/sddm/themes`. **Selecting the staged
theme in System Settings before doing the system-wide install will silently fall
back to Breeze**, so make it the active login screen with:

```bash
./dux-purple.sh install       # install the theme files locally (if not done yet)
sudo ./dux-purple.sh sddm     # system-wide install + select it
```

`sddm` copies the theme to `/usr/share/sddm/themes/DuxPurple` and writes
`/etc/sddm.conf.d/10-dux-purple.conf` with `[Theme] Current=DuxPurple`. Use
`--no-apply` to install without switching the active theme. Preview it without
logging out:

```bash
sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/DuxPurple
# (use plain `sddm-greeter` instead if your distro builds SDDM with Qt5)
```

Remove it with `sudo ./dux-purple.sh uninstall` (it only deletes its own drop-in
and theme directory).

> **Wayland note:** SDDM is the *login* screen. On Plasma Wayland the *lock*
> screen is drawn by kscreenlocker, not SDDM — it follows the global theme's
> colour scheme and wallpaper, which `dux-purple.sh install` already applies. On X11,
> SDDM handles both and this theme covers both.

Colours, background, clock format, power buttons and card translucency are
editable in `sddm/DuxPurple/theme.conf` without touching QML. The greeter uses
a plain username field — the old avatar picker and logo were removed.

### Wallpaper blur

The background is blurred at runtime by default. `blurBackground=false` keeps
the crisp image, and `backgroundBlur=14` sets the blur radius in reference
pixels. `setup`, `install` and `sddm` accept `--blur` / `--no-blur` when
copying the theme:

```bash
./dux-purple.sh install --no-blur      # staged copy, crisp wallpaper
sudo ./dux-purple.sh sddm --blur       # system-wide copy, blurred wallpaper
```

To switch an already-installed theme without reinstalling, use `blur` (it
updates the staged and/or system-wide `theme.conf`):

```bash
./dux-purple.sh blur off      # crisp
./dux-purple.sh blur on       # blurred
./dux-purple.sh blur status   # show current values
```

Restart SDDM or reboot for the change to appear.

## Bash prompt

A two-line Catppuccin-Mocha prompt is installed to
`~/.local/share/dux-purple/bash/` and sourced from `~/.bashrc`:

```
╭─[user@host]─[~/DuxPurple-KDE]─[git:main ✓]
╰─ ❯
```

- `#CBA6F7` user and prompt arrow, `#89B4FA` host, `#CDD6F4` path
- git branch in green when clean, yellow with `*` when dirty
- Mocha `ls` colours (`bash/dircolors`), coloured man pages and grep matches

Open a new terminal, or run `source ~/.bashrc`, to activate it.

## Fastfetch

[`fastfetch/config.jsonc`](fastfetch/config.jsonc) is the same palette as the
desktop: gradient D monogram, `◆ SYSTEM / HARDWARE / EXTRAS` sections, bar
modules and a palette row. `./dux-purple.sh install` backs up an existing `config.jsonc`
to `config.jsonc.dux-purple.bak`, then installs the config and two helper
scripts into `${XDG_CONFIG_HOME:-$HOME/.config}/fastfetch`. Use `--no-apply`
to stage the files without replacing your active config.

![Fastfetch preview](fastfetch/preview.png)

*Fastfetch with the Dux Purple palette — gradient monogram, sectioned cards and
palette row.*

The weather row needs an [OpenWeather API key](https://openweathermap.org/api).
Keep it out of git by replacing the placeholder text in
`fastfetch/api-key.txt` before installing (gitignored, copied to the config
dir with mode `600`), or export `OPENWEATHER_API_KEY` yourself. Do the same in
`fastfetch/city.txt` to pin the location as a city name or `Name:lat,lon`;
with no city the script geolocates your public IP. Placeholders are treated as
unset. `FASTFETCH_SHOW_CITY=1` adds the city label to the output. The `OS AGE`
row uses root birth time, falling back to the oldest `pacman` transaction.

See [fastfetch/README.md](fastfetch/README.md) for module/palette details.

## Recommended extras (one-time)

The installer sets the panel icon size to **32 px** and panel thickness to
**46 px**, which keeps the dock icons close together. These remaining layout
choices are intentionally *not* forced:

1. **Floating pill panel** — right-click the panel → *Enter Edit Mode* →
   *More Options* → set **Floating** and **Adaptive** opacity. The panel
   background is already drawn with 14 px rounded corners, so floating mode
   gives you the Dux-style detached bar.
2. **Blur** — *System Settings → Desktop Effects → Blur* (enable). Together with
   adaptive transparency this gives the frosted Dux look.
3. **Konsole** — the `Dux Purple (Light Blur)` profile is selected automatically. Enable *Desktop Effects → Blur*; to adjust the frosted look, use *Settings → Edit Current Profile → Appearance → Transparency*.
4. **Accent colour** — *System Settings → Colors → Options → Accent colour*:
   pick **Custom → `#D0BCFF`** if you want the lavender accent on window
   buttons and focus rings (Plasma already derives it from the scheme on 6.8).
5. **Fastfetch** — put your OpenWeather key in `fastfetch/api-key.txt` (or
   export it) and run `./dux-purple.sh install` to replace your active config.

## Uninstall

```bash
./dux-purple.sh uninstall
```

Then re-apply `Breeze Dark` from *System Settings → Global Theme*. The
uninstaller also restores your previous `fastfetch/config.jsonc` from its
`.dux-purple.bak` copy (if one was made).

## Customising

Everything is generated from `build.py` — edit the `P = {...}` palette at the
top, run `./dux-purple.sh setup` (which calls `build.py`), and the colour scheme, Plasma SVGs,
splash, Konsole scheme, SDDM theme and wallpaper source are all regenerated
consistently. The SDDM background is re-rendered at 1920×1080 so the greeter
stays light. Desktop wallpapers are encoded as 4K JPEG (`q:v 2`) so the grain
survives without the ~12 MB-per-image PNG cost; `build.py` skips assets that are
newer than their SVG source. The greeter preview at
`sddm/DuxPurple/preview.png` is rendered from the current QML; the image at the
top of this README is the Plasma global-theme preview. The bash prompt and the
static fastfetch config live in their own folders (`bash/`, `fastfetch/`) and
are copied verbatim by the installer; change the hex values there if you change
`P`.

Useful knobs in `build.py`:

- `frame_svg(..., r, opacity, highlight_height)` — corner radius, translucency
  and top-highlight thickness of popups and tooltips (per variant:
  `widgets`, `translucent`, `opaque`, `solid`).
- `wallpaper_svg()` — wallpaper composition.
- `color_scheme()` — KDE colour role mapping.
- `sddm_main_qml()` / `sddm_theme_conf()` — greeter layout, palette and options.

## Compatibility

- Plasma **6.8.x** (developed and verified on 6.8.3, KWin 6.8.3, Wayland).
- Uses `KPackageStructure: Plasma/LookAndFeel`, `X-Plasma-API: 5.0` for the
  desktop theme — the same metadata format as the stock Breeze packages.
- Falls back to Breeze for any SVG not overridden, so third-party plasmoids
  keep working.
- No third-party dependencies, no compiled components, no Qt/Kvantum patches.

## Credits

Colour palette: [Dux Shell](https://duxlabs.dev) (Material You "Purple" preset).
Icons: [Colloid](https://github.com/vinceliuice/Colloid-icon-theme) by vinceliuice
(Catppuccin grey variant, with a custom app-grid launcher — see
[icons/README.md](icons/README.md)).
Built on Breeze by the KDE Visual Design Group. Licensed GPL-3.0-or-later.
