#!/usr/bin/env bash
# Tema Cyberpunk-Neon para el resto del escritorio (ejecutar DESPUÉS de hypr-post):
#  1. GTK: adw-gtk3 (release fijada, sha256) en ~/.themes + nuestro CSS en
#     ~/.config/gtk-3.0 y gtk-4.0 (Thunar, Mousepad, pavucontrol, Loupe, ...)
#  2. Iconos: candy-icons + Sweet-folders (commits fijados) en ~/.icons y el
#     tema envoltorio Cyberpunk-Neon que los une
#  3. Cursor: Cyberpunk-Neon-Cursors, generado desde Bibata (commit fijado)
#     en formato Xcursor + hyprcursor
#  4. Qt: paleta Cyberpunk-Neon para qt5ct/qt6ct (Wireshark y demás apps Qt)
#  5. Lo activa todo (gsettings, settings.ini, cursor de Hyprland) salvo
#     HTB_SET_STYLE=0. Antes de cambiar un archivo lo copia a ~/.dotfiles-backup.
# Otras carpetas: CPN_FOLDERS=Sweet-Rainbow (o Sweet-Teal, Sweet-Purple-Filled, ...)
source "$(dirname "$0")/lib.sh"
require_not_root

ADW_VER=v6.5
ADW_SHA256=a81780fadfc432be0fc3d89c4ebb41aa28e4f032d42c36f9789c57dd10cfa41c
CANDY_COMMIT=750fe2ca7909a721179ec34336042b15808d8ab9
SWEETF_COMMIT=40a5d36e50437901c7eaa1119bb9ae8006e2fe5c
BIBATA_COMMIT=35ccfe209a808e40d6c2ca60a46cbe4faf68b690   # v2.0.7

FOLDERS="${CPN_FOLDERS:-Sweet-Purple}"
APPLY="${HTB_SET_STYLE:-1}"
GTK_THEME_NAME=adw-gtk3-dark
ICON_THEME=Cyberpunk-Neon
CURSOR_THEME=Cyberpunk-Neon-Cursors
CURSOR_SIZE=24
THEMES="$HOME/.themes"
ICONS="$HOME/.icons"
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/dotfiles-kali"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$THEMES" "$ICONS" "$CACHE"

# Descarga un repo de GitHub en un commit exacto (el hash garantiza el contenido)
fetch_commit() {
  local repo=$1 commit=$2 dir=$3
  if [[ "$(git -C "$dir" rev-parse HEAD 2>/dev/null)" == "$commit" ]]; then return 0; fi
  info "Descargando $repo @ ${commit:0:7}"
  rm -rf "$dir" && mkdir -p "$dir"
  git -C "$dir" init -q
  git -C "$dir" fetch -q --depth 1 "https://github.com/$repo.git" "$commit"
  git -C "$dir" -c advice.detachedHead=false checkout -q FETCH_HEAD
  [[ "$(git -C "$dir" rev-parse HEAD)" == "$commit" ]] || die "$repo: commit inesperado"
}

# Copia el contenido de un directorio sin su .git
copy_tree() {
  rm -rf "$2" && mkdir -p "$2"
  tar -C "$1" --exclude=.git -cf - . | tar -C "$2" -xf -
}

# Copia de seguridad de un archivo antes de modificarlo
backup_copy() {
  [[ -f $1 ]] || return 0
  local rel="${1#"$HOME"/}"
  mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
  cp -a "$1" "$BACKUP_DIR/$rel"
}

# ini_set <archivo> <clave> <valor>: crea o reemplaza clave=valor en [Settings]
ini_set() {
  local f=$1 k=$2 v=$3
  [[ -f $f ]] || printf '[Settings]\n' > "$f"
  if grep -q "^$k=" "$f"; then sed -i "s|^$k=.*|$k=$v|" "$f"
  else sed -i "/^\[Settings\]/a $k=$v" "$f"; fi
}

icon_cache() { have gtk-update-icon-cache && gtk-update-icon-cache -q -f -t "$1" 2>/dev/null || true; }

# ---------------------------------------------------------------- 1. GTK
if [[ "$(cat "$THEMES/$GTK_THEME_NAME/.dotfiles-kali" 2>/dev/null)" != "$ADW_VER" ]]; then
  info "Descargando adw-gtk3 $ADW_VER"
  curl -fsSL -o "$TMP/adw.tar.xz" \
    "https://github.com/lassekongo83/adw-gtk3/releases/download/$ADW_VER/adw-gtk3$ADW_VER.tar.xz"
  echo "$ADW_SHA256  $TMP/adw.tar.xz" | sha256sum -c --quiet - || die "adw-gtk3: sha256 no coincide"
  rm -rf "$THEMES/adw-gtk3" "$THEMES/adw-gtk3-dark"
  tar -xJf "$TMP/adw.tar.xz" -C "$THEMES" --no-same-owner
  echo "$ADW_VER" > "$THEMES/$GTK_THEME_NAME/.dotfiles-kali"
