# kali-hyprland-dotfiles

[![lint](https://github.com/3xp1o1t/kali-hyprland-dotfiles/actions/workflows/lint.yml/badge.svg)](https://github.com/3xp1o1t/kali-hyprland-dotfiles/actions/workflows/lint.yml)
![license](https://img.shields.io/badge/license-MIT-blue)
![kali](https://img.shields.io/badge/Kali-2026.4-557C94?logo=kalilinux&logoColor=white)
![hyprland](https://img.shields.io/badge/Hyprland-0.57-58E1FF?logo=hyprland&logoColor=white)

**Idiomas:** Español · *¿Quieres traducirlo? → [docs/TRANSLATING.md](docs/TRANSLATING.md)*

![Escritorio con el tema Cyberpunk-Neon: Waybar (módulos HTB), rofi, Thunar, tmux y fastfetch con estado HTB](assets/screenshot-desktop.png)

Mi entorno de Kali Linux para estudiar ciberseguridad (Hack The Box): zsh + p10k + atuin,
Hyprland (KooL Hyprland-Dots), Docker rootless para labs y TUIs (yazi, lazygit, lazydocker, btop).

Objetivo: si rompo el sistema en una práctica, **lo recupero en minutos**.

```
dotfiles-kali/
├── install.sh            # instalador por etapas (./install.sh para ver ayuda)
├── sync.sh               # guarda en el repo lo que no es symlink (hypr, /usr/local/bin...)
├── scripts/              # una etapa por script (00-snapshot ... 65-desktop-theme)
├── stow/                 # paquetes GNU stow -> se enlazan en $HOME
│   ├── zsh/              #   .zshrc, .p10k.zsh, ~/.config/zsh/{aliases,functions,tools}.zsh
│   ├── tmux/  kitty/  nvim/  atuin/  lazygit/
│   └── htb/              #   ~/.config/bin: módulos HTB (VPN / target) para waybar y polybar
├── system/usr/local/bin/ # settarget, screenshot, kitty_start, whichSystem.py
├── hypr/                 # overrides sobre KooL dots (keybinds, waybar, tus UserConfigs)
├── presets/kali-preset.sh# respuestas para el instalador Debian-Hyprland
├── packages/             # apt-base.txt, apt-extra.txt (edítalas a tu gusto)
└── wallpapers/            # tus fondos (no se suben al repo)
```

---

## 1. Revisión de Debian-Hyprland (por qué se instala así)

Repo revisado: [LinuxBeginnings/Debian-Hyprland](https://github.com/LinuxBeginnings/Debian-Hyprland), commit `a5062f5` (2026-12-20).

| Hallazgo | Qué hago |
|---|---|
| El README dice **"Kali Linux is NOT supported"**. | Lo uso de todos modos, pero de la forma más conservadora y con snapshot antes. |
| Por defecto **compila todo Hyprland desde fuente** (~30 componentes). En Kali rolling las librerías cambian a menudo y un build propio se rompe tras un `full-upgrade`. | Kali ya trae **Hyprland 0.57.2** empaquetado, la misma versión que compila el repo. Uso `--packages`: se actualiza con `apt` y no hay que recompilar. |
| El módulo `zsh` **reemplaza tu `~/.zshrc`** por uno de oh-my-zsh. | `zsh="OFF"` en el preset. |
| El módulo `sddm` reconfigura el login. Kali ya usa SDDM. | `sddm="OFF"`: Hyprland aparece como sesión nueva y KDE se queda como respaldo. |
| `sddm_theme` instala `simple-sddm-2`, un fork de sddm-astronaut, y pisaría el tema que ya tengo. | `sddm_theme="OFF"`: el tema lo gestiona la etapa `sddm-theme` (sección 6). |
| Modifica las fuentes APT: activa `deb-src` y, si faltan `non-free`, añade repos de **Debian** con el codename `kali-rolling`, lo que rompería apt. | Tu `sources.list` ya tiene `non-free non-free-firmware`, así que ese overlay no se crea. Solo descomenta el `deb-src` de Kali, que es inofensivo. |
| La compilación de `nwg-dock-hyprland` falla en Kali (`Package 'gobject-introspection-1.0' not found`) y aborta todo `01-hypr-pkgs.sh`: quedan instalados los paquetes de Hyprland, pero no waybar, quickshell ni los dots. | `30-hyprland.sh` instala antes `libgirepository1.0-dev`. Si te pasó, vuelve a ejecutar `./install.sh hyprland`: el instalador se salta lo que ya está instalado. |
| Añade el repo APT de Noctalia (`/etc/apt/sources.list.d/noctalia-unstable.sources`, clave `/usr/share/keyrings/nickh-archive-keyring.gpg`) para instalar `luciole` (gestor de archivos) y `noctalia`. | Lo dejo porque es parte del instalador, que lo volvería a añadir en cada ejecución. Para quitarlo: borra esos dos archivos y ejecuta `sudo apt remove luciole noctalia noctalia-data fonts-noctalia-tabler`. |
| `02-pre-cleanup.sh` borra algunos binarios de `/usr/local/bin` (waybar, cliphist, qs...). | Revisado: no toca `settarget`, `screenshot` ni tus otros scripts. |
| Los dotfiles de KooL (`copy.sh`) hacen backup de lo que reemplazan y conservan `.zshrc` (`--keep-zshrc`). | OK. Después se re-enlaza tu kitty con stow. |
| `UserConfigs/` y `UserScripts/` de KooL se respetan en las actualizaciones. | Ahí van tus cambios; `sync.sh` los guarda en `hypr/`. |

> El instalador queda fijado al commit revisado (`HYPR_REF=a5062f5`). Para probar una versión nueva:
> `HYPR_REF=main ./install.sh hyprland` (mejor con un snapshot reciente).

---

## 2. Instalación paso a paso

### 2.0 Requisitos
- Usuario normal con sudo (no ejecutes nada con `sudo ./...`).
- Unos 30 GB libres para el snapshot.
- Internet. La etapa de Hyprland tarda entre 10 y 25 minutos.

### 2.1 Clonar (en una máquina nueva)
```bash
sudo apt update && sudo apt install -y git
git clone https://github.com/3xp1o1t/kali-hyprland-dotfiles.git ~/dotfiles-kali   # la ruta ~/dotfiles-kali la usan los alias
cd ~/dotfiles-kali
```

### 2.2 Todo de una vez
```bash
./install.sh all
```
Orden: `snapshot → packages → tools → docker → sddm-theme → hyprland → dotfiles → hypr-post → desktop-theme`.

### 2.3 O por etapas (recomendado la primera vez)
```bash
./install.sh snapshot            # 1. Punto de restauración Timeshift (rsync, tu / es ext4)
./install.sh packages tools      # 2. CLI base, p10k, tpm, atuin, yazi, lazydocker, dive
./install.sh docker              # 3. Docker + rootless
./install.sh sddm-theme          #    Tema de login sddm-astronaut (opcional)
./install.sh hyprland            # 4. Hyprland + KooL dots (interactivo, ver abajo)
./install.sh dotfiles hypr-post  # 5. Enlazar tu config y aplicar overrides
./install.sh desktop-theme        #    Apps GTK/Qt, iconos y cursor Cyberpunk-Neon
sudo reboot                      # 6. En SDDM elige la sesión "Hyprland"
```

**Qué preguntará la etapa `hyprland`:**
1. Menú whiptail con las opciones ya marcadas por el preset: solo confirma.
2. `copy.sh` de KooL: distribución de teclado (`latam` o `es`), resolución, reloj 12/24 h, editor
   por defecto (nvim) y si reemplaza la config de kitty. Puedes decir que sí: la etapa `dotfiles`
   vuelve a poner la tuya.
3. Al final puede ofrecer reiniciar. Di que no y ejecuta antes `./install.sh dotfiles hypr-post`.

### 2.4 Módulos HTB en Waybar
`hypr-post` hace todo:
- define `custom/htb-vpn` (IP de tun0) y `custom/htb-target` en `~/.config/hypr/waybar/UserModules`;
- crea el layout **`TOP-HTB-Kali`** (copia de `TOP-Default` con los dos módulos al inicio de la derecha) y lo activa.

No se edita `TOP-Default` porque KooL lo reemplaza al actualizar; los layouts propios se conservan.
Cambia de layout con `SUPER+ALT+B`. Para no activarlo automáticamente: `HTB_SET_LAYOUT=0 ./install.sh hypr-post`.

Click en un módulo = copia la IP. `settarget` refresca el módulo al momento (señal 8).

---

## 3. Recuperación (el motivo de este repo)

| Qué se rompió | Cómo se recupera |
|---|---|
| **Sistema** (paquetes, /etc, kernel, Hyprland no arranca) | `sudo timeshift --list` → `sudo timeshift --restore` y elige el snapshot. Si no arranca: TTY (`Ctrl+Alt+F3`) o Live USB de Kali → `sudo apt install timeshift && sudo timeshift --restore`. |
| **Solo Hyprland** | En SDDM elige **Plasma** (KDE sigue instalado). Los backups de KooL están en `~/.config/*-backup-*`. |
| **Config del home** (zsh, kitty, nvim...) | `cd ~/dotfiles-kali && git checkout . && ./install.sh restore` |
| **Reinstalé Kali desde cero** | Clonar el repo → `./install.sh all` |

> Timeshift **no incluye /home** por defecto: los snapshots son pequeños y tu home se recupera con este repo.
> Antes de una práctica peligrosa: `./install.sh snapshot "antes de <lo que sea>"`.

---

## 4. Uso diario

### Mantener el repo al día
Lo que está en `stow/` son **symlinks**: si editas `~/.zshrc` o `~/.config/kitty/kitty.conf`, editas el repo.
Para lo demás (Hyprland UserConfigs, waybar, /usr/local/bin):
```bash
./sync.sh            # copia al repo y muestra git status
./sync.sh --commit   # además hace commit
git push
```
Secretos o datos de clientes van en `~/.zshrc.local`, que nunca se sube.

### Atajos añadidos (además de los de KooL, `SUPER+H` para verlos todos)
| Atajo | Acción |
|---|---|
| `SUPER+Y` | yazi |
| `SUPER+SHIFT+D` | lazydocker |
| `SUPER+SHIFT+L` | lazygit |
| `SUPER+SHIFT+T` | btop |
| `SUPER+C` | navegador (en KooL era `SUPER+B`) |
| `SUPER+B` | menú SSH de rofi (en KooL era `SUPER+C`) |
| `SUPER+Return` | kitty (KooL) |
| `SUPER+D` | lanzador rofi (KooL) |

### tmux automático
Cada terminal nueva abre una **sesión nueva** de tmux. Cerrar la ventana no mata la sesión: queda suelta
y vuelves a ella con `prefix + S` (selector con fzf), `prefix + s` o `ta`.
No se activa por SSH, en TTY, en VS Code ni con `NO_TMUX=1`. Para abrir una terminal sin tmux: `notmux`.

**Atajos** (`prefix` = `Ctrl+b`):
| Atajo | Acción |
|---|---|
| `prefix + \|` / `prefix + -` | dividir en vertical / en horizontal |
| `prefix + h j k l` | redimensionar el panel (mantener para repetir) |
| `prefix + m` | maximizar o restaurar el panel (zoom) |
| `Ctrl + h j k l` | moverse entre paneles y splits de nvim (vim-tmux-navigator) |
| `Ctrl + 1..5` | ir a la ventana 1..5 (empiezan en 1) |
| `prefix + c` / `prefix + ,` | nueva ventana / renombrarla |
| `prefix + S` | **selector de sesiones con fzf** (tmux-sessionx): `Enter` ir · escribe un nombre nuevo + `Enter` para crearla · `Alt+Backspace` matar · `Ctrl+r` renombrar · `Ctrl+w` ver ventanas · `Ctrl+e` crear desde una carpeta |
| `prefix + s` / `prefix + $` | lista nativa de sesiones / renombrar la sesión actual |
| `prefix + d` | desengancharse (la sesión sigue viva en segundo plano) |
| `tmux kill-session` | matar la sesión actual (`exit` en el último panel también) |
| `prefix + Enter` | entrar en copy-mode (estilo vi) |
| `v` / `r` / `y` (copy-mode) | empezar la selección / selección rectangular / copiar |
| `prefix + p` | pegar el buffer de tmux |
| `prefix + r` | recargar `~/.tmux.conf` |

Tema **Cyberpunk-Neon** (barra arriba, chips con esquinas cortadas a juego con Waybar; ver sección 5). Plugins:
| Atajo | Plugin | Qué hace |
|---|---|---|
| `prefix + F` | tmux-fingers | marca IPs, hashes, URLs y rutas; pulsa la letra del hint para copiar |
| `prefix + Shift+P` | tmux-logging | empieza o para el log del panel en `~/htb/logs/` (evidencia para writeups) |
| `prefix + Alt+P` | tmux-logging | guarda todo el historial del panel |
| `prefix + Alt+p` | tmux-logging | captura de lo visible |
| `y` en copy-mode | tmux-yank | copia al portapapeles (wl-copy / xclip) |
| automático · `prefix + Ctrl+s` / `Ctrl+r` | resurrect + continuum | guarda las sesiones cada 15 min y las restaura al arrancar tmux (tras reiniciar) |
| `prefix + S` | tmux-sessionx | gestor de sesiones con fzf, vista previa y zoxide |

Cambiar de tema: en `~/.tmux.conf`, la línea `source-file ~/.config/tmux/themes/cyberpunk-neon.conf` carga el tema;
cámbiala por `themes/catppuccin.conf` (el anterior, mocha redondeado), recarga con `prefix + r` y pulsa `prefix + I`.
Gestionar plugins: `prefix + I` instala, `prefix + U` actualiza y `prefix + Alt+u` borra los que quitaste.

### fastfetch
`ff` muestra el logo de Kali, el sistema y una sección **HTB** (IP de tun0, target activo y contenedores Docker).
Config: `~/.config/fastfetch/htb.jsonc` (no toca las de KooL). Sale sola al **crear** una sesión de tmux,
no en cada split ni al reengancharse; para desactivarlo: `export FASTFETCH_ON_START=0` en `~/.zshenv`.
Se ejecuta antes del instant prompt de powerlevel10k para no provocar su aviso de "console output".

### Funciones / alias de zsh
| Comando | Qué hace |
|---|---|
| `htb <maquina> [ip]` | crea `~/htb/<maquina>/{nmap,content,exploits,scripts}`, entra y hace `settarget ip maquina.htb` |
| `settarget <ip> <host>` | escribe /etc/hosts (bloque gestionado) y actualiza waybar/polybar |
| `extractPorts <archivo -oG>` | puertos al portapapeles (funciona en Wayland y X11) |
| `y` | yazi y al salir hace cd a la carpeta donde quedaste |
| `z <dir>` / `zi` | saltar a carpetas frecuentes (zoxide) |
| `tun0`, `myip`, `ports`, `serve` | red rápida |
| `lg`, `lzd`, `top` | lazygit, lazydocker, btop |
| `ff` | fastfetch con estado HTB |
| `d`, `dc`, `dps`, `drootless`, `drootful` | docker |

### Espacio de trabajo HTB en tmux (`40-htb.zsh`)
`tmux-htb <maquina> <ip>` (o `tmux-htb` a secas si ya fijaste el target) crea la sesión
`htb-<maquina>` en `~/htb/<maquina>/` y te cambia a ella:

| Ventana / panel | Qué hace |
|---|---|
| `recon` · izquierda | `htb-scan`: todos los puertos TCP (`nmap/allPorts`) → versiones y scripts en los abiertos (`nmap/targeted`, también en XML) → top 100 UDP (`nmap/udp`). Pide sudo una vez y copia los puertos al portapapeles |
| `recon` · arriba derecha | `htb-web`: espera a la fase TCP, detecta qué puertos hablan HTTP(S), pasa `whatweb`, avisa si redirige a un dominio que aún no está en `/etc/hosts` y deja **escrito** el `ffuf` de directorios (revísalo y pulsa Enter) |
| `recon` · abajo derecha | `htb-info`: objetivo, tu IP de tun0, carpetas de resultados y wordlists |
| `notes` | `notes.md` con una plantilla (recon, enumeración, acceso, escalada, credenciales, flags, lecciones aprendidas) |
| `work` | shell libre en la carpeta de la máquina |

Los tres paneles de `recon` se graban solos en `logs/`. Si vuelves a ejecutar `tmux-htb` con la
sesión ya creada, solo te lleva a ella.

| Comando | Qué hace |
|---|---|
| `rec` | graba la salida de este panel en `logs/` de la máquina (o `~/htb/logs`); `rec` otra vez para parar. Atajo de tmux equivalente: `prefix + Shift+P` |
| `hbox` | los comandos que ejecutaste en esta carpeta, con fecha (atuin guarda todo tu historial) |
| `$WL_DIRS`, `$WL_COMMON`, `$WL_VHOSTS` | wordlists de SecLists para ffuf/feroxbuster |
| `HTB_AUTORUN=0 tmux-htb ...` | deja `htb-scan` y `htb-web` escritos sin lanzarlos |
| `HTB_UDP=0` | `htb-scan` sin la fase UDP |

### Git
| Alias | Comando |
|---|---|
| `g` | `git` |
| `gst` | `git status -sb` (no `gs`: es Ghostscript) |
| `ga` / `gaa` | `git add` / `git add -A` |
| `gc` / `gcm "msg"` / `gca` | `git commit` / `commit -m` / `commit --amend --no-edit` |
| `gp` / `gpf` / `gpl` | `git push` / `push --force-with-lease` / `git pull` |
| `gf` | `git fetch --all --prune` |
| `gd` / `gds` | `git diff` / `diff --staged` |
| `gl` / `gla` | log en grafo (últimos 20 / todas las ramas) |
| `gb` / `gsw` / `gcb` | ramas / `git switch` / `switch -c` |
| `grs` | `git restore` |
| `gsta` / `gstp` | `git stash push -u` / `git stash pop` |
| `gundo` | deshace el último commit y conserva los cambios |
| `gcl` | `git clone --depth 1` |

---

## 5. Tema Cyberpunk-Neon (Waybar, ventanas, apps, iconos, cursor, rofi, notificaciones y animaciones)

Tema propio con estética cyberpunk: esquinas cortadas a 45°, filos de neón y la paleta
violeta/cian/rosa. Se instala con `hypr-post`; las apps GTK/Qt, los iconos y el cursor con
`desktop-theme`, y tmux con la etapa `dotfiles`.

| Capa | Archivo | Qué hace | Cambiar / volver |
|---|---|---|---|
| Waybar | `~/.config/hypr/waybar/style/Cyberpunk-Neon.css` | tres paneles con esquinas cortadas (filo cian arriba, violeta abajo), workspace activo en degradado, reloj en Orbitron, VPN cian/rosa y target amarillo según estado | `SUPER+CTRL+B` |
| Ventanas | `UserConfigs/user_decorations.lua` | borde de 2 px con degradado cian→violeta→rosa que gira, esquinas cortadas (`rounding_power = 1.0`), halo violeta, blur con vibrancia | `local THEME = "wallust"` vuelve al de KooL |
| Animaciones | `~/.config/hypr/animations/Cyberpunk.lua` (copiado a `user_animations.lua`) | ventanas con *popin* y rebote leve, escritorios con *slidefade*, giro del borde en bucle | `SUPER+SHIFT+A` |
| rofi (lanzador y menús) | `~/.local/share/rofi/themes/Cyberpunk-Neon.rasi` | marco con esquinas cortadas, línea superior cian→violeta e inferior violeta→rosa, selección con acento cian; vale para todos los menús de KooL | `SUPER+CTRL+R` |
| Notificaciones (swaync) | `~/.config/swaync/style.css` | tarjetas cortadas (críticas en rosa) y centro de control a juego | `cp ~/.config/swaync/style-kool.css ~/.config/swaync/style.css && swaync-client -rs` |
| Apps GTK (Thunar, Mousepad, pavucontrol, Loupe…) | `~/.config/gtk-3.0/cyberpunk-neon.css` y `gtk-4.0/cyberpunk-neon.css`, sobre el tema [adw-gtk3](https://github.com/lassekongo83/adw-gtk3) | fondo violeta oscuro, selección violeta con filo cian, foco cian, menús con marco violeta y botones de acción con esquinas cortadas; en libadwaita la ventana va recta para que Hyprland le haga el corte | `nwg-look` (tema GTK) o borrar el `@import` de `gtk.css` |
| Iconos | `~/.icons/Cyberpunk-Neon` | carpetas [Sweet-Purple](https://github.com/EliverLara/Sweet-folders) con contorno neón + apps y tipos de archivo de [candy-icons](https://github.com/EliverLara/candy-icons); los iconos de Kali (`kali-*`) se mantienen y los `.pcap` llevan el de Wireshark | `nwg-look` → Icons; otras carpetas: `CPN_FOLDERS=Sweet-Rainbow ./install.sh desktop-theme` |
| Cursor | `~/.icons/Cyberpunk-Neon-Cursors` | [Bibata](https://github.com/ful1e5/Bibata_Cursor) Original (puntas afiladas) recoloreado: relleno oscuro, contorno en degradado cian→violeta→rosa como el borde de las ventanas y spinner de espera con los cuatro neones; formatos Xcursor y hyprcursor | `nwg-look` → Mouse cursor y el bloque `dotfiles-kali: cursor` de `UserConfigs/user_env.lua` |
| Apps Qt (Wireshark…) | `~/.config/qt6ct/colors/Cyberpunk-Neon.conf` (y qt5ct) | la misma paleta | `qt6ct` → Color scheme |
| tmux | `~/.config/tmux/themes/cyberpunk-neon.conf` | chips con esquinas cortadas (glifos diagonales de Nerd Font): sesión violeta, **rosa mientras el prefijo está activo**, ventana actual violeta+cian, chip amarillo `COPY` en copy-mode; bordes, menús, popups, fingers y sessionx (fzf) con la misma paleta | `source-file` en `~/.tmux.conf` |
| Blur | `UserConfigs/user_layer_rules.lua` | difumina el fondo de Waybar y swaync pero no lo transparente, para que se vean los cortes | borrar el bloque `dotfiles-kali` |
| kitty (opcional) | `UserConfigs/kitty-themes/Cyberpunk-Neon.conf` | colores de la terminal con la misma paleta | `SUPER+CTRL+K` |

Ajustes rápidos en `user_decorations.lua`: `rounding` es el tamaño del corte (18 por defecto),
`shadow.range` el tamaño del halo y `border_size` el grosor del borde. La velocidad de giro del
borde está en `animations/Cyberpunk.lua` (`borderangle`, más alto = más lento).

> **Cómo se cortan las esquinas:**
> - **Waybar y swaync** (GTK3/GTK4) no soportan `clip-path`, así que cada panel es un degradado a
>   135° con los extremos transparentes. Por eso no usan `border` ni `box-shadow`: asomarían
>   rectangulares por las esquinas.
> - **rofi** no admite paradas en px en sus degradados (ni variables `@color` dentro de ellos), así
>   que el marco se arma con piezas: dos esquinas PNG de 20 px y líneas que se estiran. Las esquinas
>   salen de `scripts/cyberpunk-rofi-corners.py` (cambia ahí la paleta y vuelve a ejecutarlo).
> - **El blur de KooL** usa `ignore_alpha = 0`, que también difumina lo casi transparente y tapaba
>   los cortes; el tema lo sube a 0.3 para Waybar y swaync.

> **Iconos y cursor:**
> - Thunar elige el icono más específico que exista en *cualquier* tema de la cadena, así que los
>   tipos de archivo que candy no trae salían grises (de breeze). `scripts/cyberpunk-icon-aliases.py`
>   recorre la base de datos MIME y los enlaza al icono genérico de candy de su familia.
> - El cursor no se descarga hecho: `scripts/cyberpunk-cursor.py` toma los SVG de Bibata (que usan
>   colores de marcador), los recolorea y genera el tema con `xcursorgen` y `hyprcursor-util`.
>   Cambia la paleta al principio del script y vuelve a ejecutar `./install.sh desktop-theme`.
> - Todo lo descargado va fijado: adw-gtk3 por sha256 y candy-icons, Sweet-folders y Bibata por
>   commit exacto.

Las apps abiertas toman el tema GTK al reabrirlas; el cursor de Hyprland cambia al momento.
Para instalar los archivos sin activar nada: `HTB_SET_STYLE=0 ./install.sh hypr-post desktop-theme`.

## 6. Tema de login (SDDM): sddm-astronaut-theme

Tema: [Keyitdev/sddm-astronaut-theme](https://github.com/Keyitdev/sddm-astronaut-theme#detailed-previews)
(capturas de todas las variantes en ese enlace). Lo instalé a mano el 2026-12-20 con su `setup.sh`;
la etapa `sddm-theme` reproduce esa instalación.

**Estado instalado**
| | |
|---|---|
| Ruta | `/usr/share/sddm/themes/sddm-astronaut-theme` (commit `abb3163`, 2026-09-18) |
| Variante | `post-apocalyptic_hacker` (línea `ConfigFile=` de `metadata.desktop`) |
| Activación | `/etc/sddm.conf` → `[Theme] Current=sddm-astronaut-theme` |
| Teclado virtual | `/etc/sddm.conf.d/virtualkbd.conf` → `InputMethod=qtvirtualkeyboard` |
| Fuentes | se copian de `Fonts/` a `/usr/share/fonts/` (Fragile Bombers, Orbitron, etc.) |
| Dependencias | `qt6-svg-dev qml6-module-qtquick-virtualkeyboard qt6-multimedia-dev qml6-module-qtmultimedia qml6-module-qtquick-controls qml6-module-qtquick-effects libxcb-cursor0` |

**Uso**
```bash
./install.sh sddm-theme                                          # variante por defecto
SDDM_THEME_VARIANT=cyberpunk ./install.sh sddm-theme             # otra variante
sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/sddm-astronaut-theme   # vista previa
```
Variantes: `astronaut`, `black_hole`, `cyberpunk`, `hyprland_kath`, `jake_the_dog`, `japanese_aesthetic`,
`pixel_sakura`, `pixel_sakura_static`, `post-apocalyptic_hacker`, `purple_leaves`.
Para retocar colores, fondo o fuente: `sudo nvim /usr/share/sddm/themes/sddm-astronaut-theme/Themes/<variante>.conf`.

**Elegir Hyprland en el login**: el selector de sesión es el texto pequeño **"Session (...)"** debajo del
formulario. Haz clic y elige *Hyprland*. SDDM recuerda la última sesión. En esta variante el texto venía casi
invisible (café sobre fondo oscuro): la etapa `sddm-theme` crea `Themes/<variante>.conf.user` con un color
legible (`SDDM_SESSION_COLOR=#rrggbb` para cambiarlo). Ese archivo se carga encima del tema y no lo modifica.

**Ojo**
- El `setup.sh` oficial añadió un repo APT externo para instalar `gum` (su menú interactivo):
  `/etc/apt/sources.list.d/charm.list` + `/etc/apt/keyrings/charm.gpg`. Mi script **no** lo usa.
  Si no quieres repos de terceros en Kali:
  `sudo rm /etc/apt/sources.list.d/charm.list /etc/apt/keyrings/charm.gpg && sudo apt update`
  (`gum` sigue instalado; quítalo con `sudo apt remove gum` si no lo usas).
- `/etc/sddm.conf.d/kde_settings.conf` todavía dice `Current=monochrome`. Manda `/etc/sddm.conf` porque
  SDDM lo lee al final. Por eso, si cambias el tema desde *Configuración de KDE → Pantalla de inicio de sesión*,
  no tendrá efecto: hazlo con la etapa `sddm-theme` o editando `/etc/sddm.conf`.
- Para volver al tema de Kali: borra `/etc/sddm.conf` (queda el de `kde_settings.conf`).
- Timeshift sí guarda `/usr/share` y `/etc`, así que restaurar un snapshot anterior a la instalación quita el tema.

---

## 7. Docker para laboratorios

- **Rootless por defecto** (`docker context use rootless`): el daemon corre como tu usuario, así que
  un escape del contenedor no da root en el host. Viene bien para levantar máquinas vulnerables.
- Tu usuario **no** está en el grupo `docker`, porque ese grupo equivale a root.
- El daemon normal (rootful) está instalado pero apagado al arrancar. Si un lab lo exige
  (`--privileged` real, `--network host` con raw sockets, montar dispositivos):
  ```bash
  sudo systemctl start docker && drootful   # usar
  drootless                                  # volver
  ```
- Puertos <1024 en rootless (80/443/445): `DOCKER_LOW_PORTS=1 ./install.sh docker`.
- Contenedores rootless vivos sin sesión abierta: `sudo loginctl enable-linger $USER`.
- `dive <imagen>` inspecciona capas, útil para buscar secretos en imágenes de un CTF.

---

## 8. Qué instala

**Base (`packages/apt-base.txt`)**: zsh + plugins, lsd, bat, fzf, zoxide, tmux (+tpm), neovim, stow,
btop, lazygit, fd, ripgrep, git-delta (pager de lazygit), tealdeer (`tldr`), duf, ncdu, fastfetch,
glow, wl-clipboard/xclip, previews de yazi (ffmpegthumbnailer, poppler, 7z, imagemagick), timeshift.

**GitHub (`scripts/15-github-tools.sh`)**: yazi, lazydocker, dive → `~/.local/bin`.
Para actualizarlas: `FORCE=1 ./install.sh tools`.

**Tema SDDM (`scripts/25-sddm-theme.sh`)**: sddm-astronaut-theme fijado al commit `abb3163`.

**Extras opcionales (`./install.sh extras`)**: seclists, feroxbuster, ffuf, gobuster, rlwrap, pipx,
golang, remmina, flameshot. Edita `packages/apt-extra.txt`.

---

## 9. Notas de migración (desde mi config anterior)

- `.zshrc` dividido en módulos `~/.config/zsh/*.zsh`.
- **PATH**: antes se sobrescribía entero (incluía `/root/.local/bin` y perdía `~/.local/bin`). Ahora se añade sin duplicados.
- Bloque `fnm` duplicado → uno solo. `HISTSIZE` 1000 → 50000 (atuin sigue siendo el histórico principal).
- `settarget` (el de `/usr/local/bin`) escribía en `/etc/hosts`, pero `htb_target.sh` leía `~/.config/bin/target`,
  así que la barra siempre decía "No target". El wrapper ahora actualiza los dos.
- `extractPorts` usaba `xclip`, que no funciona en Wayland. Ahora usa `wl-copy` o `xclip` según la sesión.
- `catn` ahora es el `cat` real (antes `cat` era un alias de bat y `catn` apuntaba a ese alias).
- TPM no estaba instalado aunque `.tmux.conf` lo usa. Ahora se instala (en tmux: `prefix + I`).

**Pendiente / a revisar por ti**
- `kitty.conf` tiene `use_software_render yes`. En Hyprland con la iGPU Intel no hace falta; si kitty va lento, quítalo.
- `kitty_start` llama a `~/.config/fastfetch/config.jsonc`, que KooL crea al instalar sus dots.
- Los scripts de polybar/bspwm (`htb_status.sh`, etc.) se conservan para la sesión X11.

---

## Contribuir

Issues y PRs bienvenidos: lee [`CONTRIBUTING.md`](CONTRIBUTING.md). Para fallos de seguridad,
[`SECURITY.md`](SECURITY.md). Cambios en [`CHANGELOG.md`](CHANGELOG.md).

---

## Licencia

MIT para el código propio (`LICENSE`). Los archivos de KooL y otros terceros conservan su licencia:
ver [`THIRD_PARTY.md`](THIRD_PARTY.md).

> **Aviso**: Kali + Hyprland no es una combinación soportada oficialmente por Debian-Hyprland.
> Haz siempre `./install.sh snapshot` antes. Úsalo bajo tu propio riesgo.

