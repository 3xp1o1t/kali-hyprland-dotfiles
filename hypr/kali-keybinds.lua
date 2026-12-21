-- >>> dotfiles-kali keybinds >>>
-- Combinaciones libres en KooL Hyprland-Dots (verificado contra system_keybinds.lua)
bind("SUPER", "Y", exec_cmd("kitty --class yazi -e yazi"), { description = "Yazi (archivos TUI)" })
bind("SUPER SHIFT", "D", exec_cmd("kitty --class lazydocker -e lazydocker"), { description = "Lazydocker" })
bind("SUPER SHIFT", "L", exec_cmd("kitty --class lazygit -e lazygit"), { description = "Lazygit" })
bind("SUPER SHIFT", "T", exec_cmd("kitty --class btop -e btop"), { description = "btop" })
-- Intercambio: SUPER+C = navegador, SUPER+B = menú SSH (en KooL era al revés)
unbind("SUPER", "B")
unbind("SUPER", "C")
bind("SUPER", "C", exec_cmd('xdg-open "https://"'), { description = "open default browser" })
bind("SUPER", "B", exec_cmd("$HOME/.config/hypr/scripts/rofi-ssh-menu.sh"), { description = "SSH session manager" })
-- <<< dotfiles-kali keybinds <<<
