#!/usr/bin/env bash

bars=(▁ ▂ ▃ ▄ ▅ ▆ ▇ █)
hist=()
iface=$(ip route show default 2>/dev/null | awk '{print $5; exit}')
prev=$(cat /sys/class/net/"$iface"/statistics/rx_bytes 2>/dev/null || echo 0)

human() {
    local b=$1
    if   (( b >= 1048576 )); then printf '%d.%dM' $((b/1048576)) $((b%1048576*10/1048576))
    elif (( b >= 1024 ));    then printf '%dK' $((b/1024))
    else printf '%dB' "$b"; fi
}

while sleep 1; do
    iface=$(ip route show default 2>/dev/null | awk '{print $5; exit}')
    cur=$(cat /sys/class/net/"$iface"/statistics/rx_bytes 2>/dev/null || echo 0)
    rate=$((cur - prev)); (( rate < 0 )) && rate=0
    prev=$cur
    hist+=("$rate"); (( ${#hist[@]} > 14 )) && hist=("${hist[@]:1}")
    max=1; for v in "${hist[@]}"; do (( v > max )) && max=$v; done
    graph=""; for v in "${hist[@]}"; do graph+=${bars[$(( v * 7 / max ))]}; done
    printf '{"text":"%s %s","tooltip":"%s rx %s/s"}\n' "$graph" "$(human $rate)" "$iface" "$(human $rate)"
done
