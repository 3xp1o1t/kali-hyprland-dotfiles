#!/usr/bin/env python3
"""Genera el dragón de Kali como arte braille a color (ANSI truecolor) para fastfetch.

No depende del tamaño en píxeles de la terminal (a diferencia de chafa/kitty), así que
se ve igual dentro y fuera de tmux. Usa el logo que trae Kali (plymouth): la imagen no
se incluye en el repo.

Uso: kali-logo.py <png origen> <salida.ansi> [columnas]
"""
import sys
from PIL import Image

src, dst = sys.argv[1], sys.argv[2]
cols = int(sys.argv[3]) if len(sys.argv) > 3 else 38
c1, c2 = (0x89, 0xB4, 0xFA), (0xCB, 0xA6, 0xF7)   # catppuccin blue -> mauve

im = Image.open(src).convert("LA")
w, h = im.size
pw = cols * 2                                  # 2 puntos por columna
ph = round(h * pw / w / 4) * 4                 # múltiplo de 4 (filas braille)
# LANCZOS conserva las líneas finas; luego se usa el alfa (o luminancia) como "tinta"
im = im.resize((pw, ph), Image.LANCZOS)
px = im.load()

def ink(x, y):
    l, a = px[x, y]
    return (a / 255) * (l / 255) > 0.28

# bits braille: (dx, dy) -> bit
BITS = {(0, 0): 0x01, (0, 1): 0x02, (0, 2): 0x04, (1, 0): 0x08,
        (1, 1): 0x10, (1, 2): 0x20, (0, 3): 0x40, (1, 3): 0x80}
out = []
rows = ph // 4
for r in range(rows):
    line = []
    for c in range(cols):
        code = 0
        for (dx, dy), bit in BITS.items():
            if ink(c * 2 + dx, r * 4 + dy):
                code |= bit
        if code:
            t = (c / max(cols - 1, 1) + r / max(rows - 1, 1)) / 2   # degradado diagonal
            rgb = tuple(round(a + (b - a) * t) for a, b in zip(c1, c2))
            line.append("\x1b[38;2;%d;%d;%dm%s" % (*rgb, chr(0x2800 + code)))
        else:
            line.append(" ")
    out.append("".join(line).rstrip() + "\x1b[0m")
# quitar filas vacías arriba/abajo
while out and out[0].strip("\x1b[0m ") == "":
    out.pop(0)
while out and out[-1].strip("\x1b[0m ") == "":
    out.pop()
open(dst, "w", encoding="utf-8").write("\n".join(out) + "\n")
