#!/usr/bin/env bash
# Install these dotfiles into $HOME.
#   ./install.sh            copy configs (existing files are backed up first)
#   ./install.sh --packages also install the needed packages with pacman
set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"
BACKUP="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"

PACKAGES=(hyprland waybar fuzzel dunst hyprlock hypridle hyprpaper mpvpaper matugen
  kitty yazi rmpc mpd cava btop flameshot grim slurp jq ffmpeg brightnessctl
  qt6ct breeze ttf-cascadia-code-nerd ttf-jetbrains-mono-nerd)

if [[ "${1:-}" == "--packages" ]]; then
  sudo pacman -S --needed "${PACKAGES[@]}"
  pacman -Si tty-clock >/dev/null 2>&1 && sudo pacman -S --needed tty-clock \
    || echo "tty-clock not in your repos: install it from the AUR (e.g. yay -S tty-clock)"
fi

cd "$REPO"
while IFS= read -r -d '' f; do
  rel="${f#./}"
  dest="$HOME/$rel"
  if [[ -e "$dest" ]] && ! cmp -s "$f" "$dest"; then
    mkdir -p "$BACKUP/$(dirname "$rel")"
    cp -p "$dest" "$BACKUP/$rel"
  fi
  mkdir -p "$(dirname "$dest")"
  cp -p "$f" "$dest"
  # These files were written for user "ata"; point them at this user's home
  [[ "$HOME" != "/home/ata" ]] && sed -i "s|/home/ata|$HOME|g" "$dest"
done < <(find .config .local -type f -print0)

chmod +x "$HOME"/.config/hypr/Scripts/*.sh
mkdir -p "$HOME/.local/state/mpd" "$HOME/.config/mpd/playlists" "$HOME/Pictures/Wallpapers" "$HOME/Videos/LiveWallpapers"
systemctl --user enable --now mpd.service 2>/dev/null || true

[[ -d "$BACKUP" ]] && echo "Old files backed up to: $BACKUP"
cat <<'EOF'
Done.
Next:
  1. Put wallpapers in ~/Pictures/Wallpapers (videos in ~/Videos/LiveWallpapers)
  2. Check screen names with `hyprctl monitors` and fix the monitor rules in ~/.config/hypr/hyprland.lua
  3. Log in to Hyprland and press Super+Alt+Right once to generate the colors
EOF
