#!/usr/bin/env bash
# Ajustes sobre KooL Hyprland-Dots (ejecutar DESPUÉS de 30-hyprland.sh):
#  1. Restaura tus UserConfigs/UserScripts guardados con sync.sh (si hay)
#  2. Añade los keybinds de yazi/lazydocker/lazygit/btop (idempotente)
#  3. Añade los módulos HTB a ~/.config/hypr/waybar/UserModules (idempotente)
#  4. Crea el layout de Waybar TOP-HTB-Kali y lo activa salvo HTB_SET_LAYOUT=0
#  5. Instala el tema Cyberpunk-Neon (Waybar, rofi, swaync y preset de animaciones) y lo
#     activa salvo HTB_SET_STYLE=0. Los bordes/blur de Hyprland van en UserConfigs (paso 1).
source "$(dirname "$0")/lib.sh"
require_not_root

HYPR="$HOME/.config/hypr"
[[ -d $HYPR/UserConfigs ]] || die "No existe $HYPR/UserConfigs: instala primero Hyprland + KooL dots (./install.sh hyprland)"

# 1. Restaurar configs guardadas
for d in UserConfigs UserScripts; do
  if [[ -n "$(find "$DOTS_DIR/hypr/$d" -type f 2>/dev/null | head -1)" ]]; then
    mkdir -p "$BACKUP_DIR/.config/hypr"
    cp -a "$HYPR/$d" "$BACKUP_DIR/.config/hypr/$d"
    cp -a "$DOTS_DIR/hypr/$d/." "$HYPR/$d/"
    ok "Restaurado ~/.config/hypr/$d desde el repo (backup en $BACKUP_DIR)"
  fi
done

# 2. Keybinds
KB="$HYPR/UserConfigs/user_keybinds.lua"
if [[ -f $KB ]]; then
  # Reemplaza el bloque entre marcas (o lo añade) para que los cambios del repo se apliquen
  cp -a "$KB" "$KB.bak-$(date +%F-%H%M%S)"
  python3 -I - "$KB" "$DOTS_DIR/hypr/kali-keybinds.lua" <<'PYKB'
import re, sys
kb, blk = sys.argv[1], sys.argv[2]
t = open(kb).read(); b = open(blk).read().strip()
pat = re.compile(r"-- >>> dotfiles-kali keybinds >>>.*?-- <<< dotfiles-kali keybinds <<<", re.S)
t = pat.sub(lambda m: b, t) if pat.search(t) else t.rstrip() + "\n\n" + b + "\n"
open(kb, "w").write(t)
PYKB
  ok "Keybinds de dotfiles-kali aplicados en $KB"
fi

# 3. Waybar UserModules
WB="$HOME/.config/hypr/waybar"; [[ -d $WB ]] || WB="$HOME/.config/waybar"   # KooL >= 2026 usa hypr/waybar
UM="$WB/UserModules"
if [[ -f $UM ]] && ! grep -q 'custom/htb-vpn' "$UM"; then
  cp -a "$UM" "$UM.bak-$(date +%F-%H%M%S)"
  python3 -I - "$UM" "$DOTS_DIR/hypr/waybar/htb-modules.jsonc" <<'PY'
import re, sys
um, mod = sys.argv[1], sys.argv[2]
text = open(um).read()
block = "\n".join(l for l in open(mod).read().splitlines() if not l.lstrip().startswith("//"))
start = text.index("{") + 1
end = text.rindex("}")
inner = text[start:end]
# ¿hay módulos ya definidos? (ignorando comentarios)
stripped = re.sub(r"/\*.*?\*/|//[^\n]*", "", inner, flags=re.S).strip()
sep = ",\n" if stripped else "\n"
text = text[:start] + "\n" + block.strip() + sep + inner + text[end:]
open(um, "w").write(text)
PY
  ok "Módulos custom/htb-vpn y custom/htb-target añadidos a $UM"
  info "Agrégalos a tu layout: edita $WB/config y pon \"custom/htb-vpn\", \"custom/htb-target\" en modules-right"
fi

# 4. Layout propio con los módulos HTB (KooL conserva los layouts propios en configs/)
LAYOUT="$WB/configs/TOP-HTB-Kali"
if [[ -f $WB/configs/TOP-Default && ! -f $LAYOUT ]]; then
  python3 -I "$DOTS_DIR/scripts/htb-waybar-layout.py" "$WB/configs/TOP-Default" "$LAYOUT"
  ok "Layout de waybar creado: $LAYOUT"
