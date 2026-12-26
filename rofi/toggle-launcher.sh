#!/bin/sh
# Open the top-bar launcher, or close it if it is already open
pkill -f '^(/usr/bin/)?rofi .*/topbar[.]rasi' && exit 0
exec rofi -show drun -modes "drun,power:$HOME/.config/rofi/power.sh" -theme "$HOME/.config/rofi/topbar.rasi"