fi
ok "Tema GTK adw-gtk3 $ADW_VER en ~/.themes"

for v in gtk-3.0 gtk-4.0; do
  d="$HOME/.config/$v"
  mkdir -p "$d"
  cp "$DOTS_DIR/hypr/gtk/$v/cyberpunk-neon.css" "$d/cyberpunk-neon.css"
  if [[ $APPLY == 1 ]] && ! grep -qs 'cyberpunk-neon.css' "$d/gtk.css"; then
    backup_copy "$d/gtk.css"
    printf '/* dotfiles-kali: tema Cyberpunk-Neon (borra esta línea para quitarlo) */\n@import url("cyberpunk-neon.css");\n' > "$d/gtk.css"
  fi
done
ok "CSS Cyberpunk-Neon en ~/.config/gtk-3.0 y gtk-4.0"

# ---------------------------------------------------------------- 2. Iconos
fetch_commit EliverLara/candy-icons "$CANDY_COMMIT" "$CACHE/candy-icons"
fetch_commit EliverLara/Sweet-folders "$SWEETF_COMMIT" "$CACHE/Sweet-folders"
[[ -d $CACHE/Sweet-folders/$FOLDERS ]] || die "No existe la variante de carpetas '$FOLDERS' en Sweet-folders"

copy_tree "$CACHE/candy-icons" "$ICONS/candy-icons"
rm -rf "$ICONS/candy-icons/preview"
copy_tree "$CACHE/Sweet-folders/$FOLDERS" "$ICONS/$FOLDERS"
cp "$CACHE/Sweet-folders/LICENSE" "$ICONS/$FOLDERS/LICENSE"

# Envoltorio: une carpetas + apps y cubre las carpetas que Sweet no trae
W="$ICONS/$ICON_THEME"
rm -rf "$W" && mkdir -p "$W/places/scalable"
sed "s|^Inherits=Sweet-Purple,|Inherits=$FOLDERS,|" "$DOTS_DIR/hypr/icons/$ICON_THEME/index.theme" > "$W/index.theme"
if [[ -f $ICONS/$FOLDERS/Places/48/folder.svg ]]; then
  for n in folder-open folder-drag-accept folder-visiting folder-remote; do
    cp "$ICONS/$FOLDERS/Places/48/folder.svg" "$W/places/scalable/$n.svg"
  done
fi
# tipos de archivo que candy no tiene -> su icono genérico de candy (si no, breeze gris)
python3 -I "$DOTS_DIR/scripts/cyberpunk-icon-aliases.py" "$W" "$ICONS/candy-icons" >/dev/null
for t in candy-icons "$FOLDERS" "$ICON_THEME"; do icon_cache "$ICONS/$t"; done
ok "Iconos: $ICON_THEME (carpetas $FOLDERS + candy-icons) en ~/.icons"

# ---------------------------------------------------------------- 3. Cursor
CURSOR_OK=0
if have xcursorgen && have hyprcursor-util \
   && python3 -I -c 'import gi; gi.require_version("GdkPixbuf", "2.0")' 2>/dev/null; then
  fetch_commit ful1e5/Bibata_Cursor "$BIBATA_COMMIT" "$CACHE/Bibata_Cursor"
  stamp="$BIBATA_COMMIT $(sha256sum "$DOTS_DIR/scripts/cyberpunk-cursor.py" | cut -d' ' -f1)"
  if [[ "$(cat "$ICONS/$CURSOR_THEME/.dotfiles-kali" 2>/dev/null)" != "$stamp" ]]; then
    info "Generando el cursor $CURSOR_THEME (~20 s)"
    python3 -I "$DOTS_DIR/scripts/cyberpunk-cursor.py" "$CACHE/Bibata_Cursor" "$ICONS/$CURSOR_THEME" \
      --name "$CURSOR_THEME" > "$TMP/cursor.log" || { cat "$TMP/cursor.log"; die "Falló la generación del cursor"; }
    echo "$stamp" > "$ICONS/$CURSOR_THEME/.dotfiles-kali"
  fi
  CURSOR_OK=1
  ok "Cursor $CURSOR_THEME en ~/.icons"
else
  warn "Para el cursor faltan xcursorgen / hyprcursor-util / GdkPixbuf: sudo apt install x11-apps hyprcursor-util gir1.2-gdkpixbuf-2.0 librsvg2-common"
