#!/usr/bin/env bash
# Herramientas que no están en los repos de Kali -> última release de GitHub en ~/.local/bin
#   yazi (gestor de archivos TUI), lazydocker, dive (inspeccionar capas de imágenes Docker)
source "$(dirname "$0")/lib.sh"
require_not_root
have jq || sudo apt-get install -y jq
have unzip || sudo apt-get install -y unzip

FORCE="${FORCE:-0}"
need() { [[ $FORCE == 1 ]] || ! have "$1"; }

need yazi       && gh_release_install sxyazi/yazi 'yazi-x86_64-unknown-linux-gnu\.zip$' yazi ya
need lazydocker && gh_release_install jesseduffield/lazydocker 'lazydocker_.*_Linux_x86_64\.tar\.gz$' lazydocker
need dive       && gh_release_install wagoodman/dive 'dive_.*_linux_amd64\.tar\.gz$' dive

ok "Herramientas GitHub listas (actualizar: FORCE=1 ./install.sh tools)"
