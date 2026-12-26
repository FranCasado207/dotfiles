#!/bin/sh
# Bring forward the app (and, for browsers, the tab) that owns the current media
list=$(playerctl -l 2>/dev/null)
player=$(playerctl -a status --format '{{status}} {{playerInstance}}' 2>/dev/null | awk '$1=="Playing"{print $2; exit}')
[ -n "$player" ] || player=$(printf '%s\n' "$list" | head -n1)
# the browser extension knows which tab is playing, so prefer it over the browser itself
printf '%s\n' "$list" | grep -qx plasma-browser-integration && case "$player" in
  firefox*|chrom*) player=plasma-browser-integration ;;
esac
[ -n "$player" ] || exit 0

bus="org.mpris.MediaPlayer2.$player"
prop() { busctl --user --json=short get-property "$bus" /org/mpris/MediaPlayer2 org.mpris.MediaPlayer2 "$1" 2>/dev/null | jq -r .data; }
busctl --user call "$bus" /org/mpris/MediaPlayer2 org.mpris.MediaPlayer2 Raise >/dev/null 2>&1
sleep 0.3
app=$(prop DesktopEntry)
[ -n "$app" ] || app=${player%%.*}
title=$(playerctl -p "$player" metadata title 2>/dev/null)

# KWin may ignore Raise from the background, so activate the window from inside KWin
js="${XDG_RUNTIME_DIR:-/tmp}/waybar-open-player.js"
jq -rn --arg app "$app" --arg title "$title" '
  "const app = \($app | ascii_downcase | tojson), title = \($title | tojson);
   const mine = workspace.windowList().filter(w => w.normalWindow &&
       [w.desktopFileName, w.resourceClass].some(n => String(n).toLowerCase().endsWith(app)));
   const target = mine.find(w => title && w.caption.includes(title)) || mine[mine.length - 1];
   if (target) { target.minimized = false; workspace.activeWindow = target; }"' > "$js"
kwin() { qdbus6 org.kde.KWin /Scripting "org.kde.kwin.Scripting.$@" >/dev/null; }
kwin unloadScript waybar-open-player
kwin loadScript "$js" waybar-open-player
kwin start
sleep 0.5
kwin unloadScript waybar-open-player
