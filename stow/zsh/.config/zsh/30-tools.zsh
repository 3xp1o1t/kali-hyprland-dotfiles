# Integraciones de herramientas — cada una solo si está instalada

# uv / cargo env (lo creó el instalador de uv)
[[ -f $HOME/.local/bin/env ]] && . "$HOME/.local/bin/env"

# atuin (histórico)
if [[ -f $HOME/.atuin/bin/env ]]; then
  . "$HOME/.atuin/bin/env"
fi
command -v atuin >/dev/null && eval "$(atuin init zsh)"

# fzf (atajos Ctrl-T / Alt-C; Ctrl-R lo deja a atuin)
if command -v fzf >/dev/null; then
  [[ -f /usr/share/doc/fzf/examples/key-bindings.zsh ]] && source /usr/share/doc/fzf/examples/key-bindings.zsh
  [[ -f /usr/share/doc/fzf/examples/completion.zsh ]] && source /usr/share/doc/fzf/examples/completion.zsh
  command -v atuin >/dev/null && bindkey '^r' atuin-search
fi
[[ -f ~/.fzf.zsh ]] && source ~/.fzf.zsh

# zoxide: 'z carpeta' / 'zi' interactivo
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"

# fnm (node)
FNM_PATH="$HOME/.local/share/fnm"
if [[ -d $FNM_PATH ]]; then
  export PATH="$FNM_PATH:$PATH"
  eval "$(fnm env --shell zsh)"
fi

# Docker: se usa 'docker context' (rootless por defecto) en lugar de DOCKER_HOST,
# así 'drootful' / 'drootless' cambian de daemon sin tocar variables.

# fastfetch con logo de Kali + estado HTB
# Logo: el dragón de Kali del sistema (plymouth) coloreado con el degradado de catppuccin.
# Se genera una vez en ~/.cache; si no hay imagen o ImageMagick, usa el logo ASCII de Kali.
_ff_logo() {
  local src=/usr/share/plymouth/themes/kali/kali-logo.png
  local dst=$HOME/.cache/dotfiles-kali/kali-logo.png
  [[ -s $dst ]] && return 0
  [[ -r $src ]] && command -v convert >/dev/null || return 1
  mkdir -p ${dst:h}
  local size=$(identify -format '%wx%h' $src 2>/dev/null) || return 1
  convert -size $size gradient:'#89b4fa-#cba6f7' -colorspace sRGB \( $src -alpha extract \) \
    -alpha off -compose CopyOpacity -composite PNG32:$dst 2>/dev/null
}
ff() {
  if _ff_logo; then
    fastfetch -c ~/.config/fastfetch/htb.jsonc "$@"
  else
    fastfetch -c ~/.config/fastfetch/htb.jsonc --logo Kali --logo-type builtin "$@"
  fi
}
# Se muestra solo al CREAR una sesión de tmux (1 ventana, 1 panel), no al reengancharse
# ni en cada split. Se lanza en el primer precmd para no romper el instant prompt de p10k.
# Desactivar: export FASTFETCH_ON_START=0 en ~/.zshrc.local
if [[ -n $TMUX ]] && command -v fastfetch >/dev/null; then
  _ff_once() {
    add-zsh-hook -d precmd _ff_once
    # se evalúa aquí (no al cargar) para respetar lo que ponga ~/.zshrc.local
    [[ ${FASTFETCH_ON_START:-1} == 1 ]] || return 0
    [[ "$(tmux display -p '#{session_windows}:#{window_panes}' 2>/dev/null)" == 1:1 ]] \
      && ff
  }
  autoload -Uz add-zsh-hook && add-zsh-hook precmd _ff_once
fi
