#!/usr/bin/env bash
if [[ $(readlink -f "$HOME/.config/hypr/theme.lua") == */ink.lua ]]; then
    pkill -x waybar
    qs -c ink ipc show >/dev/null 2>&1 || qs -c ink -d >/dev/null 2>&1
else
    qs -c ink kill >/dev/null 2>&1
    pgrep -x waybar >/dev/null || setsid waybar >/dev/null 2>&1 &
fi
true
