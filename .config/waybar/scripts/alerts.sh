#!/usr/bin/env bash

temp=$(sensors -j 2>/dev/null | jq -r '[.[] | to_entries[] | .value | objects | to_entries[] | select(.key | test("temp[0-9]+_input")) | .value] | max // empty')
temp=${temp%.*}

if [[ -n $temp && $temp -ge 78 ]]; then
    jq -nc --arg t "TMP $temp°" '{text:$t, class:"critical"}'
else
    echo '{"text":""}'
fi
