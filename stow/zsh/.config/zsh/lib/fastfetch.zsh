# fastfetch con logo de Kali + estado HTB — dotfiles-kali
# Se carga desde el principio de ~/.zshrc, ANTES del instant prompt de powerlevel10k:
# p10k avisa ("Console output during zsh initialization") de cualquier salida
# posterior al preámbulo, incluido el primer precmd.

# Logo: el dragón de Kali del sistema (plymouth) como arte braille con el degradado de
# catppuccin. Se genera una vez en ~/.cache; si no se puede, usa el logo ASCII de Kali.
# Regenerar (p. ej. otro ancho): rm ~/.cache/dotfiles-kali/kali-logo.ansi
_ff_logo() {
  local src=/usr/share/plymouth/themes/kali/kali-logo.png
  local dst=$HOME/.cache/dotfiles-kali/kali-logo.ansi
  [[ -s $dst ]] && return 0
  [[ -r $src ]] || return 1
  mkdir -p ${dst:h}
  python3 -I ~/.config/fastfetch/kali-logo.py $src $dst 42 2>/dev/null && [[ -s $dst ]]
}

ff() {
  if _ff_logo; then
    fastfetch -c ~/.config/fastfetch/htb.jsonc "$@"
  else
    fastfetch -c ~/.config/fastfetch/htb.jsonc --logo Kali --logo-type builtin "$@"
  fi
}

# Arranque: solo al CREAR una sesión de tmux (1 ventana, 1 panel), no al reengancharse
# ni en cada split. Desactivar: export FASTFETCH_ON_START=0 en ~/.zshenv
# (~/.zshrc.local se carga demasiado tarde para esto).
if [[ -o interactive && -n $TMUX && ${FASTFETCH_ON_START:-1} == 1 ]] \
   && (( $+commands[fastfetch] )) \
   && [[ "$(tmux display -p '#{session_windows}:#{window_panes}' 2>/dev/null)" == 1:1 ]]; then
  ff
fi
