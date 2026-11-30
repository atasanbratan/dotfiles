# Desktop setup (Hyprland + keyboard/TUI)

Arch Linux, Hyprland (Lua config), Waybar, fuzzel, dunst, hyprlock, kitty, yazi, rmpc.
Colors are generated from the current wallpaper by **matugen**.

## Install

```sh
git clone https://github.com/atasanbratan/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh --packages   # or ./install.sh to copy configs only
```

`install.sh` copies everything into `$HOME` (existing files are backed up to
`~/.dotfiles-backup-<date>`), replaces `/home/ata` with your home folder, and enables mpd.
Then check the "Adjust on the new machine" section below.

## Update

```sh
cd ~/dotfiles && ./sync.sh            # copy changed configs from $HOME, check, commit, push
./sync.sh --dry-run                   # only show what changed
./sync.sh --add .config/foo/bar.conf  # start tracking a new file
```

Before committing, `sync.sh` runs `hypr-lint`, which finds old Hyprland command formats,
and scans the changes for private data (keys, logins, emails, IP addresses).
Helpers in `.local/bin`: `hypr-lint`, and `hl-ls hl.dsp.window`, which lists Hyprland Lua names.

---

## Files

### Hyprland (windows, keys, look) — `~/.config/hypr/`

| File | What it holds |
|---|---|
| `hyprland.lua` | HDMI mirroring, borders, gaps, animations, blur off, start-up apps, `Super+D/L/T/O/E` keys |
| `user.lua` | `Print`, `Super+Shift+M/C`, wallpaper keys, other personal keybinds and window rules |
| `startup.conf` | Old hyprlang file (Caelestia line commented out); not loaded |
| `hyprlock.conf` | Lock screen |
| `hyprpaper.conf` | Wallpaper (hyprpaper 0.8 block format) |
| `Scripts/wallpaper.sh` | Wallpaper switching (images + live videos) and color generation |
| `Scripts/clock-cava.sh` | Toggle tty-clock + cava |
| `Scripts/ws-anim.sh` | Try workspace-switch animations live (fuzzel list); saved one is bouncy slide in `hyprland.lua` |

### Bar, launcher, notifications, terminal

- `~/.config/waybar/config.jsonc`, `~/.config/waybar/style.css`
- `~/.config/fuzzel/fuzzel.ini`
- `~/.config/dunst/dunstrc`
- `~/.config/kitty/kitty.conf` (transparency `background_opacity 0.55`, padding)

### Wallpaper-based colors

- `~/.config/matugen/config.toml`
- `~/.config/matugen/templates/` (hyprland, waybar, kitty, fuzzel, dunst, rmpc, hyprlock, cava)

### Music

- `~/.config/rmpc/` (config + themes)
- `~/.config/mpd/mpd.conf` (music folder `~/Music`, socket `~/.local/state/mpd/socket`)
- `~/.config/cava/config`

### Other apps

- `~/.config/flameshot/flameshot.ini` (grim adapter for Wayland)
- Dolphin / Qt colors:
  - `~/.config/qt6ct/qt6ct.conf`, `~/.config/qt6ct/colors/onedark-orange.conf`
  - `~/.config/kdeglobals`
  - `~/.local/share/color-schemes/OneDarkOrange.colors`

### Generated automatically (no need to copy)

Rewritten on every wallpaper change by `Scripts/wallpaper.sh` → matugen:

- `hypr/colors.lua`, `hypr/hyprlock-colors.conf`, `hypr/wallpaper.current`
- `waybar/colors.css`
- `kitty/current-theme.conf`
- `fuzzel/colors.ini`
- `dunst/dunstrc.d/50-colors.conf`
- `rmpc/themes/matugen.ron`
- `cava/config` (from `matugen/templates/cava.conf`)

---

## Packages

```sh
sudo pacman -S hyprland waybar fuzzel dunst hyprlock hypridle hyprpaper mpvpaper matugen \
  kitty yazi rmpc mpd cava btop flameshot grim slurp jq ffmpeg brightnessctl \
  qt6ct breeze ttf-cascadia-code-nerd ttf-jetbrains-mono-nerd
```

Also:

- `tty-clock` (from chaotic-aur)
- `systemctl --user enable --now mpd`

---

## Keys

| Key | Action |
|---|---|
| `Super+H` | Keybind cheatsheet (all keys, grouped) |
| `Super+D` | Launcher (fuzzel) |
| `Super+E` | File manager (yazi) |
| `Super+L` | Lock screen |
| `Super+T` | Network (nmtui-go) |
| `Super+O` / `Super+Shift+O` | Show last notification / dismiss all |
| `Super+W` | Float / tile window |
| `Super+Shift+W` | Hide/show bar |
| `Super+Shift+M` | Music (rmpc) |
| `Super+Shift+C` | Toggle clock + visualizer |
| `Super+Alt+→` / `←` / `↑` | Next / previous / random wallpaper |
| `Super+Alt+W` | Pick wallpaper by name |
| `Print` or `Super+Shift+S` | Flameshot |

---

## Adjust on the new machine

- **Username:** some files contain `/home/ata/...`. If the username is different, replace it:
  ```sh
  cd ~/.config && grep -rl /home/ata hypr waybar fuzzel dunst kitty matugen rmpc mpd cava qt6ct \
    | xargs -r sed -i "s|/home/ata|$HOME|g"
  ```
- **Screen names:** `eDP-1` and `HDMI-A-1` are this laptop's. Check with `hyprctl monitors`
  and update the monitor rules in `hypr/hyprland.lua`.
- **Not part of the config, copy separately:**
  - Wallpapers: `~/Pictures/Wallpapers`, `~/Videos/LiveWallpapers`
  - `/usr/local/bin/nmtui-go` (Wi-Fi TUI)
- After copying, pick a wallpaper once (`Super+Alt+→`) to generate all the color files.

## Notes

- Hyprland 0.57 uses a Lua config: runtime changes go through `hyprctl eval '<lua>'`
  (`hyprctl keyword ...` and `hyprctl dispatch exec ...` don't work).
- kitty only applies transparency to newly opened windows.
- matugen runs with `-m dark -t scheme-content --prefer saturation`.
