#!/usr/bin/env bash
# Docker (paquete docker.io de Kali) + Docker rootless para laboratorios.
#
# Decisiones:
#  - El usuario NO se agrega al grupo 'docker' (ese grupo equivale a root).
#  - El daemon normal (rootful) queda instalado pero desactivado al arrancar el sistema;
#    actívalo cuando lo necesites:  sudo systemctl start docker  +  drootful
#    Pon DOCKER_ROOTFUL_ENABLED=1 para dejarlo activo siempre.
#  - El contexto por defecto es 'rootless' (daemon del usuario, systemd --user).
#  - DOCKER_LOW_PORTS=1 permite a rootless publicar puertos <1024 (80, 443, 445...),
#    algo habitual en labs. Es un sysctl de todo el sistema: actívalo si lo necesitas.
source "$(dirname "$0")/lib.sh"
require_not_root

PKGS=(docker.io docker-cli docker-compose docker-buildx containerd
      rootlesskit slirp4netns passt fuse-overlayfs uidmap dbus-user-session iptables)
info "Instalando: ${PKGS[*]}"
sudo apt-get update
sudo apt-get install -y "${PKGS[@]}"

# Rango subuid/subgid (necesario para rootless)
grep -q "^$USER:" /etc/subuid || sudo usermod --add-subuids 100000-165535 "$USER"
grep -q "^$USER:" /etc/subgid || sudo usermod --add-subgids 100000-165535 "$USER"

if [[ ${DOCKER_ROOTFUL_ENABLED:-0} == 1 ]]; then
  sudo systemctl enable --now docker.service docker.socket
else
  info "Desactivando el daemon rootful al inicio (se puede iniciar a mano)"
  sudo systemctl disable --now docker.service docker.socket 2>/dev/null || true
fi

if [[ ${DOCKER_LOW_PORTS:-0} == 1 ]]; then
  echo 'net.ipv4.ip_unprivileged_port_start=0' | sudo tee /etc/sysctl.d/99-docker-rootless.conf >/dev/null
  sudo sysctl --system >/dev/null
  ok "Rootless puede usar puertos <1024"
fi

# Localiza el setuptool (Debian/Kali lo deja en contrib)
SETUP=""
for c in /usr/share/docker.io/contrib/dockerd-rootless-setuptool.sh \
         /usr/bin/dockerd-rootless-setuptool.sh \
         "$(command -v dockerd-rootless-setuptool.sh 2>/dev/null || true)"; do
  [[ -n $c && -x $c ]] && { SETUP="$c"; break; }
done
if [[ -z $SETUP ]]; then
  SETUP="$(dpkg -L docker.io 2>/dev/null | grep -m1 'dockerd-rootless-setuptool.sh$' || true)"
fi
[[ -n $SETUP ]] || die "No encontré dockerd-rootless-setuptool.sh (dpkg -L docker.io | grep rootless)"
SETUP_DIR="$(dirname "$SETUP")"
export PATH="$SETUP_DIR:$PATH"

export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
if [[ -f $HOME/.config/systemd/user/docker.service ]]; then
  ok "Unidad rootless ya instalada"
else
  info "Configurando Docker rootless con $SETUP"
  # El setuptool puede terminar con error aunque deje la unidad creada:
  # no abortar aquí, se verifica justo después.
  "$SETUP" install --force || warn "El setuptool terminó con error; verificando la unidad..."
fi
[[ -f $HOME/.config/systemd/user/docker.service ]] || die "No se creó ~/.config/systemd/user/docker.service (revisa la salida de $SETUP)"
systemctl --user daemon-reload
systemctl --user enable --now docker   # arranca con tu sesión
for _ in {1..20}; do [[ -S $XDG_RUNTIME_DIR/docker.sock ]] && break; sleep 0.5; done
[[ -S $XDG_RUNTIME_DIR/docker.sock ]] || die "El daemon rootless no levantó: journalctl --user -u docker -n 50"

docker context inspect rootless >/dev/null 2>&1 || \
  docker context create rootless --description "Rootless (usuario)" --docker "host=unix://$XDG_RUNTIME_DIR/docker.sock"
docker context use rootless

info "Prueba: docker run --rm hello-world"
docker run --rm hello-world >/dev/null && ok "Docker rootless funciona"
docker context ls
cat <<MSG

  Contexto actual: rootless (sin sudo, aislado en tu usuario)
  - drootful / drootless     cambian de daemon (alias en ~/.config/zsh/10-aliases.zsh)
  - sudo systemctl start docker   inicia el daemon rootful si un lab lo exige
    (--privileged real, --network host con raw sockets, etc.)
  - Para que los contenedores rootless sigan vivos sin sesión abierta:
      sudo loginctl enable-linger $USER
MSG
