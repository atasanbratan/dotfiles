#!/usr/bin/env bash
# Toggle a big terminal clock (tty-clock) + audio visualizer (cava) on the current workspace.
# Both run in kitty, so they get the see-through background and wallpaper colors.
# tty-clock uses terminal color 4 = the wallpaper's primary color (via matugen -> kitty).

if pgrep -x tty-clock >/dev/null || pgrep -x cava >/dev/null; then
  pkill -x tty-clock
  pkill -x cava
  exit 0
fi

kitty --class ttyclock -e tty-clock -c -C 4 -b -n &
sleep 0.3
kitty --class cava -e cava &
