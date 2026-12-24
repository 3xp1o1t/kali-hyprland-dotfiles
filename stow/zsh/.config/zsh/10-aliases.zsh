# Aliases — dotfiles-kali

# ---- ls / cat (lsd + bat)
alias ll='lsd -lh --group-dirs=first'
alias la='lsd -a --group-dirs=first'
alias l='lsd --group-dirs=first'
alias lla='lsd -lha --group-dirs=first'
alias ls='lsd --group-dirs=first'
alias lt='lsd --tree --depth 2 --group-dirs=first'
alias cat='/usr/bin/batcat --paging=never'
alias catn='/usr/bin/cat'          # cat real (antes 'cat' apuntaba al alias de bat)
alias catnl='batcat'

# ---- TUIs
alias lg='lazygit'
alias lzd='lazydocker'
alias top='btop'
alias v='nvim'
alias fd='fdfind'

# ---- Docker (rootless por defecto, ver 20-docker.sh)
alias d='docker'
alias dc='docker compose'
alias dps='docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}"'
alias dctx='docker context ls'
alias drootless='docker context use rootless'
alias drootful='docker context use default'   # requiere sudo / grupo docker
alias dclean='docker system prune -f'

# ---- Red / HTB
alias myip='ip -br -c a'
alias tun0="ip -4 -o addr show tun0 2>/dev/null | awk '{print \$4}' | cut -d/ -f1"
alias ports='ss -tulpn'
alias serve='python3 -m http.server 80'
alias serve8='python3 -m http.server 8000'

# ---- Git ('gs' no: es Ghostscript)
alias g='git'
alias gst='git status -sb'
alias ga='git add'
alias gaa='git add -A'
alias gc='git commit'
alias gcm='git commit -m'
alias gca='git commit --amend --no-edit'   # añade lo preparado al último commit
alias gp='git push'
alias gpf='git push --force-with-lease'    # sólo si nadie más ha subido encima
alias gpl='git pull'
alias gf='git fetch --all --prune'
alias gd='git diff'
alias gds='git diff --staged'
alias gl='git log --oneline --graph --decorate -20'
alias gla='git log --oneline --graph --decorate --all'
alias gb='git branch -vv'
alias gsw='git switch'
alias gcb='git switch -c'
alias grs='git restore'
alias gsta='git stash push -u'
alias gstp='git stash pop'
alias gundo='git reset --soft HEAD~1'      # deshace el último commit, conserva los cambios
alias gcl='git clone --depth 1'

# ---- Utilidades
alias reload='exec zsh'
alias dots='cd ~/dotfiles-kali'
alias dotsync='~/dotfiles-kali/sync.sh'

# ---- tmux
alias notmux='NO_TMUX=1 kitty --detach'   # terminal sin tmux
alias ta='tmux attach'
alias tls='tmux ls'
