#!/usr/bin/env bash
set -euo pipefail
DIR="${XDG_PICTURES_DIR:-$HOME/Pictures}"
mkdir -p "$DIR"
SHADER="$HOME/.config/hypr/scripts/shader.sh"
mode="${1:-full}"

geom=""
case "$mode" in
    window) geom=$(hyprctl activewindow -j | jq -r '"\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"') ;;
    area)   geom=$(/usr/bin/slurp -b 1d202166 -c d4be98ff -s 00000000 -B 1d2021aa -w 1) || exit 0 ;;
esac

active=$("$SHADER" get)
[[ -n "$active" ]] && "$SHADER" off && sleep 0.05

F="$DIR/screenshot-$mode-$(date +%Y%m%d-%H%M%S).png"
if [[ -n "$geom" ]]; then grim -g "$geom" "$F"; else grim "$F"; fi

[[ -n "$active" ]] && "$SHADER" on

if [[ "$mode" == area ]]; then
    swappy -f "$F" -o "$F"
fi
wl-copy < "$F"
notify-send -i "$F" "Screenshot" "Saved to $F"
