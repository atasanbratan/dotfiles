#!/usr/bin/env bash
# Super+H: show every Hyprland keybind that has a description, grouped by category.
# Descriptions come from user.lua / hyprland.lua, so this list is always current.
pkill -x fuzzel && exit 0   # pressing again closes it

# Solid background (wallpaper color from matugen, full opacity) so text behind doesn't show through
bg=$(sed -n 's/^background=\([0-9a-f]\{6\}\).*/\1/p' ~/.config/fuzzel/colors.ini)

hyprctl binds -j | jq -r '
  def mods: [ (if (.modmask/64|floor)%2==1 then "Super" else empty end),
              (if (.modmask/4 |floor)%2==1 then "Ctrl"  else empty end),
              (if (.modmask/8 |floor)%2==1 then "Alt"   else empty end),
              (if (.modmask/1 |floor)%2==1 then "Shift" else empty end) ];
  def keyname: {"left":"←","right":"→","up":"↑","down":"↓","RETURN":"Enter",
                "mouse:272":"Left click","mouse:273":"Right click",
                "mouse_down":"Scroll ↓","mouse_up":"Scroll ↑"}[.] // .;
  def group: .description as $d
    | if   ($d|test("Screenshot"))                         then "4 󰄀  Screenshots"
      elif ($d|test("wallpaper";"i"))                      then "5 󰸉  Wallpaper"
      elif ($d|test("workspace";"i"))                      then "3 󰕰  Workspaces"
      elif ($d|test("window|Resize|Float|fullscreen|Focus";"i")) then "2 󱂬  Windows"
      elif ($d|test("\\bLock|notification|\\bbar\\b|Exit";"i"))     then "6 󰒓  System"
      else "1 󰀻  Apps" end;
  .[] | select(.has_description)
  | [group, ((mods + [(.key|keyname)]) | join(" + ")), .description] | @tsv' \
| sort -t$'\t' -k1,1 -k3,3 -k2,2 | uniq \
| awk -F'\t' '
    $1 != last { if (last != "") print ""; print substr($1, 3); last = $1 }
    { printf "     %-26s %s\n", $2, $3 }' \
| fuzzel ${bg:+--background-color=${bg}ff} --dmenu --width 64 --lines 30 --prompt '󰌌  ' --placeholder 'Type to filter keybinds…' >/dev/null