fi
if [[ -f $LAYOUT && ${HTB_SET_LAYOUT:-1} == 1 ]]; then
  ln -sfn "$LAYOUT" "$WB/config"
  ok "Waybar usa TOP-HTB-Kali (cámbialo con SUPER+ALT+B)"
fi

# 5. Tema Cyberpunk-Neon: archivos propios en las carpetas que leen los menús de KooL
#    (SUPER+CTRL+B estilos de Waybar, SUPER+SHIFT+A animaciones)
if [[ -d $WB/style ]]; then
  cp -a "$DOTS_DIR"/hypr/waybar/style/*.css "$WB/style/"
  if [[ ${HTB_SET_STYLE:-1} == 1 ]]; then
    ln -sfn "$WB/style/Cyberpunk-Neon.css" "$WB/style.css"
    ok "Waybar usa el estilo Cyberpunk-Neon (cámbialo con SUPER+CTRL+B)"
  fi
fi
if [[ -d $HYPR/animations ]]; then
  cp -a "$DOTS_DIR"/hypr/animations/*.lua "$HYPR/animations/"
  ok "Preset de animaciones Cyberpunk disponible (SUPER+SHIFT+A)"
fi

# rofi: en ~/.local/share/rofi/themes porque KooL reemplaza hypr/rofi/themes al actualizar.
# El selector (SUPER+CTRL+R) lo lista y activa añadiendo un @theme al final de config.rasi;
# aquí se hace lo mismo y se comentan los @theme anteriores (el selector no lo consigue).
ROFI_THEMES="$HOME/.local/share/rofi/themes"
mkdir -p "$ROFI_THEMES/cyberpunk-neon"
cp -a "$DOTS_DIR/hypr/rofi/Cyberpunk-Neon.rasi" "$ROFI_THEMES/"
cp -a "$DOTS_DIR"/hypr/rofi/cyberpunk-neon/*.png "$ROFI_THEMES/cyberpunk-neon/"
ROFI_CFG="$HYPR/rofi/config.rasi"
if [[ -f $ROFI_CFG && ${HTB_SET_STYLE:-1} == 1 ]]; then
  if [[ "$(grep -E '^\s*@theme' "$ROFI_CFG" | tail -1)" != *Cyberpunk-Neon.rasi* ]]; then
    cp -a "$ROFI_CFG" "$ROFI_CFG.bak-$(date +%F-%H%M%S)"
    sed -i -E 's|^(\s*)@theme|\1//@theme|' "$ROFI_CFG"
    # el ~ es literal a propósito: lo expande rofi
    # shellcheck disable=SC2088
    printf '@theme "~/.local/share/rofi/themes/Cyberpunk-Neon.rasi"\n' >> "$ROFI_CFG"
  fi
  ok "rofi usa el tema Cyberpunk-Neon (cámbialo con SUPER+CTRL+R)"
fi

# swaync: el estilo de KooL se conserva una vez en style-kool.css para poder volver
SWAYNC="$HOME/.config/swaync"
if [[ -d $SWAYNC && ${HTB_SET_STYLE:-1} == 1 ]]; then
  [[ -f $SWAYNC/style.css && ! -f $SWAYNC/style-kool.css ]] && cp -a "$SWAYNC/style.css" "$SWAYNC/style-kool.css"
  cp "$DOTS_DIR/hypr/swaync/style.css" "$SWAYNC/style.css"
  if have swaync-client && pgrep -x swaync >/dev/null; then swaync-client -rs >/dev/null 2>&1 || true; fi
  ok "Notificaciones (swaync) con el estilo Cyberpunk-Neon (original: $SWAYNC/style-kool.css)"
fi

if have hyprctl && [[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]]; then
  hyprctl reload >/dev/null || true
  # KooL gestiona waybar con WaybarStartup.sh (serializa arranques); usarlo si existe
  if [[ -x $HOME/.config/hypr/scripts/WaybarStartup.sh ]]; then
    setsid -f "$HOME/.config/hypr/scripts/WaybarStartup.sh" --restart >/dev/null 2>&1 || true
  else
    pkill -SIGUSR2 waybar 2>/dev/null || true
  fi
fi
ok "Ajustes de Hyprland aplicados"
