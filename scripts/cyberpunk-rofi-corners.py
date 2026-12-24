#!/usr/bin/env python3
"""Genera las esquinas cortadas del tema de rofi Cyberpunk-Neon (dotfiles-kali, MIT).

rofi no puede recortar ventanas ni posicionar paradas en sus degradados, así que el
marco se arma con piezas: dos esquinas de CxC px en PNG (corte a 45° + filo de neón)
y líneas/fondos que se estiran solos. Cambia aquí la paleta y vuelve a ejecutarlo.

Uso: cyberpunk-rofi-corners.py <carpeta_salida> [tamaño=20]
"""
import sys
from pathlib import Path
from PIL import Image, ImageDraw

out = Path(sys.argv[1]); out.mkdir(parents=True, exist_ok=True)
C = int(sys.argv[2]) if len(sys.argv) > 2 else 20
SS = 8                                    # supersampling para antialiasing
PANEL = (12, 8, 26, 235)                  # mismo fondo que la ventana de rofi
EDGE = 2                                  # grosor del filo en px (como los bordes)
TL, BR = (5, 217, 232, 255), (255, 42, 109, 255)   # cian / rosa

def corner(color, flip):
    s = C * SS
    im = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    e = EDGE * SS * 2 ** 0.5              # grosor perpendicular -> desplazamiento en x+y
    # relleno: la mitad interior del cuadrado
    d.polygon([(s, 0), (s, s), (0, s)], fill=PANEL)
    # filo de neón pegado a la diagonal
    d.polygon([(s, 0), (0, s), (e, s), (s, e)], fill=color)
    im = im.resize((C, C), Image.LANCZOS)
    return im.transpose(Image.ROTATE_180) if flip else im

corner(TL, False).save(out / "cut-tl.png")
corner(BR, True).save(out / "cut-br.png")
print("ok:", out / "cut-tl.png", out / "cut-br.png")
