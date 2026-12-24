#!/usr/bin/env bash
# Guarda en el repo lo que NO está enlazado con stow:
#   - ~/.config/hypr/UserConfigs y UserScripts (tus ajustes de Hyprland)
#   - ~/.config/hypr/waybar/UserModules
#   - el tema propio: estilo de Waybar, preset de animaciones, tema de rofi, estilo de swaync,
#     CSS de las apps GTK y paleta Qt
#   - /usr/local/bin/{settarget,screenshot,kitty_start,whichSystem.py}
#   - lista de paquetes instalados a mano (referencia)
# Lo que está en stow/ ya son symlinks: se guarda solo al editar.
# Uso: ./sync.sh [--commit]
source "$(dirname "$0")/scripts/lib.sh"

# Solo se guardan los archivos que TÚ cambiaste respecto a la versión instalada de KooL
# (se descarga una vez a ~/.cache para comparar). Así el repo no lleva ~190 plantillas
# de KooL y al restaurar no se pisan plantillas nuevas con versiones viejas.
HYPR="$HOME/.config/hypr"
if [[ -d $HYPR/UserConfigs ]]; then
  KVER=""
  for _v in "$HYPR"/v[0-9]*; do [[ -e $_v ]] && { KVER="$(basename "$_v")"; break; }; done
  KCACHE="$HOME/.cache/dotfiles-kali/kool-${KVER:-unknown}"
  if [[ -n $KVER && ! -d $KCACHE/config ]]; then
    info "Descargando KooL Hyprland-Dots $KVER para comparar"
    rm -rf "$KCACHE"; git init -q "$KCACHE"
    git -C "$KCACHE" fetch -q --depth 1 https://github.com/LinuxBeginnings/Hyprland-Dots.git \
      "refs/tags/Hyprland-Dots-$KVER" && git -C "$KCACHE" checkout -q FETCH_HEAD \
      || { warn "No pude descargar KooL $KVER; no se sincronizan UserConfigs"; rm -rf "$KCACHE"; }
  fi
  if [[ -d $KCACHE/config ]]; then
    for d in UserConfigs UserScripts; do
      rm -rf "$DOTS_DIR/hypr/$d"; mkdir -p "$DOTS_DIR/hypr/$d"
      ( cd "$HYPR/$d" && find . -type f ! -name '*.bak*' ! -name '.*' \
          ! -path './kitty-themes/01-Wallust.conf' -printf '%P\n' ) | while IFS= read -r rel; do
        if ! cmp -s "$HYPR/$d/$rel" "$KCACHE/config/hypr/$d/$rel"; then
          mkdir -p "$DOTS_DIR/hypr/$d/$(dirname "$rel")"
          cp -a "$HYPR/$d/$rel" "$DOTS_DIR/hypr/$d/$rel"
          echo "    hypr/$d/$rel"
        fi
      done
    done
    # El selector de temas de kitty de KooL escribe el include con la ruta absoluta
    # (/home/<usuario>/...): se guarda con ~ (kitty lo expande) para no publicar el usuario
    [[ -f $DOTS_DIR/hypr/UserConfigs/kitty.conf ]] && sed -i "s|^include $HOME/|include ~/|" "$DOTS_DIR/hypr/UserConfigs/kitty.conf"
    ok "hypr UserConfigs/UserScripts (solo cambios vs KooL $KVER)"
  fi
fi
WB="$HYPR/waybar"; [[ -d $WB ]] || WB="$HOME/.config/waybar"
[[ -f $WB/UserModules ]] && cp "$WB/UserModules" "$DOTS_DIR/hypr/waybar/UserModules" && ok "waybar UserModules"
# Tema propio: solo los archivos que ya están en el repo (no los 54 estilos de KooL)
for f in "$DOTS_DIR"/hypr/waybar/style/*.css "$DOTS_DIR"/hypr/animations/*.lua; do
  case $f in
    */style/*) src="$WB/style/$(basename "$f")" ;;
    *) src="$HYPR/animations/$(basename "$f")" ;;
  esac
  [[ -f $src ]] && ! cmp -s "$src" "$f" && cp "$src" "$f" && ok "tema: $(basename "$f")"
done
src="$HOME/.local/share/rofi/themes/Cyberpunk-Neon.rasi"; f="$DOTS_DIR/hypr/rofi/Cyberpunk-Neon.rasi"
[[ -f $src ]] && ! cmp -s "$src" "$f" && cp "$src" "$f" && ok "tema: rofi Cyberpunk-Neon.rasi"
# swaync: solo si el estilo activo es el del tema (si volviste al de KooL no se guarda)
src="$HOME/.config/swaync/style.css"; f="$DOTS_DIR/hypr/swaync/style.css"
grep -qs 'Cyberpunk-Neon' "$src" && ! cmp -s "$src" "$f" && cp "$src" "$f" && ok "tema: swaync style.css"
# apps GTK y paleta Qt (etapa desktop-theme)
for v in gtk-3.0 gtk-4.0; do
  src="$HOME/.config/$v/cyberpunk-neon.css"; f="$DOTS_DIR/hypr/gtk/$v/cyberpunk-neon.css"
  [[ -f $src ]] && ! cmp -s "$src" "$f" && cp "$src" "$f" && ok "tema: GTK $v/cyberpunk-neon.css"
done
src="$HOME/.config/qt6ct/colors/Cyberpunk-Neon.conf"; f="$DOTS_DIR/hypr/qt/Cyberpunk-Neon.conf"
[[ -f $src ]] && ! cmp -s "$src" "$f" && cp "$src" "$f" && ok "tema: paleta Qt Cyberpunk-Neon.conf"

for f in "$DOTS_DIR"/system/usr/local/bin/*; do
  src="/usr/local/bin/$(basename "$f")"
  [[ -f $src ]] && ! cmp -s "$src" "$f" && cp "$src" "$f" && ok "$(basename "$f")"
done

apt-mark showmanual | sort > "$DOTS_DIR/packages/apt-manual-snapshot.txt"
ok "packages/apt-manual-snapshot.txt (referencia, no se instala automáticamente)"

# Aviso si se cuelan rutas de tu home (revelan el usuario y no sirven en otra máquina)
if git -C "$DOTS_DIR" grep -nIF "$HOME/" -- . ':!packages/apt-manual-snapshot.txt' 2>/dev/null; then
  warn "Rutas absolutas de tu home arriba: cámbialas por ~ o \$HOME antes de hacer push."
fi

# Aviso si se cuelan secretos
if git -C "$DOTS_DIR" grep -nIE '(api[_-]?key|token|password|secret)\s*[:=]\s*\S{8,}' -- . ':!README.md' 2>/dev/null; then
  warn "Posibles secretos detectados arriba. Revisa antes de hacer push."
fi

git -C "$DOTS_DIR" status --short
if [[ ${1:-} == --commit ]]; then
  git -C "$DOTS_DIR" add -A
  git -C "$DOTS_DIR" commit -m "sync: $(date +%F_%H%M)" && ok "Commit creado (haz git push cuando quieras)"
fi
