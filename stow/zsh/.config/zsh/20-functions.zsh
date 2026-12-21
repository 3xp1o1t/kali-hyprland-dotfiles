# Funciones — dotfiles-kali

# Copia al portapapeles en Wayland (Hyprland) o X11 (KDE/xfce)
_clip() {
  if [[ -n $WAYLAND_DISPLAY ]] && command -v wl-copy >/dev/null; then wl-copy
  elif command -v xclip >/dev/null; then xclip -sel clip
  else cat >/dev/null; echo "[!] Sin wl-copy/xclip" >&2; fi
}

# Estructura de carpetas para una máquina
function mkt(){
  mkdir -p {nmap,content,exploits,scripts}
}

# Extraer puertos de un -oG de nmap y copiarlos
function extractPorts(){
  local ports ip_address
  ports="$(grep -oP '\d{1,5}/open' "$1" | awk '{print $1}' FS='/' | xargs | tr ' ' ',')"
  ip_address="$(grep -oP '\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}' "$1" | sort -u | head -n 1)"
  echo -e "\n[*] Extracting information...\n"
  echo -e "\t[*] IP Address: $ip_address"
  echo -e "\t[*] Open ports: $ports\n"
  echo -n "$ports" | _clip
  echo -e "[*] Ports copied to clipboard\n"
}

# settarget: wrapper a /usr/local/bin/settarget (gestiona /etc/hosts).
# También escribe ~/.config/bin/target para el módulo de Waybar / polybar.
function settarget(){
  /usr/local/bin/settarget "$@" || return
  case "${1:-}" in
    clear) : > ~/.config/bin/target ;;
    ""|help|-h|--help|list|add|remove) ;;
    *) echo "$1 ${2:-}" > ~/.config/bin/target ;;
  esac
  pkill -RTMIN+8 waybar 2>/dev/null || true
}
function cleartarget(){ settarget clear; }

# 'man' con colores
function man() {
  env \
    LESS_TERMCAP_mb=$'\e[01;31m' \
    LESS_TERMCAP_md=$'\e[01;31m' \
    LESS_TERMCAP_me=$'\e[0m' \
    LESS_TERMCAP_se=$'\e[0m' \
    LESS_TERMCAP_so=$'\e[01;44;33m' \
    LESS_TERMCAP_ue=$'\e[0m' \
    LESS_TERMCAP_us=$'\e[01;32m' \
    man "$@"
}

# fzf con preview
function fzf-lovely(){
  local preview='[[ $(file --mime {}) =~ binary ]] && echo {} is a binary file || (batcat --style=numbers --color=always {} || cat {}) 2>/dev/null | head -500'
  if [ "$1" = "h" ]; then
    fzf -m --reverse --preview-window down:20 --preview "$preview"
  else
    fzf -m --preview "$preview"
  fi
}

# Borrado seguro
function rmk(){
  scrub -p dod "$1"
  shred -zun 10 -v "$1"
}

# yazi: al salir, cd al directorio donde quedaste
function y() {
  local tmp cwd
  tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
  yazi "$@" --cwd-file="$tmp"
  if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
    builtin cd -- "$cwd"
  fi
  rm -f -- "$tmp"
}

# Nueva carpeta de máquina HTB: htb <nombre> [ip]
function htb(){
  [[ -z $1 ]] && { echo "Uso: htb <maquina> [ip]"; return 1; }
  mkdir -p ~/htb/"$1" && cd ~/htb/"$1" && mkt
  [[ -n $2 ]] && settarget "$2" "${1:l}.htb"
}
