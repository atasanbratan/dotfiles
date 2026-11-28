#!/usr/bin/env bash
# Change wallpaper. Images (~/Pictures/Wallpapers) use hyprpaper, videos (~/Videos/LiveWallpapers) use mpvpaper.
# Usage: wallpaper.sh next|prev|random|pick|restore
# The choice is remembered (wallpaper.current) and used for hyprlock too.

DIR="$HOME/Pictures/Wallpapers"
LIVE="$HOME/Videos/LiveWallpapers"
STATE="$HOME/.config/hypr/wallpaper.current"
PAPER_CONF="$HOME/.config/hypr/hyprpaper.conf"
LOCK_CONF="$HOME/.config/hypr/hyprlock.conf"
FRAME="$HOME/.cache/hypr/live-frame.jpg"

mapfile -t walls < <(
  find "$DIR" -maxdepth 1 -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) | sort
  find "$LIVE" -maxdepth 1 -type f \( -iname '*.mp4' -o -iname '*.webm' -o -iname '*.mkv' \) 2>/dev/null | sort)
(( ${#walls[@]} )) || { notify-send "Wallpaper" "No wallpapers in $DIR"; exit 1; }

current=$(cat "$STATE" 2>/dev/null)
[[ -f "$current" ]] || current=$(sed -n 's/^\s*path\s*=\s*//p' "$PAPER_CONF" | head -1)
idx=0
for i in "${!walls[@]}"; do [[ "${walls[$i]}" == "$current" ]] && idx=$i; done
n=${#walls[@]}

is_video() { [[ "${1,,}" =~ \.(mp4|webm|mkv)$ ]]; }

case "${1:-next}" in
  next)    new="${walls[$(( (idx + 1) % n ))]}" ;;
  prev)    new="${walls[$(( (idx - 1 + n) % n ))]}" ;;
  random)  new="${walls[$(( RANDOM % n ))]}" ;;
  restore) new="$current"; [[ -f "$new" ]] || new="${walls[0]}" ;;
  pick)
    # Show images by name, videos as "Live/<name>"
    name=$(for w in "${walls[@]}"; do
             if [[ "$w" == "$LIVE"/* ]]; then echo "Live/${w##*/}"; else echo "${w##*/}"; fi
           done | fuzzel --dmenu --prompt "wallpaper > ") || exit 0
    [[ -n "$name" ]] || exit 0
    if [[ "$name" == Live/* ]]; then new="$LIVE/${name#Live/}"; else new="$DIR/$name"; fi ;;
  *) echo "usage: $0 next|prev|random|pick|restore"; exit 1 ;;
esac

echo "$new" > "$STATE"

if is_video "$new"; then
  # Live wallpaper: stop hyprpaper (it hides mpvpaper), play video on every non-mirrored output
  pkill -x hyprpaper; pkill -x mpvpaper; sleep 0.3
  for out in $(hyprctl monitors -j | jq -r '.[] | select(.mirrorOf == "none") | .name'); do
    setsid mpvpaper -p -o "no-audio loop panscan=1.0" "$out" "$new" >/dev/null 2>&1 &
  done
  # Still frame for the lock screen
  mkdir -p "${FRAME%/*}"
  ffmpeg -y -loglevel error -ss 2 -i "$new" -frames:v 1 "$FRAME" && lockbg="$FRAME"
else
  pkill -x mpvpaper
  sed -i "s|^\(\s*path\s*=\s*\).*|\1$new|" "$PAPER_CONF"
  if ! pgrep -x hyprpaper >/dev/null || ! hyprctl hyprpaper wallpaper ",$new" >/dev/null 2>&1; then
    pkill -x hyprpaper; sleep 0.3
    setsid hyprpaper >/dev/null 2>&1 &
  fi
  lockbg="$new"
fi

# Generate a color scheme from the wallpaper (or the video's still frame) and apply it everywhere
[[ -n "$lockbg" ]] && matugen image "$lockbg" -m dark -t scheme-content --prefer saturation -q >/dev/null 2>&1 &

[[ -n "$lockbg" ]] && sed -i "/^background {/,/^}/ s|^\(\s*path\s*=\s*\).*|\1$lockbg|" "$LOCK_CONF"

[[ "$1" == restore ]] || notify-send -t 1500 "Wallpaper" "${new##*/}"
