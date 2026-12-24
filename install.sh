#!/usr/bin/env bash
# dotfiles-kali — instalador por etapas
#
#   ./install.sh                 menú de ayuda
#   ./install.sh all             instalación completa (orden recomendado)
#   ./install.sh restore         recuperar la terminal/config tras romper algo
#   ./install.sh <etapa> [...]   etapas sueltas, en el orden dado
#
# Etapas:
#   snapshot   punto de restauración Timeshift
#   packages   paquetes apt base, p10k, tpm, atuin, zsh por defecto
#   tools      yazi, lazydocker, dive (releases de GitHub)
#   docker     docker.io + docker rootless
#   sddm-theme tema de login sddm-astronaut (SDDM_THEME_VARIANT=...)
#   hyprland   Debian-Hyprland en modo paquetes + KooL dots
#   dotfiles   enlaza stow/ en $HOME + scripts /usr/local/bin
#   hypr-post  keybinds TUIs + módulos HTB de waybar + tus UserConfigs
#   desktop-theme  apps GTK/Qt, iconos y cursor Cyberpunk-Neon
#   extras     paquetes de packages/apt-extra.txt
set -Eeuo pipefail
cd "$(dirname "$0")"
S=./scripts

run() {
  case "$1" in
    snapshot)  $S/00-snapshot.sh "${2:-pre-dotfiles-kali}" ;;
    packages)  $S/10-packages.sh ;;
    tools)     $S/15-github-tools.sh ;;
    docker)    $S/20-docker.sh ;;
    sddm-theme) $S/25-sddm-theme.sh ;;
    hyprland)  $S/30-hyprland.sh ;;
    dotfiles)  $S/50-dotfiles.sh ;;
    hypr-post) $S/60-hypr-post.sh ;;
    desktop-theme) $S/65-desktop-theme.sh ;;
    extras)    source $S/lib.sh; sudo apt-get update; apt_install_list packages/apt-extra.txt ;;
    *) echo "Etapa desconocida: $1"; exit 1 ;;
  esac
}

usage() { sed -n '2,19p' "$0" | sed 's/^# \{0,1\}//'; }

[[ $# -eq 0 ]] && { usage; exit 0; }
[[ $EUID -ne 0 ]] || { echo "No uses sudo/root: ./install.sh <etapa>"; exit 1; }

case "$1" in
  all)
    for st in snapshot packages tools docker sddm-theme hyprland dotfiles hypr-post desktop-theme; do
      echo -e "\n========== $st ==========\n"; run "$st"
    done
    echo -e "\nListo. Reinicia y elige 'Hyprland' en SDDM (ruedita/menú de sesión)." ;;
  restore)
    for st in packages tools dotfiles; do run "$st"; done
    [[ -d $HOME/.config/hypr/UserConfigs ]] && run hypr-post
    echo "Restaurado. Abre una terminal nueva." ;;
  -h|--help|help) usage ;;
  *) for st in "$@"; do run "$st"; done ;;
esac
