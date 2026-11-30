# Icons for Dux Purple

Pure **Colloid**, no Papirus. The global theme selects
`Colloid-Grey-Catppuccin-Dark`: Colloid's **Catppuccin** folder scheme with the
**grey** folder colour, which suits the dark Plasma surfaces without adding
another palette on top.

## One-time setup (Arch)

```bash
git clone --depth 1 https://github.com/vinceliuice/Colloid-icon-theme.git
cd Colloid-icon-theme
./install.sh -s catppuccin -t grey -p -a
```

`-p` swaps the Apple logo for the KDE Plasma glyph and `-a` installs the
alternative file-manager/software-centre icons. The generated theme names are:

```
Colloid-Grey-Catppuccin
Colloid-Grey-Catppuccin-Dark      ← used by the global theme
Colloid-Grey-Catppuccin-Light
```

## Plain folder icons

Colloid draws a small symbol inside the standard user-folder icons (a page on
Documents, a down arrow on Downloads, a note on Music, and so on).
`./dux-purple.sh icons` replaces the icons for Desktop, Documents, Downloads, Music,
Pictures, Public, Templates and Videos — plus their aliases and `-symbolic`
variants — with symlinks to the plain `folder.svg` / `folder-symbolic.svg` in
each theme directory, so every folder in your home reads as the same grey
folder. This is applied to all three Catppuccin-grey variants.

## Launcher icon

`start-here-grid.svg` is a custom Catppuccin-grey app-grid icon — nine rounded
tiles in `#CDD6F4 → #7F849C` greys, with one mauve (`#CBA6F7 → #B49CFF`) tile
and a small white sparkle. It fills the whole canvas so the panel launcher is
the same visual weight as the other panel icons.

`./dux-purple.sh icons` symlinks it over **all** launcher glyph names
(`start-here`, `start-here-kde`, `start-here-kde-plasma`) in every variant.
Kickoff uses `start-here-kde`, which is why overriding only `start-here.svg`
left the launcher looking small.

```bash
./dux-purple.sh icons     # rebuild launcher + plain-folder overrides
```

The script also removes leftovers from the earlier Papirus hybrid experiment
(`Papirus*`, `DuxPurple`, `Colloid-Purple*`) and deletes Colloid's unused purple
folder variants, so only the grey/Catppuccin folders remain.

## Reverting

`../dux-purple.sh uninstall` deletes the sparkle symlinks. Reinstalling Colloid restores
the stock launcher glyph.
