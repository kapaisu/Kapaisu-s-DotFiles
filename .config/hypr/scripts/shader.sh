#!/usr/bin/env bash
SHADER="$HOME/.config/hypr/shaders/crt.frag"

current() { hyprctl getoption decoration:screen_shader | head -1 | sed 's/^str: *//'; }

set_shader() {
    if [[ -n "$1" ]]; then
        hyprctl eval "hl.config({ decoration = { screen_shader = \"$1\" }, debug = { damage_tracking = 1 } })" >/dev/null
    else
        hyprctl eval 'hl.config({ decoration = { screen_shader = "" }, debug = { damage_tracking = 2 } })' >/dev/null
    fi
}

case "${1:-toggle}" in
    toggle) [[ -n "$(current)" ]] && set_shader "" || set_shader "$SHADER" ;;
    off)    set_shader "" ;;
    on)     set_shader "$SHADER" ;;
    get)    current ;;
esac
