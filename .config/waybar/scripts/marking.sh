#!/usr/bin/env bash

host=$(</etc/hostname)
host=${host^^}

tunnel_state() {
    if command -v mullvad >/dev/null 2>&1; then
        local status relay
        status=$(timeout 2 mullvad status 2>/dev/null)
        relay=$(awk '/Relay:/ {print $2}' <<<"$status")
        case "$status" in
            Connected*)  echo "sealed ${relay^^}"; return ;;
            Connecting*) echo "sealed CONNECTING"; return ;;
        esac
    fi
    local iface
    iface=$(ip -o link show up 2>/dev/null | awk -F': ' '$2 ~ /^(wg|tun|proton)/ {print $2; exit}')
    if [[ -n $iface ]]; then
        echo "sealed ${iface^^}"
        return
    fi
    iface=$(ip route show default 2>/dev/null | awk '{print $5; exit}')
    if [[ -z $iface ]]; then
        echo "offline OFFLINE"
    else
        echo "exposed ${iface^^}"
    fi
}

read -r state detail < <(tunnel_state)
case $state in
    sealed)  text="$host//TUNNEL//$detail" ;;
    exposed) text="$host//NO TUNNEL//$detail" ;;
    offline) text="$host//OFFLINE" ;;
esac

if [[ $1 == --plain ]]; then
    printf '%s\n' "$text"
    exit 0
fi

css="$HOME/.config/waybar/state.css"
want="@define-color banner-bg @red; @define-color banner-fg @bone;"
[[ $state == exposed ]] && want="@define-color banner-bg @bone; @define-color banner-fg @red;"
(
    flock -w 2 9
    if [[ "$(cat "$css" 2>/dev/null)" != "$want" ]]; then
        printf '%s' "$want" > "$css"
        killall -SIGUSR2 waybar
    fi
) 9>"${XDG_RUNTIME_DIR:-/tmp}/waybar-marking.lock"

tip=$(timeout 2 mullvad status 2>/dev/null | sed -n 's/^ *Visible location: *//p')
jq -nc --arg t "$text" --arg tip "${tip:-$detail}" --arg c "$state" '{text:$t, tooltip:$tip, class:$c}'
