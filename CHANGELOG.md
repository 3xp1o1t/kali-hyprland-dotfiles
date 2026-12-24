# Changelog

Formato basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/).

## [Sin publicar]
### Añadido
- `tmux-htb`: sesión por máquina con nmap encadenado (`htb-scan`), detección web + whatweb + ffuf listo (`htb-web`), resumen (`htb-info`), notas con plantilla y paneles grabados. `rec` para grabar un panel, `hbox` para el historial de la carpeta y variables de wordlists.
- Alias de git (`gst`, `ga`, `gcm`, `gp`, `gpl`, `gl`, `gundo`, ...).
- Etapa `desktop-theme`: apps GTK3/GTK4 (adw-gtk3 + CSS Cyberpunk-Neon), iconos Cyberpunk-Neon (Sweet-Purple + candy-icons, con alias de tipos de archivo), cursor Cyberpunk-Neon-Cursors generado desde Bibata (Xcursor + hyprcursor) y paleta para qt5ct/qt6ct.
- Tema Cyberpunk-Neon para tmux (chips con esquinas cortadas, sesión en rosa con el prefijo activo, indicador COPY, colores de fingers y sessionx). Catppuccin queda como tema alternativo en `themes/catppuccin.conf`.
- Tema Cyberpunk-Neon para rofi (marco con esquinas cortadas en todos los menús) y swaync (tarjetas cortadas, críticas en rosa, centro de control a juego).
- Tema Cyberpunk-Neon: estilo de Waybar con esquinas cortadas, bordes de neón con degradado giratorio y esquinas a 45° en las ventanas, preset de animaciones, blur de Waybar y tema de kitty opcional.
- tmux-sessionx en `prefix + S` (sesiones con fzf).

### Cambiado
- Cada terminal nueva abre una sesión de tmux nueva en lugar de engancharse a una suelta.
- Captura del escritorio en el README.
- fastfetch (`ff`): logo de Kali + sección HTB (VPN, target, Docker); se muestra al crear una sesión de tmux.
- tmux: `extended-keys` para que `Ctrl+1..5` funcionen en kitty; tabla completa de atajos en el README.
- Guías de contribución y traducción, plantillas de issues/PR, SECURITY.md y CI con shellcheck.

### Corregido
- nvim: lazy.nvim dejaba `/usr/lib/nvim` fuera del runtimepath y abrir un `.lua` o `.md` fallaba (sin parser de treesitter); el plugin pedía `nvim-treesitter.config` en lugar de `nvim-treesitter.configs`.
- `kitty.conf` se guardaba con la ruta absoluta del home que escribe el selector de temas de KooL; `sync.sh` la cambia por `~` y avisa de otras rutas del home, y el CI falla si aparece alguna.
- `config.rasi` de rofi acumulaba líneas `@theme` porque el selector de KooL no las comenta; al activar el tema se comentan.
- Aviso de powerlevel10k "Console output during zsh initialization" al abrir tmux: fastfetch ahora corre antes del instant prompt.
- `settarget` nunca escribía el bloque en `/etc/hosts` (`[[ -s /dev/stdin ]]` es falso en tuberías) y `clear` leía y truncaba `/etc/hosts` a la vez, con riesgo de vaciarlo.
- Avisos de shellcheck en `sync.sh`, `20-docker.sh`, `30-hyprland.sh` y `htb_target.sh`.

## [1.0.0] - 2026-12-20
- Versión inicial pública.
