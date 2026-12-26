#!/usr/bin/env bash
# Virtual desktop button for Waybar, using KWin's D-Bus interface.
#   desktop.sh show N       stream the state of desktop N (empty if it doesn't exist)
#   desktop.sh go N         switch to desktop N
#   desktop.sh next|prev    cycle through the desktops
svc=(org.kde.KWin /VirtualDesktopManager org.kde.KWin.VirtualDesktopManager)

ids() { busctl --user --json=short get-property "${svc[@]}" desktops | jq -r '.data[][1]'; }
current() { busctl --user --json=short get-property "${svc[@]}" current | jq -r .data; }
switch() { busctl --user set-property "${svc[@]}" current s "$1"; }

state() {
    mapfile -t list < <(ids)
    id=${list[$(($1 - 1))]}
    if [[ -z $id ]]; then
        echo '{"text": ""}'
    elif [[ $id == "$(current)" ]]; then
        printf '{"text": "\\uf111", "class": "active", "tooltip": "Desktop %s"}\n' "$1"
    else
        printf '{"text": "\\uf10c", "tooltip": "Desktop %s"}\n' "$1"
    fi
}

case $1 in
    show)
        last=
        while read -r line; do
            [[ $line == signal* || -z $line ]] || continue
            now=$(state "$2")
            [[ $now != "$last" ]] && echo "$now" && last=$now
        done < <(echo; exec dbus-monitor --session "type='signal',path='/VirtualDesktopManager'")
        ;;
    go)
        mapfile -t list < <(ids)
        switch "${list[$(($2 - 1))]}"
        ;;
    next | prev)
        mapfile -t list < <(ids)
        now=$(current)
        step=1
        [[ $1 == prev ]] && step=-1
        for i in "${!list[@]}"; do
            [[ ${list[i]} == "$now" ]] && switch "${list[(i + step + ${#list[@]}) % ${#list[@]}]}"
        done
        ;;
esac
