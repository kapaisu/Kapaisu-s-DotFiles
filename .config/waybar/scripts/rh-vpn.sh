#!/usr/bin/env bash

label='<span color="#45454c">vpn</span>'

if command -v mullvad >/dev/null 2>&1; then
    status=$(timeout 2 mullvad status 2>/dev/null)
    state=$(head -n1 <<<"$status")
    relay=$(awk '/Relay:/ {print $2}' <<<"$status")
    where=$(sed -n 's/^ *Visible location: *//p' <<<"$status")
    case "$state" in
        Connected*)
            jq -nc --arg t "$label ${relay%-wg-*}" --arg tip "$relay | $where" \
                '{text:$t, tooltip:$tip, class:"on"}'
            exit 0
            ;;
        Connecting*)
            jq -nc --arg t "$label ..." '{text:$t, tooltip:"connecting", class:"wait"}'
            exit 0
            ;;
    esac
fi

iface=$(ip -o link show 2>/dev/null | awk -F': ' '$2 ~ /^(wg|tun|proton)/ {print $2; exit}')
if [[ -n "$iface" ]]; then
    jq -nc --arg t "$label $iface" --arg tip "$iface" '{text:$t, tooltip:$tip, class:"on"}'
else
    jq -nc --arg t "$label off" '{text:$t, tooltip:"no tunnel", class:"off"}'
fi
