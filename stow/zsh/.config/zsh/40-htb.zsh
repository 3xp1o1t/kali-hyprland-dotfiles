# HTB: espacio de trabajo en tmux, escaneo encadenado y grabación — dotfiles-kali
#
#   tmux-htb [maquina ip]  sesión htb-<maquina> con ventanas recon (nmap | web | resumen),
#                          notes (notes.md) y work. Sin argumentos usa el target actual.
#   htb-scan [ip]          nmap: todos los TCP -> versiones y scripts -> top 100 UDP
#   htb-web [ip]           espera a htb-scan, detecta HTTP(S), whatweb y deja ffuf escrito
#   htb-info               resumen: objetivo, tu IP de tun0, carpetas y wordlists
#   rec                    graba (o deja de grabar) la salida de este panel en logs/
#   hbox                   comandos que ejecutaste en esta carpeta (atuin)
#
# Variables: HTB_AUTORUN=0 deja los comandos escritos sin lanzarlos, HTB_UDP=0 salta el UDP.
# Úsalo sólo contra máquinas de laboratorio autorizadas (HTB, tu propia red).

export HTB_DIR="${HTB_DIR:-$HOME/htb}"
HTB_TARGET_FILE="${HTB_TARGET_FILE:-$HOME/.config/bin/target}"

# Wordlists de SecLists para ffuf / feroxbuster
export WL_DIRS=/usr/share/seclists/Discovery/Web-Content/raft-medium-directories.txt
export WL_COMMON=/usr/share/seclists/Discovery/Web-Content/common.txt
export WL_VHOSTS=/usr/share/seclists/Discovery/DNS/subdomains-top1million-5000.txt

# IP y host del target actual (los escribe settarget)
_htb_ip()   { [[ -s $HTB_TARGET_FILE ]] && awk '{print $1; exit}' "$HTB_TARGET_FILE"; }
_htb_host() { [[ -s $HTB_TARGET_FILE ]] && awk '{print $2; exit}' "$HTB_TARGET_FILE"; }

# Carpeta de la máquina si estás dentro de ~/htb/<maquina>/...; si no, la actual
_htb_root() {
  if [[ $PWD == $HTB_DIR/?* ]]; then print -r -- "$HTB_DIR/${${PWD#$HTB_DIR/}%%/*}"
  else print -r -- "$PWD"; fi
}

# Graba un panel de tmux en un archivo (sin códigos de color si hay ansifilter)
_htb_log_pane() {
  local filter=cat
  command -v ansifilter >/dev/null && filter=ansifilter
  tmux pipe-pane -o -t "$1" "exec $filter >> ${(q)2}"
}

