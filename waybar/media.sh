#!/bin/sh
# media.sh icon|title: follow the current player for Waybar. media.sh toggle: play/pause it
state="${XDG_RUNTIME_DIR:-/tmp}/waybar-media-player"

pick() {
  list=$(playerctl -l 2>/dev/null)
  # the browser extension and the browser report the same video: keep only the extension
  printf '%s\n' "$list" | grep -qx plasma-browser-integration &&
    list=$(printf '%s\n' "$list" | grep -vE '^(firefox|chrom)')
  for p in $list; do
    [ "$(playerctl -p "$p" status 2>/dev/null)" = Playing ] && { echo "$p"; return; }
  done
  # nothing is playing: stay on the player shown before
  last=$(cat "$state" 2>/dev/null)
  printf '%s\n' "$list" | grep -qxF -- "$last" && { echo "$last"; return; }
  printf '%s\n' "$list" | head -n1
}

if [ "$1" = toggle ]; then
  exec playerctl -p "$(pick)" play-pause
fi

shown=unset
empty=0
while :; do
  player=$(pick)
  status=$([ -n "$player" ] && playerctl -p "$player" status 2>/dev/null)
  title=$([ -n "$player" ] && playerctl -p "$player" metadata title 2>/dev/null)
  artist=$([ -n "$player" ] && playerctl -p "$player" metadata artist 2>/dev/null)
  if [ -n "$title" ]; then
    empty=0
    [ "$1" = title ] && echo "$player" > "$state"
    out=$(jq -cn --arg mode "$1" --arg status "$status" --arg title "$title" --arg artist "$artist" '
      {text: (if $mode == "icon" then (if $status == "Playing" then "\uf04c" else "\uf04b" end)
              else ([$title, $artist] | map(select(. != "")) | join(" - ")) end)}')
  else
    # players drop their metadata for a moment; hide only if it stays gone
    empty=$((empty + 1))
    [ "$empty" -lt 4 ] && { sleep 0.5; continue; }
    out='{"text":""}'
  fi
  [ "$out" != "$shown" ] && { printf '%s\n' "$out"; shown=$out; }
  sleep 0.5
done
