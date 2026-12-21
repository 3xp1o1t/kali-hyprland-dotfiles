#!/usr/bin/env bash
# Paquetes base + prompt (p10k) + tmux plugin manager + atuin
source "$(dirname "$0")/lib.sh"
require_not_root

info "apt update"
sudo apt-get update
apt_install_list "$DOTS_DIR/packages/apt-base.txt"

# tealdeer: cache de tldr
have tldr && { tldr --update >/dev/null 2>&1 || true; }

# Powerlevel10k (tu .zshrc lo carga desde ~/.powerlevel10k)
if [[ ! -d $HOME/.powerlevel10k ]]; then
  git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$HOME/.powerlevel10k"
fi

# TPM para los plugins de tu .tmux.conf (prefix + I para instalarlos)
if [[ ! -d $HOME/.tmux/plugins/tpm ]]; then
  git clone --depth=1 https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
fi
# Instalar los plugins de .tmux.conf sin abrir tmux (servidor temporal aislado)
if [[ -f $HOME/.tmux.conf ]]; then
  tmux -L tpm-install -f "$HOME/.tmux.conf" new-session -d 'sleep 120' 2>/dev/null || true
  TMUX_PLUGIN_MANAGER_PATH="$HOME/.tmux/plugins/" \
    tmux -L tpm-install run-shell "$HOME/.tmux/plugins/tpm/bin/install_plugins" || true
  tmux -L tpm-install kill-server 2>/dev/null || true
fi
# tmux-fingers 2.x necesita su binario: se descarga sin el asistente interactivo
FINGERS="$HOME/.tmux/plugins/tmux-fingers"
if [[ -x $FINGERS/install-wizard.sh && ! -x $FINGERS/bin/tmux-fingers ]]; then
  "$FINGERS/install-wizard.sh" download-binary || warn "tmux-fingers: descarga fallida (prefix+F mostrará el asistente)"
fi
mkdir -p "$HOME/htb/logs"   # destino de tmux-logging

# atuin (histórico). Instalador oficial; no toca tu .zshrc si ya existe la línea.
if ! have atuin && [[ ! -x $HOME/.atuin/bin/atuin ]]; then
  info "Instalando atuin"
  curl --proto '=https' --tlsv1.2 -LsSf https://setup.atuin.sh | sh -s -- --no-modify-path || \
    warn "Falló el instalador de atuin; instálalo a mano: https://atuin.sh"
fi

# Shell por defecto
if [[ "$(getent passwd "$USER" | cut -d: -f7)" != "/usr/bin/zsh" ]]; then
  sudo chsh -s /usr/bin/zsh "$USER"
fi
ok "Paquetes base listos"