# Espera a que la shell de un panel haya dibujado su prompt (si se escribe antes,
# el texto sale repetido)
_htb_wait_shell() {
  local i
  for i in {1..50}; do
    [[ -n ${"$(tmux capture-pane -p -t "$1" 2>/dev/null)"//[[:space:]]/} ]] && { sleep 0.3; return 0; }
    sleep 0.1
  done
}

# Plantilla de notas de una máquina
_htb_notes() {
  cat <<EOF
# $1 — $2

Fecha: $(date +%F) · SO: · Dificultad:

## Recon
- Puertos y servicios (ver nmap/targeted):

## Enumeración

## Acceso inicial

## Escalada de privilegios

## Credenciales encontradas

## Flags
- user:
- root:

## Lecciones aprendidas
- Qué me costó encontrar y por qué:
- Qué haría más rápido la próxima vez:
EOF
}

function htb-scan(){
  local ip=${1:-$(_htb_ip)} out ports
  [[ -z $ip ]] && { print "Uso: htb-scan <ip>   (o fija antes el target: htb <maquina> <ip>)"; return 1; }
  out="$(_htb_root)/nmap"
  mkdir -p "$out" || return
  print -P "\n%F{cyan}[*] 1/3%f  Todos los puertos TCP de $ip  ->  nmap/allPorts"
  sudo nmap -p- --open -sS --min-rate 5000 -n -Pn -vvv "$ip" -oG "$out/allPorts" || return
  sudo chown "$USER:" "$out/allPorts"
  ports=$(grep -oP '\d{1,5}/open' "$out/allPorts" | cut -d/ -f1 | sort -un | paste -sd, -)
  if [[ -z $ports ]]; then
    print -P "%F{red}[!]%f Ningún puerto TCP abierto (¿VPN conectada? ¿IP correcta?)"; return 1
  fi
  print -P "\n%F{cyan}[*] 2/3%f  Versiones y scripts por defecto en $ports  ->  nmap/targeted"
  sudo nmap -sCV -p"$ports" -n -Pn "$ip" -oN "$out/targeted" -oX "$out/targeted.xml"
  sudo chown "$USER:" "$out/targeted" "$out/targeted.xml"
  if [[ ${HTB_UDP:-1} == 1 ]]; then
    print -P "\n%F{cyan}[*] 3/3%f  Top 100 puertos UDP  ->  nmap/udp   (HTB_UDP=0 para saltarlo)"
    sudo nmap -sU --top-ports 100 --open -n -Pn -T4 "$ip" -oN "$out/udp"
    sudo chown "$USER:" "$out/udp"
  fi
  echo -n "$ports" | _clip
  print -P "\n%F{green}[+]%f Escaneo terminado. Puertos TCP (copiados): $ports"
}

function htb-web(){
  local ip=${1:-$(_htb_ip)} root f p scheme code loc vhost u base
  local -a ports web
  [[ -z $ip ]] && { print "Uso: htb-web <ip>"; return 1; }
  root=$(_htb_root); f="$root/nmap/allPorts"
  print -P "%F{cyan}[*]%f Esperando la fase TCP de htb-scan ($f)..."
  until grep -qs '^# Nmap done' "$f"; do sleep 3; done
  ports=( ${(f)"$(grep -oP '\d{1,5}/open' "$f" | cut -d/ -f1 | sort -un)"} )
  for p in $ports; do
    for scheme in http https; do
      code=$(curl -sk -m 5 -o /dev/null -w '%{http_code}' "$scheme://$ip:$p/")
      [[ $code != 000 ]] && { web+=("$scheme://$ip:$p"); break; }
    done
  done
  if (( ! $#web )); then
    print -P "%F{yellow}[*]%f Sin servicios web en los puertos: ${(j:,:)ports}"; return 0
  fi
  for u in $web; do
    print -P "\n%F{cyan}[*]%f $u"
    loc=$(curl -sk -m 5 -o /dev/null -w '%{redirect_url}' "$u/")
    if [[ -z $vhost && $loc =~ '^https?://([^/:]+)' && ! $match[1] =~ '^[0-9.]+$' ]]; then
      vhost=$match[1]
      print -P "%F{yellow}[i]%f Redirige a $vhost"
      getent hosts "$vhost" >/dev/null \
        || print -P "%F{yellow}[i]%f $vhost no resuelve: añádelo con  settarget add $ip $vhost"
    fi
    whatweb -a 1 --color=always "$u" 2>/dev/null
  done
  base=${web[1]}
  [[ -n $vhost ]] && base=${base/$ip/$vhost}
  mkdir -p "$root/content"
  print -P "\n%F{green}[+]%f ffuf queda escrito abajo: revisa y pulsa Enter."
  (( $#web > 1 )) && print "    Otros puertos web: ${web[2,-1]}"
  [[ -n $vhost ]] && print "    Subdominios: ffuf -c -ac -u ${base%:*} -H 'Host: FUZZ.$vhost' -w \$WL_VHOSTS"
  print -z "ffuf -c -ic -ac -t 50 -u $base/FUZZ -w \$WL_DIRS -o content/ffuf-${base##*:}.json"
}

function htb-info(){
  local ip=$(_htb_ip) host=$(_htb_host) t
  t=$(ip -4 -o addr show tun0 2>/dev/null | awk '{print $4}' | cut -d/ -f1)
  _kv() { print -Pn "%F{magenta}${(r:11:)1}%f"; print -r -- "$2"; }   # sin expansión en el valor
  _kv objetivo   "${ip:-sin target} $host"
  _kv "tu tun0"  "${t:-VPN desconectada}"
  _kv carpeta    "$(_htb_root)"
  _kv resultados 'nmap/ (allPorts, targeted, udp) · content/ (ffuf) · logs/ (paneles grabados)'
  _kv wordlists  '$WL_DIRS (raft-medium) · $WL_COMMON · $WL_VHOSTS (subdominios)'
  _kv atajos     'rec (grabar panel) · hbox (tus comandos aquí) · settarget add <ip> <host>'
  unfunction _kv
}

function rec(){
  [[ -z $TMUX ]] && { print "[!] rec funciona dentro de tmux"; return 1; }
  if [[ $(tmux display -p -t "$TMUX_PANE" '#{pane_pipe}') == 1 ]]; then
    tmux pipe-pane -t "$TMUX_PANE"
    print -P "%F{yellow}[*]%f Grabación de este panel detenida"; return
  fi
  local dir="$(_htb_root)/logs"
  [[ $PWD == $HTB_DIR/?* ]] || dir="$HTB_DIR/logs"
  mkdir -p "$dir" || return
  local f="$dir/$(date +%F_%H%M%S)-$(tmux display -p -t "$TMUX_PANE" '#S-#W-#P').log"
  _htb_log_pane "$TMUX_PANE" "$f"
  print -P "%F{green}[+]%f Grabando este panel en ${f/#$HOME/~}  (rec otra vez para parar)"
}

alias hbox="atuin history list --cwd --format '{time}  {command}'"

function tmux-htb(){
  local name=$1 ip=$2 host dir s ts scan web info
  local -a go=(Enter)
  [[ ${HTB_AUTORUN:-1} == 1 ]] || go=()
  if [[ -n $name && -n $ip ]]; then
    settarget "$ip" "${name:l}.htb" || return
  elif [[ -n $name ]]; then
    print "Uso: tmux-htb <maquina> <ip>   o   tmux-htb (con el target ya fijado)"; return 1
  fi
  ip=${ip:-$(_htb_ip)}; host=$(_htb_host)
  [[ -z $name && -n $host ]] && name=${host%.htb}
  if [[ -z $ip || -z $name ]]; then
    print "Uso: tmux-htb <maquina> <ip>   o   tmux-htb (con el target ya fijado)"; return 1
  fi

  dir="$HTB_DIR/$name"; s="htb-${name:l}"
  mkdir -p "$dir"/{nmap,content,exploits,scripts,logs} || return
  [[ -f $dir/notes.md ]] || _htb_notes "$name" "$ip" > "$dir/notes.md"

  if ! tmux has-session -t "=$s" 2>/dev/null; then
    ts=$(date +%F_%H%M%S)
    # mismo tamaño que tu ventana actual: si nace a 80x24, zsh redibuja al adaptarse
    local -a size=()
    if [[ -n $TMUX ]]; then size=(-x "$(tmux display -p '#{window_width}')" -y "$(tmux display -p '#{window_height}')")
    elif [[ -t 1 ]]; then size=(-x "$COLUMNS" -y "$((LINES - 1))"); fi
    scan=$(tmux new-session -d -P -F '#{pane_id}' -s "$s" -n recon -c "$dir" $size -e FASTFETCH_ON_START=0)
    web=$(tmux split-window -h -P -F '#{pane_id}' -t "$scan" -c "$dir" -l 45%)
    info=$(tmux split-window -v -P -F '#{pane_id}' -t "$web" -c "$dir" -l 30%)
    for p in $scan $web $info; do _htb_log_pane "$p" "$dir/logs/$ts-recon-${p#%}.log"; done
    tmux new-window -d -t "=$s:" -n notes -c "$dir"
    tmux new-window -d -t "=$s:" -n work -c "$dir"
    for p in $scan $web $info "=$s:notes"; do _htb_wait_shell "$p"; done
    tmux send-keys -t "$scan" "htb-scan $ip" $go
    tmux send-keys -t "$web" "htb-web $ip" $go
    tmux send-keys -t "$info" "htb-info" Enter
    tmux send-keys -t "=$s:notes" "nvim notes.md" Enter
    tmux select-pane -t "$scan"
  fi
  if [[ -n $TMUX ]]; then tmux switch-client -t "=$s"; else tmux attach -t "=$s"; fi
}
