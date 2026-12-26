#!/bin/sh
# "toggle" opens Plasma's notification popup; without arguments, print the bell for Waybar
if [ "$1" = toggle ]; then
  # prefer the hidden notification widget on the active monitor (DP-1 is on the
  # right), but fall back to whichever one still exists
  case "$(qdbus6 org.kde.KWin /KWin org.kde.KWin.activeOutputName)" in
    DP-1) want=88 ;;
    *) want=89 ;;
  esac
  ids=$(qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript \
    'panels().forEach(p => p.widgets("org.kde.plasma.notifications").forEach(w => print(w.id + "\n")))')
  id=$(echo "$ids" | grep -x "$want" || echo "$ids" | head -n1)
  [ -n "$id" ] || exit 1
  exec qdbus6 org.kde.kglobalaccel /component/plasmashell org.kde.kglobalaccel.Component.invokeShortcut "activate widget $id"
fi
if [ "$(qdbus6 org.freedesktop.Notifications /org/freedesktop/Notifications org.freedesktop.DBus.Properties.Get org.freedesktop.Notifications Inhibited)" = true ]; then
  printf '{"text":"\\uf1f6","tooltip":"Do Not Disturb","class":"dnd"}\n'
else
  printf '{"text":"\\uf0f3","tooltip":"Notifications"}\n'
fi