fi

# ---------------------------------------------------------------- 4. Qt
for q in qt5ct qt6ct; do
  d="$HOME/.config/$q"
  mkdir -p "$d/colors"
  cp "$DOTS_DIR/hypr/qt/Cyberpunk-Neon.conf" "$d/colors/Cyberpunk-Neon.conf"
  if [[ $APPLY == 1 && -f $d/$q.conf ]]; then
    backup_copy "$d/$q.conf"
    # shellcheck disable=SC2016  # $HOME literal: qt5ct/qt6ct lo expanden
    sed -i -E \
      -e 's|^color_scheme_path=.*|color_scheme_path=$HOME/.config/'"$q"'/colors/Cyberpunk-Neon.conf|' \
      -e 's|^custom_palette=.*|custom_palette=true|' \
      -e "s|^icon_theme=.*|icon_theme=$ICON_THEME|" "$d/$q.conf"
  fi
done
ok "Paleta Qt Cyberpunk-Neon para qt5ct/qt6ct"

# ---------------------------------------------------------------- 5. Activar
if [[ $APPLY != 1 ]]; then
  info "HTB_SET_STYLE=0: instalado sin activar (elígelo en nwg-look / qt6ct)"
  exit 0
fi

if have gsettings; then
  gsettings set org.gnome.desktop.interface gtk-theme "$GTK_THEME_NAME"
  gsettings set org.gnome.desktop.interface icon-theme "$ICON_THEME"
  gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
  if ((CURSOR_OK)); then
    gsettings set org.gnome.desktop.interface cursor-theme "$CURSOR_THEME"
    gsettings set org.gnome.desktop.interface cursor-size "$CURSOR_SIZE"
  fi
fi

for v in gtk-3.0 gtk-4.0; do
  f="$HOME/.config/$v/settings.ini"
  backup_copy "$f"
  ini_set "$f" gtk-theme-name "$GTK_THEME_NAME"
  ini_set "$f" gtk-icon-theme-name "$ICON_THEME"
  ini_set "$f" gtk-application-prefer-dark-theme true
  ((CURSOR_OK)) && ini_set "$f" gtk-cursor-theme-name "$CURSOR_THEME"
  ((CURSOR_OK)) && ini_set "$f" gtk-cursor-theme-size "$CURSOR_SIZE"
done

XS="$HOME/.config/xsettingsd/xsettingsd.conf"
if [[ -f $XS ]]; then
  backup_copy "$XS"
  sed -i -e "s|^Net/ThemeName .*|Net/ThemeName \"$GTK_THEME_NAME\"|" \
         -e "s|^Net/IconThemeName .*|Net/IconThemeName \"$ICON_THEME\"|" "$XS"
  ((CURSOR_OK)) && sed -i "s|^Gtk/CursorThemeName .*|Gtk/CursorThemeName \"$CURSOR_THEME\"|" "$XS"
fi

if ((CURSOR_OK)); then
  # cursor por defecto para apps que no leen gsettings (XWayland, Java, ...)
  backup_copy "$ICONS/default/index.theme"
  mkdir -p "$ICONS/default"
  printf '[Icon Theme]\nName=Default\nInherits=%s\n' "$CURSOR_THEME" > "$ICONS/default/index.theme"

  # Hyprland: variables de cursor en UserConfigs (se cargan después de las de KooL)
  UENV="$HOME/.config/hypr/UserConfigs/user_env.lua"
  if [[ -f $UENV ]] && ! grep -q 'dotfiles-kali: cursor Cyberpunk-Neon' "$UENV"; then
    backup_copy "$UENV"
    cat >> "$UENV" <<EOF

-- >>> dotfiles-kali: cursor Cyberpunk-Neon >>>
hl.env("XCURSOR_THEME", "$CURSOR_THEME")
hl.env("XCURSOR_SIZE", "$CURSOR_SIZE")
hl.env("HYPRCURSOR_THEME", "$CURSOR_THEME")
hl.env("HYPRCURSOR_SIZE", "$CURSOR_SIZE")
-- <<< dotfiles-kali: cursor Cyberpunk-Neon <<<
EOF
  fi
  if have hyprctl && [[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]]; then
    hyprctl setcursor "$CURSOR_THEME" "$CURSOR_SIZE" >/dev/null || true
  fi
fi

ok "Tema de escritorio Cyberpunk-Neon activado. Las apps abiertas lo toman al reabrirlas."
info "Para volver atrás: nwg-look (GTK, iconos, cursor) y qt6ct (Qt); backups en $BACKUP_DIR"
