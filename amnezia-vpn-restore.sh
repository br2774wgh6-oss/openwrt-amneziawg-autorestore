#!/bin/sh
LOG=/tmp/vpn-restore.log
log() { echo "$(date '+%a %b %d %H:%M:%S %Z %Y') $1" >> "$LOG"; }

# защита от параллельного запуска
if ! mkdir /tmp/vpn-restore.lock 2>/dev/null; then
    exit 0
fi
trap 'rmdir /tmp/vpn-restore.lock' EXIT

WAN_IF="wan_1"

# находим VPN-интерфейс (proto amneziawg) автоматически
VPN_IF=""
for sec in $(uci -q show network | sed -n 's/^network\.\([^=.]*\)=interface$/\1/p'); do
    p=$(uci -q get network."$sec".proto 2>/dev/null)
    if [ "$p" = "amneziawg" ]; then
        VPN_IF="$sec"
        break
    fi
done
if [ -z "$VPN_IF" ]; then
    log "VPN interface not found in config"
    exit 1
fi

# ждём WAN до 5 минут
n=0
while ! ifstatus "$WAN_IF" 2>/dev/null | grep -q '"up": true'; do
    n=$((n+1))
    [ "$n" -ge 30 ] && break
    sleep 10
done
ifstatus "$WAN_IF" 2>/dev/null | grep -q '"up": true' && log "WAN is up"

# ждём синхронизацию времени до 5 минут
n=0
while [ "$(date +%s)" -lt 1700000000 ]; do
    n=$((n+1))
    [ "$n" -ge 30 ] && break
    sleep 10
done
log "Time synced: $(date)"

# до 10 попыток поднять VPN с интервалом 20 секунд
n=1
while [ "$n" -le 10 ]; do
    if ifstatus "$VPN_IF" 2>/dev/null | grep -q '"up": true'; then
        log "VPN interface up (already running, check $n)"
        exit 0
    fi
    ifup "$VPN_IF" 2>/dev/null
    sleep 20
    if ifstatus "$VPN_IF" 2>/dev/null | grep -q '"up": true'; then
        log "VPN interface up (attempt $n)"
        exit 0
    fi
    n=$((n+1))
done

log "Failed to bring up $VPN_IF after $((n-1)) attempts"
