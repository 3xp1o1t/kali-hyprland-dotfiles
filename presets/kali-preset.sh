# Preset de Debian-Hyprland para Kali (dotfiles-kali)
# Formato del preset.sh original del repo. "ON"/"OFF" entre comillas.

nvidia="OFF"        # ON solo si tienes GPU NVIDIA (ver HOWTO-Install-NVIDIA-drivers del repo)
gtk_themes="ON"     # necesario para el cambio claro/oscuro de KooL
bluetooth="ON"
thunar="ON"         # gestor de archivos gráfico por defecto en KooL (SUPER+E)
input_group="ON"    # módulo keyboard-state de waybar
ags="OFF"           # overview lo hace quickshell; AGS v1 es legado
sddm="OFF"          # Kali ya usa SDDM: Hyprland aparece como sesión sin tocarlo
sddm_theme="OFF"    # OFF: el tema lo pone scripts/25-sddm-theme.sh (sddm-astronaut).
                    # El de KooL (simple-sddm-2) es un fork de ese mismo tema y lo sobrescribiría.
zsh="OFF"           # ¡OFF! el módulo zsh reemplaza ~/.zshrc por el de oh-my-zsh
pokemon="OFF"
rog="OFF"
dots="ON"           # KooL Hyprland-Dots (waybar, rofi, swaync, quickshell, temas...)
