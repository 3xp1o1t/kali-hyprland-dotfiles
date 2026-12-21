# Cómo contribuir

¡Gracias por querer mejorar **kali-hyprland-dotfiles**! Toda ayuda suma: reportar fallos,
probar en otras máquinas, mejorar scripts, documentación o traducciones.

> *English speakers: issues and PRs in English are welcome too.*

## Antes de empezar
- Busca en los [issues](https://github.com/3xp1o1t/kali-hyprland-dotfiles/issues) si ya existe algo parecido.
- Para cambios grandes (una etapa nueva, cambiar de herramienta) abre primero un issue y lo hablamos.
- **Nunca** incluyas secretos, IPs de clientes ni datos de máquinas reales (tokens, VPN `.ovpn`, historiales).

## Flujo
1. Haz un fork y crea una rama: `git checkout -b fix/descripcion-corta`
2. Haz tus cambios y pruébalos en Kali (una VM con snapshot es lo ideal).
3. Pasa las comprobaciones locales:
   ```bash
   shellcheck -x -S warning install.sh sync.sh scripts/*.sh stow/htb/.config/bin/*.sh
   for f in install.sh sync.sh scripts/*.sh; do bash -n "$f"; done
   zsh -n stow/zsh/.zshrc stow/zsh/.config/zsh/*.zsh
   ```
4. Abre un Pull Request rellenando la plantilla. El CI repite estas comprobaciones.

## Estilo
- **Bash**: `#!/usr/bin/env bash` y `source "$(dirname "$0")/lib.sh"` (trae `set -Eeuo pipefail`
  y los helpers `info/ok/warn/die`). Sin `sudo` en el script entero: solo en el comando que lo necesita.
- **Idempotencia**: ejecutar una etapa dos veces no debe romper ni duplicar nada.
- **No destruir**: antes de reemplazar un archivo del usuario, haz backup (`backup_path`).
- **Versiones fijadas**: lo que se descarga de terceros va fijado a un commit o tag revisado.
- Comentarios y mensajes en español; los nombres de variables y funciones, en inglés o español, pero consistentes.
- Commits en el estilo [Conventional Commits](https://www.conventionalcommits.org/es/):
  `fix(docker): ...`, `feat(waybar): ...`, `docs: ...`, `i18n(en): ...`.

## Añadir algo nuevo
| Quiero añadir... | Dónde |
|---|---|
| Un paquete apt | `packages/apt-base.txt` (esencial) o `packages/apt-extra.txt` (opcional) |
| Una herramienta de GitHub releases | `scripts/15-github-tools.sh` con `gh_release_install` |
| Config de una app en `$HOME` | un paquete nuevo en `stow/<app>/` que replique la ruta desde `$HOME` |
| Un atajo de Hyprland | `hypr/kali-keybinds.lua` (comprueba antes que KooL no lo use) |
| Una etapa nueva | `scripts/NN-nombre.sh` + el `case` y la ayuda de `install.sh` + el README |

## Traducciones
Ver [`docs/TRANSLATING.md`](docs/TRANSLATING.md).

## Conducta
Sé respetuoso. Este repo es para aprender: no hay preguntas tontas.
