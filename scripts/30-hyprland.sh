#!/usr/bin/env bash
# Hyprland con el instalador de LinuxBeginnings/Debian-Hyprland, adaptado a Kali:
#   --packages : usa los paquetes Hyprland de kali-rolling (misma versión que
#                compilaría el repo y se actualizan con 'apt full-upgrade').
#                Compilar desde fuente en Kali rolling se rompe con cada salto de libs.
#   --preset   : presets/kali-preset.sh (zsh OFF para no pisar tu .zshrc, SDDM OFF, etc.)
#
# Variables:
#   HYPR_REF   commit/rama del instalador (por defecto, el revisado al crear este repo)
#   HYPR_DIR   dónde clonarlo (por defecto ~/Debian-Hyprland)
source "$(dirname "$0")/lib.sh"
require_not_root

HYPR_REPO="https://github.com/LinuxBeginnings/Debian-Hyprland.git"
HYPR_REF="${HYPR_REF:-a5062f5103df133a8a7381e8c61af4b243505004}"   # revisado el 2026-12-20 (Hyprland v0.57.2)
HYPR_DIR="${HYPR_DIR:-$HOME/Debian-Hyprland}"

warn "El README de Debian-Hyprland dice que Kali NO está soportado oficialmente."
warn "Por eso este paso usa modo paquetes y un preset conservador."
if [[ ! -s /etc/timeshift/timeshift.json ]] || ! sudo timeshift --list 2>/dev/null | grep -q '>'; then
  warn "No veo snapshots de Timeshift. Recomendado: ./install.sh snapshot"
  read -rp "¿Continuar sin snapshot? [y/N] " a; [[ ${a,,} == y ]] || exit 1
fi

# Clonar / actualizar en el ref fijado
if [[ ! -d $HYPR_DIR/.git ]]; then
  git init -q "$HYPR_DIR"
  git -C "$HYPR_DIR" remote add origin "$HYPR_REPO"
fi
git -C "$HYPR_DIR" fetch -q --depth 1 origin "$HYPR_REF"
git -C "$HYPR_DIR" checkout -q --force FETCH_HEAD
ok "Debian-Hyprland en $(git -C "$HYPR_DIR" log -1 --format='%h %cs %s')"

cp "$DOTS_DIR/presets/kali-preset.sh" "$HYPR_DIR/kali-preset.sh"

# Fix Kali: nwg-dock-hyprland (Go/gotk4) necesita gobject-introspection-1.0.pc.
# En Kali libgtk-3-dev ya no lo arrastra y el build aborta TODO 01-hypr-pkgs.sh
# ("Package 'gobject-introspection-1.0' not found"). Visto el 2026-12-20.
sudo apt-get install -y libgirepository1.0-dev

# Debe ejecutarse desde la raíz del repo (lo exige el propio instalador)
cd "$HYPR_DIR" || die "No puedo entrar en $HYPR_DIR"
chmod +x install.sh
./install.sh --packages --preset kali-preset.sh "$@"

ok "Instalación de Hyprland terminada. Siguiente: ./install.sh dotfiles hypr-post"
info "Logs del instalador: $HYPR_DIR/Install-Logs/"
