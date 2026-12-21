#!/usr/bin/env bash
# Enlaza los paquetes de stow/ en $HOME (symlinks) e instala los scripts de /usr/local/bin.
# Lo que ya exista y choque se mueve a ~/.dotfiles-backup/<fecha>/ (nunca se borra).
source "$(dirname "$0")/lib.sh"
require_not_root
have stow || sudo apt-get install -y stow

PKGS=("$@")
if ((${#PKGS[@]} == 0)); then
  mapfile -t PKGS < <(find "$DOTS_DIR/stow" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort)
fi

# Carpetas de $HOME que no son tuyas (p.ej. creadas con sudo) impiden el backup/stow.
# Se detectan antes de tocar nada y se devuelven a tu usuario.
mapfile -t BAD_DIRS < <(
  for pkg in "${PKGS[@]}"; do
    src="$DOTS_DIR/stow/$pkg"; [[ -d $src ]] || continue
    find "$src" -mindepth 1 -type d -printf '%P\n'
  done | sort -u | while IFS= read -r rel; do
    d="$HOME/$rel"
    [[ -d $d && ! -L $d && ! -w $d ]] && echo "$d"
  done
)
if ((${#BAD_DIRS[@]})); then
  warn "Estas carpetas no son de $USER (se crearon con sudo):"
  printf '      %s\n' "${BAD_DIRS[@]}"
  info "Corrigiendo propietario con sudo chown -R $USER:$USER"
  sudo chown -R "$USER:$USER" "${BAD_DIRS[@]}"
fi

for pkg in "${PKGS[@]}"; do
  src="$DOTS_DIR/stow/$pkg"
  [[ -d $src ]] || { warn "No existe el paquete $pkg"; continue; }
  # Respaldar conflictos (archivos reales o symlinks ajenos)
  while IFS= read -r -d '' f; do
    rel="${f#"$src"/}"
    backup_path "$HOME/$rel"
  done < <(find "$src" \( -type f -o -type l \) -print0)
  stow --no-folding -d "$DOTS_DIR/stow" -t "$HOME" -R "$pkg"
  ok "stow $pkg"
done

# Estado local que no se versiona
mkdir -p "$HOME/.config/bin"
[[ -e $HOME/.config/bin/target ]] || : > "$HOME/.config/bin/target"

# Scripts del sistema (settarget, screenshot, kitty_start, whichSystem.py)
for f in "$DOTS_DIR"/system/usr/local/bin/*; do
  dst="/usr/local/bin/$(basename "$f")"
  if ! cmp -s "$f" "$dst" 2>/dev/null; then
    [[ -e $dst ]] && sudo cp -a "$dst" "$dst.bak-$(date +%F-%H%M%S)"
    sudo install -m 0755 "$f" "$dst"
    ok "instalado $dst"
  fi
done

# Wallpapers -> donde los busca KooL (SUPER+W)
mkdir -p "$HOME/Pictures/wallpapers"
cp -n "$DOTS_DIR"/wallpapers/* "$HOME/Pictures/wallpapers/" 2>/dev/null || true

ok "Dotfiles enlazados. Abre una terminal nueva o: exec zsh"
