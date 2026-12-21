#!/usr/bin/env bash
# Funciones comunes de dotfiles-kali
set -Eeuo pipefail

DOTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOG_DIR="$DOTS_DIR/logs"
mkdir -p "$LOG_DIR"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

if [[ -t 1 ]]; then
  C_OK=$'\e[32m'; C_ERR=$'\e[31m'; C_WARN=$'\e[33m'; C_INFO=$'\e[36m'; C_RST=$'\e[0m'
else
  C_OK=""; C_ERR=""; C_WARN=""; C_INFO=""; C_RST=""
fi
info() { echo "${C_INFO}[*]${C_RST} $*"; }
ok()   { echo "${C_OK}[+]${C_RST} $*"; }
warn() { echo "${C_WARN}[!]${C_RST} $*"; }
die()  { echo "${C_ERR}[x]${C_RST} $*" >&2; exit 1; }

require_not_root() { [[ $EUID -ne 0 ]] || die "No ejecutes esto como root: usa tu usuario (pedirá sudo cuando haga falta)."; }
have() { command -v "$1" >/dev/null 2>&1; }

# Lee una lista de paquetes ignorando comentarios y vacíos
read_pkgs() { grep -vE '^\s*(#|$)' "$1" | awk '{print $1}'; }

# Instala solo los paquetes que existen en los repos (no rompe si falta uno)
apt_install_list() {
  local -a want=() ok_pkgs=() missing=()
  mapfile -t want < <(read_pkgs "$1")
  for p in "${want[@]}"; do
    if apt-cache show "$p" >/dev/null 2>&1; then ok_pkgs+=("$p"); else missing+=("$p"); fi
  done
  ((${#missing[@]})) && warn "No disponibles en apt (se omiten): ${missing[*]}"
  ((${#ok_pkgs[@]})) && sudo apt-get install -y "${ok_pkgs[@]}"
}

# Mueve un archivo/dir existente (no symlink nuestro) a BACKUP_DIR
backup_path() {
  local p="$1"
  [[ -e $p || -L $p ]] || return 0
  if [[ -L $p && "$(readlink -f "$p")" == "$DOTS_DIR"/* ]]; then return 0; fi
  local rel="${p#"$HOME"/}"
  mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
  mv "$p" "$BACKUP_DIR/$rel"
  warn "Backup: ~/$rel -> $BACKUP_DIR/$rel"
}

# Descarga el binario de la última release de GitHub a ~/.local/bin
#   gh_release_install <owner/repo> <regex del asset> <binario1> [binario2...]
gh_release_install() {
  local repo="$1" pattern="$2"; shift 2
  local tmp url
  tmp="$(mktemp -d)"
  url="$(curl -fsSL "https://api.github.com/repos/$repo/releases/latest" \
        | jq -r --arg re "$pattern" '.assets[] | select(.name | test($re)) | .browser_download_url' | head -n1)"
  [[ -n $url && $url != null ]] || { rm -rf "$tmp"; die "No encontré asset '$pattern' en $repo"; }
  info "Descargando $url"
  curl -fsSL "$url" -o "$tmp/pkg"
  case "$url" in
    *.zip)    unzip -q "$tmp/pkg" -d "$tmp/x" ;;
    *.tar.gz|*.tgz) mkdir -p "$tmp/x" && tar -xzf "$tmp/pkg" -C "$tmp/x" ;;
    *) die "Formato no soportado: $url" ;;
  esac
  mkdir -p "$HOME/.local/bin"
  for b in "$@"; do
    local f; f="$(find "$tmp/x" -type f -name "$b" | head -n1)"
    [[ -n $f ]] || { rm -rf "$tmp"; die "No encontré '$b' dentro de $url"; }
    install -m 0755 "$f" "$HOME/.local/bin/$b"
    ok "$b -> ~/.local/bin/$b"
  done
  rm -rf "$tmp"
}
