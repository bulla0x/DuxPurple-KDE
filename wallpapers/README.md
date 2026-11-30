# Wallpapers

All wallpapers start as 3840×2160 SVG sources and are rasterised by `build.py` /
`dux-purple.sh install` into `~/.local/share/wallpapers/DuxPurple/`. The 4K JPEGs keep the
fine grain of the original PNGs at a fraction of the size (~3.5 MB total instead
of ~54 MB). SVG sources stay in this directory; the JPEGs are generated assets.

| File | Mood |
| ---- | ---- |
| `dux-purple.jpg` | Default — flowing lavender silk ribbons on the Dux palette |
| `abandoned-station.jpg` | Foggy, empty platform with converging rails and a hanging lamp |
| `anime-sakura.jpg` | Anime-inspired torii gate, sunset sun and falling cherry blossoms |
| `nature-lake.jpg` | Starlit alpine lake, aurora ribbons, pine silhouettes and moonlight |

## Apply one

```bash
plasma-apply-wallpaperimage ~/.local/share/wallpapers/DuxPurple/anime-sakura.jpg
```

Replace the filename with whichever sample you want. The default wallpaper is
still applied by `dux-purple.sh install`; samples are extra.

## Edit

Edit the matching `*.svg`, then:

```bash
./dux-purple.sh setup
```

`build.py` prefers `ffmpeg` (or `vips`) for the JPEG conversion and falls back to
plain PNG when neither is installed. It also skips images that are newer than
their SVG source, so rebuilds stay quick.
