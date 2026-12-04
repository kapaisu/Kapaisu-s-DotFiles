#!/usr/bin/env bash

case $1 in
    fw)
        if systemctl is-active -q nftables ufw firewalld 2>/dev/null; then
            echo '{"text":"on","class":"ok"}'
        else
            echo '{"text":"off","class":"bad","tooltip":"no host firewall running"}'
        fi
        ;;
    open)
        ports=$(ss -tlnH | awk '{print $4}' | grep -E '^(0\.0\.0\.0|\*|\[::\]):' | sed 's/.*://' | sort -nu | tr '\n' ' ')
        ports=${ports% }
        if [[ -n $ports ]]; then
            jq -nc --arg t "$ports" '{text:$t, class:"bad", tooltip:"listening on every interface"}'
        else
            echo '{"text":"none","class":"ok"}'
        fi
        ;;
    wg)
        status=$(timeout 2 mullvad status 2>/dev/null)
        relay=$(awk '/Relay:/ {print $2}' <<<"$status")
        case $status in
            Connected*)  jq -nc --arg t "${relay%-wg-*}" --arg tip "$relay" '{text:$t, class:"ok", tooltip:$tip}' ;;
            Connecting*) echo '{"text":"connecting","class":"wait"}' ;;
            *)           echo '{"text":"exposed","class":"bad"}' ;;
        esac
        ;;
esac
