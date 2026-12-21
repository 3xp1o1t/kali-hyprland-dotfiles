#!/usr/bin/env bash
# Waybar: target activo. Lee ~/.config/bin/target y, si está vacío,
# el bloque "[settarget]" de /etc/hosts. Click = copia la IP.
f="$HOME/.config/bin/target"
read -r ip name < <( { grep -qs "[^[:space:]]" "$f" && cat "$f"; } || \
  awk '/# \[settarget\] BEGIN/{b=1;next}/# \[settarget\] END/{b=0}b{print;exit}' /etc/hosts 2>/dev/null)
if [[ "${1:-}" == "--copy" ]]; then
  [[ -n $ip ]] && printf '%s' "$ip" | wl-copy && notify-send "Target" "IP copiada: $ip"
  exit 0
fi
if [[ -n $ip ]]; then
  printf '{"text":"󰓾 %s %s","tooltip":"Target activo","class":"active"}\n' "$ip" "${name:-}"
else
  printf '{"text":"󰓾 no target","class":"none"}\n'
fi
