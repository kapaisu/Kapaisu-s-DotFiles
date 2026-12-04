#!/usr/bin/env bash
status=$(timeout 2 mullvad status 2>/dev/null)
relay=$(awk '/Relay:/ {print $2}' <<<"$status")
case "$status" in
    Connected*)  printf '{"text":"%s","class":"on","tooltip":"%s"}\n' "${relay%-wg-*}" "$(sed -n 's/^ *Visible location: *//p' <<<"$status")" ;;
    Connecting*) echo '{"text":"...","class":"wait"}' ;;
    *)           echo '{"text":"EXPOSED","class":"off"}' ;;
esac
