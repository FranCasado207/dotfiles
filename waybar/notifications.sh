#!/bin/sh
# "toggle" opens Plasma's notification popup; without arguments, print the bell for Waybar
if [ "$1" = toggle ]; then
  # one hidden notification widget per monitor: DP-1 is on the right
  case "$(qdbus6 org.kde.KWin /KWin org.kde.KWin.activeOutputName)" in
    DP-1) id=88 ;;
    *) id=89 ;;
  esac
  exec qdbus6 org.kde.kglobalaccel /component/plasmashell org.kde.kglobalaccel.Component.invokeShortcut "activate widget $id"
fi
if [ "$(qdbus6 org.freedesktop.Notifications /org/freedesktop/Notifications org.freedesktop.DBus.Properties.Get org.freedesktop.Notifications Inhibited)" = true ]; then
  printf '{"text":"\\uf1f6","tooltip":"Do Not Disturb","class":"dnd"}\n'
else
  printf '{"text":"\\uf0f3","tooltip":"Notifications"}\n'
fi
