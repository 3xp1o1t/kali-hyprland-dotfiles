# ~/.zshrc — dotfiles-kali
# Gestionado con GNU stow desde ~/dotfiles-kali/stow/zsh
# Módulos propios en ~/.config/zsh/*.zsh (aliases, funciones, herramientas)

# ---------------------------------------------------------------- tmux automático
# Cada terminal nueva abre una sesión NUEVA de tmux. Cerrar la ventana no mata la
# sesión: queda suelta y puedes volver con  prefix + S  (sessionx/fzf),  prefix + s
# o  ta . Al salir de tmux se cierra la terminal.
# No se activa en: SSH, dentro de tmux, consolas TTY, terminales embebidas
# (VS Code, IDEs) ni con NO_TMUX=1  ->  alias 'notmux'
if [[ -o interactive && -z $TMUX && -z $NO_TMUX && -z $SSH_CONNECTION \
      && $TERM != linux && -z $VSCODE_INJECTION && -z $INSIDE_EMACS \
      && $TERM_PROGRAM != vscode ]] && command -v tmux >/dev/null; then
  exec tmux new-session
fi

# Fix Java en WMs tiling (Burp, Ghidra, etc.)
export _JAVA_AWT_WM_NONREPARENTING=1

# fastfetch al crear una sesión de tmux. Va antes del instant prompt: cualquier
# salida después de él dispara el aviso de p10k.
[[ -r ~/.config/zsh/lib/fastfetch.zsh ]] && source ~/.config/zsh/lib/fastfetch.zsh

# Powerlevel10k instant prompt. Debe quedar arriba del todo.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# ---------------------------------------------------------------- PATH
# Antes el PATH se sobrescribía entero (incluía /root/.local/bin y perdía ~/.local/bin).
# Ahora se antepone lo necesario sin duplicados.
typeset -U path PATH
path=(
  $HOME/.local/bin
  $HOME/go/bin
  /usr/sandbox
  /usr/local/sbin /usr/local/bin
  /usr/sbin /usr/bin /sbin /bin
  /usr/local/games /usr/games /usr/share/games
  /snap/bin
  $path
)
export PATH
export EDITOR=nvim VISUAL=nvim

# ---------------------------------------------------------------- Opciones / historial
setopt histignorealldups sharehistory
bindkey -e
# atuin guarda el histórico real; esto es solo el fallback de zsh
HISTSIZE=50000
SAVEHIST=50000
HISTFILE=~/.zsh_history

# ---------------------------------------------------------------- Completion
autoload -Uz compinit
compinit

zstyle ':completion:*' auto-description 'specify: %d'
zstyle ':completion:*' completer _expand _complete _correct _approximate
zstyle ':completion:*' format 'Completing %d'
zstyle ':completion:*' group-name ''
eval "$(dircolors -b)"
zstyle ':completion:*:default' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*' list-prompt %SAt %p: Hit TAB for more, or the character to insert%s
zstyle ':completion:*' matcher-list '' 'm:{a-z}={A-Z}' 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=* l:|=*'
zstyle ':completion:*' menu select=long
zstyle ':completion:*' select-prompt %SScrolling active: current selection at %p%s
zstyle ':completion:*' use-compctl false
zstyle ':completion:*' verbose true
zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#)*=0=01;31'
zstyle ':completion:*:kill:*' command 'ps -u $USER -o pid,%cpu,tty,cputime,cmd'

# ---------------------------------------------------------------- Prompt
source ~/.powerlevel10k/powerlevel10k.zsh-theme
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh

# ---------------------------------------------------------------- Plugins (paquetes apt)
for _p in \
  /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
  /usr/share/zsh-sudo/sudo.plugin.zsh \
  /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh; do
  [[ -r $_p ]] && source $_p
done
unset _p

# ---------------------------------------------------------------- Keybinds
bindkey "^[[H" beginning-of-line
bindkey "^[[F" end-of-line
bindkey "^[[3~" delete-char
bindkey "^[[1;3C" forward-word
bindkey "^[[1;3D" backward-word

# ---------------------------------------------------------------- Módulos propios
for _f in ~/.config/zsh/*.zsh(N); do source "$_f"; done
unset _f
# Cosas locales que NO van al repo (tokens, IPs de cliente, etc.)
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local

# Finalize Powerlevel10k instant prompt. Debe quedar al final.
(( ! ${+functions[p10k-instant-prompt-finalize]} )) || p10k-instant-prompt-finalize
