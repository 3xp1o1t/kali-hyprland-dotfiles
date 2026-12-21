#!/usr/bin/env bash
# Punto de restauración con Timeshift (modo rsync: tu / es ext4, no btrfs).
# Timeshift NO incluye /home por defecto: tu home se recupera con este repo.
source "$(dirname "$0")/lib.sh"
require_not_root

COMMENT="${1:-dotfiles-kali $(date +%F_%H%M)}"
have timeshift || { info "Instalando timeshift"; sudo apt-get update && sudo apt-get install -y timeshift; }

ROOT_DEV="$(findmnt -no SOURCE /)"
FREE_GB="$(df -BG --output=avail / | tail -1 | tr -dc 0-9)"
info "Dispositivo raíz: $ROOT_DEV — libre: ${FREE_GB}G"
(( FREE_GB > 30 )) || die "Menos de 30G libres; libera espacio antes de crear el snapshot."

if [[ ! -s /etc/timeshift/timeshift.json ]]; then
  info "Primera vez: configurando Timeshift en $ROOT_DEV (rsync)"
  sudo timeshift --create --snapshot-device "$ROOT_DEV" --comments "$COMMENT" --tags O
else
  sudo timeshift --create --comments "$COMMENT" --tags O
fi
sudo timeshift --list
ok "Snapshot creado. Para restaurar: sudo timeshift --restore  (o la GUI: sudo timeshift-gtk)"
