#!/usr/bin/env bash
# togglefloating, then clamp+recenter so stale cached floating geometry
# can't leave the window poking up behind the reserved top-bar area.

hyprctl dispatch 'hl.dsp.window.float({ action = "toggle" })' >/dev/null

active=$(hyprctl activewindow -j)
floating=$(jq -r '.floating' <<< "$active")
[ "$floating" != "true" ] && exit 0

addr=$(jq -r '.address' <<< "$active")
mon=$(hyprctl monitors -j | jq -r '.[] | select(.focused==true)')

mon_w=$(jq -r '.width' <<< "$mon")
mon_h=$(jq -r '.height' <<< "$mon")
read -r res_l res_t res_r res_b <<< "$(jq -r '.reserved | join(" ")' <<< "$mon")"

avail_w=$((mon_w - res_l - res_r))
avail_h=$((mon_h - res_t - res_b))

win_w=$(jq -r '.size[0]' <<< "$active")
win_h=$(jq -r '.size[1]' <<< "$active")

resize=false
[ "$win_w" -gt "$avail_w" ] && win_w=$((avail_w * 90 / 100)) && resize=true
[ "$win_h" -gt "$avail_h" ] && win_h=$((avail_h * 90 / 100)) && resize=true

[ "$resize" = true ] && hyprctl dispatch "hl.dsp.window.resize({ x = $win_w, y = $win_h })" >/dev/null

hyprctl dispatch 'hl.dsp.window.center()' >/dev/null
