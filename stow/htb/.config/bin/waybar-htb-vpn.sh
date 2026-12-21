#!/usr/bin/env bash
# Waybar: IP de la VPN de HTB (tun0). Click = copia la IP.
ip=$(ip -4 -o addr show tun0 2>/dev/null | awk '{print $4}' | cut -d/ -f1)
if [[ "${1:-}" == "--copy" ]]; then
  [[ -n $ip ]] && printf '%s' "$ip" | wl-copy && notify-send "HTB VPN" "IP copiada: $ip"
  exit 0
fi
if [[ -n $ip ]]; then
  printf '{"text":"󰖂 %s","tooltip":"HTB VPN conectada (tun0)","class":"connected"}\n' "$ip"
else
  printf '{"text":"󰖂 off","tooltip":"HTB VPN desconectada","class":"disconnected"}\n'
fi
