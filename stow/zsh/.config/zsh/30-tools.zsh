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

# fastfetch (ff y el arranque automático): ~/.config/zsh/lib/fastfetch.zsh, cargado al
# principio de ~/.zshrc, antes del instant prompt de p10k.
