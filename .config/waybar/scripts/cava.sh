#!/bin/sh
conf="${XDG_RUNTIME_DIR:-/tmp}/waybar-cava-$$.conf"
sed "s|^source = .*|source = $(pactl get-default-sink).monitor|" "$HOME/.config/waybar/cava.conf" > "$conf"

/usr/bin/cava -p "$conf" | awk -F';' '
BEGIN { split("▁ ▂ ▃ ▄ ▅ ▆ ▇ █", g, " ") }
{
    out = ""; loud = 0
    for (i = 1; i < NF; i++) { out = out g[$i + 1]; if ($i > 0) loud = 1 }
    if (!loud) out = ""
    if (out != last) { print out; fflush(); last = out }
}' &

trap 'pkill -P $$; rm -f "$conf"' INT TERM EXIT
wait
