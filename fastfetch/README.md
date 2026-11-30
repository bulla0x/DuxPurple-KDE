# Dux Purple — fastfetch

A fastfetch config matching the rest of the theme: purple gradient monogram,
`◆` section dividers, arrow separators and Material You colours sampled from
`dux-purple.png` / `DuxPurple-Blur.colorscheme`.

![Fastfetch preview](preview.png)

## Install

```bash
./dux-purple.sh install   # from the repo root
fastfetch                    # see it
```

The installer stages `config.jsonc`, `osage.py` and `openweather.py` in
`~/.local/share/dux-purple/fastfetch`. With apply enabled it backs up any
existing `~/.config/fastfetch/config.jsonc` to
`config.jsonc.dux-purple.bak` and copies the staged files into
`${XDG_CONFIG_HOME:-$HOME/.config}/fastfetch`. `./dux-purple.sh install --no-apply`
only stages them.

`./dux-purple.sh uninstall` removes the files carrying the Dux Purple header and restores
the backup.

## Palette

| Role | Hex |
| ---- | --- |
| Accent / elapsed bar | `#D0BCFF` |
| Light title / OS | `#EADDFF` |
| Gradient ramp | `#EADDFF → #D0BCFF → #C6B2F5 → #B39DDB → #9E87D0 → #7E67B8 → #665790` |
| Keys / separators | `#948F99` / `#665790` |
| Values | `#E6E0E9` |
| Bar background | `#4A4458` |

Keys are padded in each module and `display.key.width` is `14` so the `→`
separators line up and values start in one column.

## Modules

- **SYSTEM** — OS, kernel, uptime, OS age, DE, WM, terminal, shell, theme,
  display.
- **HARDWARE** — CPU, GPU, memory + bar, zram/swap + bar, root disk + bar.
- **EXTRAS** — installed packages, wallpaper name, weather, local time and a
  colour palette row.

`osage.py` reports time since install using the root filesystem birth time,
falling back to the oldest `pacman.log` transaction.

## Weather (optional)

The weather row calls `openweather.py`. It needs an
[OpenWeather API key](https://openweathermap.org/api) from either:

```bash
export OPENWEATHER_API_KEY=your_key_here
# or, before running dux-purple.sh install:
echo your_key_here > fastfetch/api-key.txt
```

`fastfetch/api-key.txt` and `fastfetch/city.txt` are gitignored and copied to
the config dir by the installer (the key file is mode `600`). Both start with
placeholder text — replace `enter your openweather api key here` and
`enter your city name here` with your own values; the placeholders are treated
as unset. Pin a city with a name or `Name:lat,lon` in `city.txt`, via
`FASTFETCH_CITY`, or as an argument to the script in `config.jsonc`. With no
city, the script geolocates the machine's public IP through ipinfo.io. Cities
missing from OpenWeather's name lookup can be added to `CITIES` in
`openweather.py`. The city label is hidden unless `FASTFETCH_SHOW_CITY=1`.
Successful lookups are cached in `$XDG_CACHE_HOME/dux-purple/weather.json` for
10 minutes, so opening a new shell does not re-query the network each time.

Requires `fastfetch` ≥ 2.x and `python3`; network access is only used by the
weather module.
