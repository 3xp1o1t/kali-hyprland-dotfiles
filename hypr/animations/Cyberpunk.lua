-- ==================================================
--  Cyberpunk — preset de animaciones de dotfiles-kali (MIT)
--  Rápido y "digital": las ventanas aparecen con un pequeño rebote (popin),
--  los escritorios se deslizan con fundido y el degradado de neón del borde
--  gira sin parar (borderangle en bucle; más lento = speed más alto).
--  Elegirlo / volver a otro: SUPER+SHIFT+A
-- ==================================================

hl.config({
  animations = {
    enabled = true,
  },
})

hl.curve("cyber", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })   -- entra con rebote leve
hl.curve("snap", { type = "bezier", points = { { 0.2, 1.0 }, { 0.3, 1.0 } } })      -- seco, sin rebote
hl.curve("cutOut", { type = "bezier", points = { { 0.6, 0.0 }, { 0.9, 0.4 } } })    -- sale acelerando
hl.curve("liner", { type = "bezier", points = { { 1, 1 }, { 1, 1 } } })

hl.animation({ leaf = "windows", enabled = true, speed = 4, bezier = "cyber", style = "popin 85%" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 3.5, bezier = "cyber", style = "popin 80%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2.5, bezier = "cutOut", style = "popin 90%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 4, bezier = "snap", style = "slide" })

hl.animation({ leaf = "border", enabled = true, speed = 3, bezier = "snap" })
hl.animation({ leaf = "borderangle", enabled = true, speed = 80, bezier = "liner", style = "loop" })

hl.animation({ leaf = "fade", enabled = true, speed = 3, bezier = "snap" })
hl.animation({ leaf = "fadeDim", enabled = true, speed = 4, bezier = "snap" })

hl.animation({ leaf = "layersIn", enabled = true, speed = 3, bezier = "cyber", style = "slide" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 2, bezier = "cutOut", style = "fade" })

hl.animation({ leaf = "workspaces", enabled = true, speed = 4, bezier = "snap", style = "slidefade 15%" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 4, bezier = "cyber", style = "slidefadevert 20%" })
