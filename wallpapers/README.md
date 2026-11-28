# Wallpapers

All wallpapers are generated as 3840×2160 SVG sources and rasterised by
`build.py` / `install.sh` into `~/.local/share/wallpapers/DuxPurple/`.

| File | Mood |
| ---- | ---- |
| `dux-purple.png` | Default — flowing lavender silk ribbons on the Dux palette |
| `abandoned-station.png` | Foggy, empty platform with converging rails and a hanging lamp |
| `anime-sakura.png` | Anime-inspired torii gate, sunset sun and falling cherry blossoms |
| `nature-lake.png` | Starlit alpine lake, aurora ribbons, pine silhouettes and moonlight |

## Apply one

```bash
plasma-apply-wallpaperimage ~/.local/share/wallpapers/DuxPurple/anime-sakura.png
```

Replace the filename with whichever sample you want. The default wallpaper is
still applied by `install.sh`; samples are extra.

## Edit

Edit the matching `*.svg`, then:

```bash
python3 build.py && ./install.sh
```
