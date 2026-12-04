#!/usr/bin/env bash

offset=$(date +%z)
hours=$((10#${offset:1:2}))
if [[ $hours -eq 0 ]]; then
    zone=Z
elif [[ ${offset:0:1} == + ]]; then
    zone=$(echo ABCDEFGHIKLM | cut -c"$hours")
else
    zone=$(echo NOPQRSTUVWXY | cut -c"$hours")
fi

dtg="$(date +%d%H%M)$zone $(date +%b | tr '[:lower:]' '[:upper:]') $(date +%y)"

if [[ $1 == --plain ]]; then
    printf '%s\n' "$dtg"
else
    jq -nc --arg t "$dtg" --arg tip "$(date '+%A %d %B %Y  %H:%M %Z')" '{text:$t, tooltip:$tip}'
fi
