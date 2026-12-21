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
alias ff='fastfetch -c ~/.config/fastfetch/htb.jsonc'
# Se muestra solo al CREAR una sesión de tmux (1 ventana, 1 panel), no al reengancharse
# ni en cada split. Se lanza en el primer precmd para no romper el instant prompt de p10k.
# Desactivar: export FASTFETCH_ON_START=0 en ~/.zshrc.local
if [[ -n $TMUX ]] && command -v fastfetch >/dev/null; then
  _ff_once() {
    add-zsh-hook -d precmd _ff_once
    # se evalúa aquí (no al cargar) para respetar lo que ponga ~/.zshrc.local
    [[ ${FASTFETCH_ON_START:-1} == 1 ]] || return 0
    [[ "$(tmux display -p '#{session_windows}:#{window_panes}' 2>/dev/null)" == 1:1 ]] \
      && fastfetch -c ~/.config/fastfetch/htb.jsonc
  }
  autoload -Uz add-zsh-hook && add-zsh-hook precmd _ff_once
fi
