#!/usr/bin/env bash
# Tema de login SDDM: Keyitdev/sddm-astronaut-theme
#   https://github.com/Keyitdev/sddm-astronaut-theme
#
# Hace lo mismo que el setup.sh oficial, pero sin menú interactivo y SIN añadir
# el repo APT de charm.sh (setup.sh lo añade solo para instalar 'gum').
#
# Variables:
#   SDDM_THEME_VARIANT  variante (archivo de Themes/ sin .conf). Por defecto: post-apocalyptic_hacker
#                       Opciones: astronaut black_hole cyberpunk hyprland_kath jake_the_dog
#                       japanese_aesthetic pixel_sakura pixel_sakura_static
#                       post-apocalyptic_hacker purple_leaves
#   SDDM_THEME_REF      commit/rama (por defecto el que está instalado: abb3163, 2026-09-18)
source "$(dirname "$0")/lib.sh"
require_not_root

REPO="https://github.com/Keyitdev/sddm-astronaut-theme.git"
REF="${SDDM_THEME_REF:-abb3163c724935af888ba5ea9ac0c4f22afd8048}"
VARIANT="${SDDM_THEME_VARIANT:-post-apocalyptic_hacker}"
NAME="sddm-astronaut-theme"
DST="/usr/share/sddm/themes/$NAME"

info "Dependencias Qt6 del tema"
sudo apt-get install -y sddm qt6-svg-dev qml6-module-qtquick-virtualkeyboard \
  qt6-multimedia-dev qml6-module-qtmultimedia qml6-module-qtquick-controls \
  qml6-module-qtquick-effects libxcb-cursor0

tmp="$(mktemp -d)"
git init -q "$tmp"
git -C "$tmp" fetch -q --depth 1 "$REPO" "$REF"
git -C "$tmp" checkout -q FETCH_HEAD
ok "Tema en $(git -C "$tmp" log -1 --format='%h %cs')"
[[ -f $tmp/Themes/$VARIANT.conf ]] || die "No existe la variante '$VARIANT' (mira $tmp/Themes)"

# Instalar (backup del anterior)
if [[ -d $DST ]]; then
  sudo rm -rf "$DST.bak"
  sudo mv "$DST" "$DST.bak"
fi
sudo mkdir -p "$DST"
sudo cp -r "$tmp"/. "$DST"/
sudo rm -rf "$DST/.git" "$DST/.github"

# Fuentes del tema (Fragile Bombers, Orbitron, etc.)
sudo cp -r "$DST/Fonts"/* /usr/share/fonts/
sudo fc-cache -f >/dev/null

# Variante elegida
sudo sed -i "s|^ConfigFile=.*|ConfigFile=Themes/${VARIANT}.conf|" "$DST/metadata.desktop"

# Activar el tema. /etc/sddm.conf se lee al final y gana sobre /etc/sddm.conf.d/kde_settings.conf
[[ -f /etc/sddm.conf ]] && sudo cp -a /etc/sddm.conf "/etc/sddm.conf.bak-$(date +%F-%H%M%S)"
printf '[Theme]\nCurrent=%s\n' "$NAME" | sudo tee /etc/sddm.conf >/dev/null
sudo mkdir -p /etc/sddm.conf.d
printf '[General]\nInputMethod=qtvirtualkeyboard\n' | sudo tee /etc/sddm.conf.d/virtualkbd.conf >/dev/null

# Overrides propios: SDDM carga <ConfigFile>.user encima del .conf del tema.
# En post-apocalyptic_hacker el selector de sesión ("Session (...)") es café oscuro
# sobre fondo oscuro y casi no se ve: se aclara para poder elegir Hyprland.
SESSION_COLOR="${SDDM_SESSION_COLOR:-#e8d5b0}"
printf '[General]\nSessionButtonTextColor="%s"\nHoverSessionButtonTextColor="#fc2e64"\nDropdownTextColor="#f2e6d0"\n' \
  "$SESSION_COLOR" | sudo tee "$DST/Themes/${VARIANT}.conf.user" >/dev/null
ok "Override: $DST/Themes/${VARIANT}.conf.user (selector de sesión en $SESSION_COLOR)"

rm -rf "$tmp"
ok "SDDM: $NAME / $VARIANT"
info "Vista previa sin cerrar sesión: sddm-greeter-qt6 --test-mode --theme $DST"
