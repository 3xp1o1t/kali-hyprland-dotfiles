-- ==================================================
--  KoolDots (2026)
--  Project URL: https://github.com/LinuxBeginnings
--  License: GNU GPLv3
--  SPDX-License-Identifier: GPL-3.0-or-later
-- ==================================================
-- User decorations overrides.
-- dotfiles-kali: añade el tema "cyberpunk" (bordes de neón con degradado que gira,
-- esquinas cortadas a 45°, brillo violeta). THEME = "wallust" deja el comportamiento
-- original de KooL (colores generados desde el fondo de pantalla).

local THEME = "cyberpunk" -- "cyberpunk" | "wallust"

local home = os.getenv("HOME") or ""
local helper_path = home .. "/.config/hypr/lua/user_decorations_helper.lua"
local ok, helper = pcall(dofile, helper_path)
local wallust = (ok and helper and helper.load_wallust_colors)
  and helper.load_wallust_colors(home .. "/.config/hypr/wallust/wallust-hyprland.conf")
  or {}

if THEME == "cyberpunk" then
  -- Paleta compartida con el estilo de Waybar Cyberpunk-Neon
  local cyan, violet, pink = "rgba(05d9e8ff)", "rgba(b967ffff)", "rgba(ff2a6dff)"

  hl.config({
    general = {
      border_size = 2,
      gaps_in = 5,
      gaps_out = 10,
      col = {
        -- el degradado gira con la animación "borderangle" (preset Cyberpunk)
        active_border = { colors = { cyan, violet, pink, violet }, angle = 45 },
        inactive_border = { colors = { "rgba(5a3f9edd)", "rgba(2a1d52dd)" }, angle = 45 },
      },
    },
  })

  hl.config({
    decoration = {
      -- rounding_power = 1.0 convierte el redondeo en un corte recto a 45°
      rounding = 18,
      rounding_power = 1.0,
      active_opacity = 1.0,
      inactive_opacity = 0.92,
      fullscreen_opacity = 1.0,
      dim_inactive = true,
      dim_strength = 0.12,
      dim_special = 0.8,
      shadow = {
        -- sombra usada como halo de neón alrededor de la ventana activa
        enabled = true,
        range = 18,
        render_power = 3,
        color = "rgba(b967ff66)",
        color_inactive = "rgba(05030c88)",
      },
      blur = {
        enabled = true,
        size = 6,
        passes = 3,
        vibrancy = 0.25,
        noise = 0.015,
        new_optimizations = true,
        xray = false,
        ignore_opacity = true,
        special = true,
        popups = true,
      },
    },
  })

  hl.config({
    group = {
      col = {
        border_active = { colors = { violet, cyan }, angle = 45 },
        border_inactive = "rgba(3b2a63cc)",
      },
      groupbar = {
        col = {
          active = "rgba(b967ffff)",
          inactive = "rgba(1a1233ff)",
        },
      },
    },
  })
else
  local active_col = wallust.color12 or "rgba(8db4ffff)"
  local inactive_col = wallust.color10 or "rgba(5f6578ff)"

  hl.config({
    general = {
      border_size = 1,
      gaps_in = 4,
      gaps_out = 6,
      col = {
        active_border = active_col,
        inactive_border = inactive_col,
      },
    },
  })

  hl.config({
    decoration = {
      rounding = 10,
      active_opacity = 1.0,
      inactive_opacity = 0.95,
      fullscreen_opacity = 1.0,
      dim_inactive = true,
      dim_strength = 0.1,
      dim_special = 0.8,
      shadow = {
        enabled = true,
        range = 2,
        render_power = 1,
        color = active_col,
        color_inactive = inactive_col,
      },
      blur = {
        enabled = true,
        size = 6,
        passes = 3,
        new_optimizations = true,
        xray = false,
        ignore_opacity = true,
        special = true,
        popups = true,
      },
    },
  })

  hl.config({
    group = {
      col = {
        border_active = wallust.color15 or active_col,
      },
      groupbar = {
        col = {
          active = wallust.color0 or "rgba(0f111aff)",
        },
      },
    },
  })
end
