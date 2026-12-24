# omarchy-lite

[Omarchy](https://omarchy.org)'s themes and Neovim setup on a
[niri](https://github.com/YaLTeR/niri) + DMS (DankMaterialShell / Dux Modular Shell)
desktop. No Hyprland, no Omarchy install.

![The theme picker in the DMS bar](docs/picker.png)

Click a theme and the whole desktop follows: niri, the DMS bar and popouts,
wallpaper, foot, Ghostty, kitty, btop, tmux, VS Code and Neovim. Open terminals
change colour in place.

## Install

You need git, bash, jq, gawk and Python 3.11 or newer.

```sh
git clone https://github.com/jstamagal/omarchy-lite ~/.local/share/scripts/omarchy-lite
~/.local/share/scripts/omarchy-lite/omarchy-lite install
```

Keep the clone where it is; the install links to it. For most wallpapers DMS
also needs Qt's WebP support (`qt6-imageformats` on Arch).

**What it changes**

- **DMS look.** You get a frosted-glass bar, dock and popouts. Your widgets stay.
- **DMS stops recolouring other programs.** Its matugen templates are turned off
  and the colour files it left in kitty, Ghostty, GTK, niri and Neovim are moved
  to the trash.
- **niri look.** Blur, rounded corners, gaps and animations come from
  `templates/niri.kdl.tpl`. If your niri does not support them, only the border
  colours are used.
- **Neovim.** An existing config that is not Omarchy's is renamed to
  `nvim.before-omarchy-lite.<time>`. Use `--no-nvim` to leave Neovim alone.
- **One marked block** in each of `config.kdl`, `foot.ini`, Ghostty's `config`,
  `kitty.conf`, `.zshrc` and `.bashrc`.

## Use

Click the palette button on the bar to pick a theme. Right-click it for the
next wallpaper. Or from a terminal:

| Command | Does |
|---|---|
| `omarchy-lite set tokyo-night` | switch theme |
| `omarchy-lite list` | list themes |
| `omarchy-lite next` | next wallpaper, remembered per theme; the last one is the pattern DMS draws in the theme's colours |
| `omarchy-lite glass 70` | terminal opacity in percent, kept separately for dark and light themes |
| `omarchy-lite update` | pull the newest Omarchy themes and Neovim setup |
| `omarchy-lite uninstall` | restore the DMS settings and remove the blocks; Neovim stays |

To open the picker with a key, add this to niri's `binds`:

```kdl
Mod+Alt+T { spawn "dms" "ipc" "call" "widget" "toggle" "omarchyThemes"; }
```

**Your own themes** go in `~/.config/omarchy/themes/<name>/`, in Omarchy's format;
a `colors.toml` is enough. Add
`blur_saturation = "1.1"` there to mute the wallpaper behind the glass (default 1.35). Extra wallpapers go in
`~/.config/omarchy/backgrounds/<theme>/`.

**Theme something else** with Omarchy's own hooks: bash files in
`~/.config/omarchy/hooks/theme-set.d/` run after each switch, with the theme's
name as `$1`. The palette is in `~/.local/state/omarchy/current/theme/colors.toml`.

## How it works

Omarchy's `omarchy-theme-set` runs unmodified from a git checkout in its headless
mode, which renders a theme's files and touches no desktop. The templates in
`templates/` use Omarchy's own override folder to add niri and DMS. Each theme's
Hyprland border, gradient included, is translated to a niri focus ring. Then
`omarchy-lite` tells the running programs to reload. The DMS plugin is only a
button for that command.

The downloads live in `~/.local/share/omarchy-lite`.

## Limits

- Tested on Arch (CachyOS) with niri 26.04 and DMS 2.1.2.
- The browser, boot splash, app icons and lock screen are not themed.
- GTK apps follow light and dark, not the palette.
- `uninstall` does not put back the DMS colour files; they are in the trash.

## Tests

```sh
XDG_RUNTIME_DIR=$(mktemp -d) python3 -m unittest discover tests
```

Renders every theme in a throwaway home and checks the results with niri and foot.

## License

MIT. Omarchy and the other projects this downloads keep their own licenses; see
[THIRD_PARTY.md](THIRD_PARTY.md). Unofficial, and not affiliated with Omarchy.
