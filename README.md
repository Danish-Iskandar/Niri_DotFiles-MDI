# Niri Dotfiles

My Fedora + [niri](https://github.com/YaLTeR/niri) + [Noctalia](https://github.com/noctalia-dev/noctalia-shell) setup.

- **Machine:** ASUS TUF laptop, 1080p @ 144 Hz
- **OS:** Fedora 45
- **Compositor:** niri 26.04
- **Shell / bar:** Noctalia 5.6.0
- **Terminal:** kitty
- **Shell:** fish
- **Fetch:** fastfetch

## Screenshots

![Desktop: fastfetch, ASCII art and an audio visualizer tiled in niri](screenshots/desktop.png)

![Noctalia control center](screenshots/control-center.png)

<details>
<summary>Keybind cheatsheet</summary>

![niri keybinds](niri/.config/niri/keybinds.png)

</details>

## Extra keybinds

These are on the cheatsheet too. Each one runs a script from `niri/scripts/`.

| Keys           | What it does |
|----------------|--------------|
| `Mod+E`        | Open the Luciole file manager, or jump to its window if it's already open |
| `Mod+P`        | Display menu like Windows' Win+P: laptop only, monitor only, or both (`display-mode.sh`) |
| `Mod+Ctrl+P`   | Turn "closing the lid won't sleep" on or off (`lid-awake-toggle.sh`) |

- `display-mode.sh` also works from a terminal: `display-mode.sh laptop`, `monitor` or `both`. The choice is undone when niri restarts or reloads its config.
- The lid toggle needs no root. It holds a `systemd-inhibit` lock on the lid switch, which ends when you log out or reboot. Sleeping after idle time and the Sleep button still work.

## Contents

| Package     | Installs to             | What's inside                                   |
|-------------|-------------------------|-------------------------------------------------|
| `niri`      | `~/.config/niri`        | `config.kdl`, keybind cheatsheet, helper scripts |
| `noctalia`  | `~/.config/noctalia`    | `config.toml`                                   |
| `kitty`     | `~/.config/kitty`       | `kitty.conf` (cursor trail, transparency), Noctalia color theme |
| `fish`      | `~/.config/fish`        | `config.fish`, prompt, greeting, functions      |
| `fastfetch` | `~/.config/fastfetch`   | boxed layout configs, shark logos               |

## Requirements

- niri, Noctalia, kitty, fish, fastfetch
- A [Nerd Font](https://www.nerdfonts.com/) (for fastfetch / prompt icons)
- Python 3 (for `niri/scripts/fill-empty-workspace.py`)
- jq (for `focus-or-launch.sh`), fuzzel (for the `Mod+P` display menu), `notify-send` (for the lid toggle's notifications)
- GNU Stow

## Install

Each top-level folder is a [GNU Stow](https://www.gnu.org/software/stow/) package that mirrors `$HOME`.

```sh
sudo dnf install stow git
git clone https://github.com/Danish-Iskandar/Niri_DotFiles-MDI ~/dotfiles
cd ~/dotfiles
stow niri noctalia kitty fish fastfetch   # or just the ones you want
```

Back up or remove any existing `~/.config/<app>` folder first, otherwise stow will refuse to overwrite it.

## Notes

- `niri/config.kdl` uses absolute paths under `/home/danish/`. Change them if your username is different.
- Noctalia's wallpaper points to `~/Pictures/Backgrounds/02. Green Lush.png`, which isn't included in this repo.
- Browser/Spotify keybinds launch the Flatpak versions (Zen Browser, Spotify).
- `display-mode.sh` names the outputs `eDP-1` (laptop) and `HDMI-A-1` (external). Run `niri msg outputs` and edit the two variables at the top of the script if yours are different.

## Updating

The files in `~/.config` are symlinks into this repo, so edits are tracked automatically:

```sh
cd ~/dotfiles && git add -A && git commit -m "tweak" && git push
```
