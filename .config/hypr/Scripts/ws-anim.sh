#!/usr/bin/env bash
# Try a workspace-switch animation live (not saved; `hyprctl reload` brings back the config).
#   ws-anim.sh            pick from a fuzzel list
#   ws-anim.sh <name>     apply one directly
declare -A STYLE=(
  [slide]="slide|easeOutQuint|4"
  [slide-vertical]="slidevert|easeOutQuint|4"
  [slide-fade]="slidefade 20%|easeOutQuint|4"
  [slide-fade-vertical]="slidefadevert 20%|easeOutQuint|4"
  [fade]="fade|easeOutQuint|3.5"
  [bouncy-slide]="slide|overshot|5"
  [bouncy-vertical]="slidevert|overshot|5"
)
name=${1:-$(printf '%s\n' "${!STYLE[@]}" | sort | fuzzel --dmenu --prompt 'Workspace animation ')}
[[ -z $name || -z ${STYLE[$name]} ]] && exit 1
IFS='|' read -r style curve speed <<<"${STYLE[$name]}"
lua="hl.curve(\"overshot\", { type = \"bezier\", points = { {0.05, 0.9}, {0.1, 1.1} } })"
for leaf in workspaces workspacesIn workspacesOut; do
  lua+=" hl.animation({ leaf = \"$leaf\", enabled = true, speed = $speed, bezier = \"$curve\", style = \"$style\" })"
done
res=$(hyprctl eval "$lua")
[[ $res == ok ]] && notify-send -t 2000 "Workspace animation" "$name — switch workspaces to see it" || notify-send "ws-anim failed" "$res"
echo "$res"
