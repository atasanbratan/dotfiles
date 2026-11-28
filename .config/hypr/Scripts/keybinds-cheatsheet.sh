#!/usr/bin/env bash
# Show all described Hyprland keybinds in a fuzzel popup.
hyprctl binds -j | jq -r '
  def mods: [ (if (.modmask/64|floor)%2==1 then "SUPER" else empty end),
              (if (.modmask/4|floor)%2==1 then "CTRL" else empty end),
              (if (.modmask/8|floor)%2==1 then "ALT" else empty end),
              (if (.modmask/1|floor)%2==1 then "SHIFT" else empty end) ] | join(" + ");
  .[] | select(.has_description)
  | ((mods | if .=="" then "" else .+" + " end) + .key) as $k
  | "\($k)\t\(.description)"' \
| sort -u | column -t -s $'\t' -o '   →   ' \
| fuzzel --dmenu --width 60 --lines 24 --prompt 'Keybinds ' >/dev/null
