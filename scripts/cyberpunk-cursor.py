#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Genera el cursor Cyberpunk-Neon a partir del código fuente de Bibata.

Bibata (https://github.com/ful1e5/Bibata_Cursor, GPL-3.0) dibuja sus SVG con
colores de marcador: verde = relleno, azul = contorno, rojo = disco del
spinner y cuatro colores para los segmentos del spinner. Este script los
sustituye por la paleta Cyberpunk-Neon y construye el tema en dos formatos:

  * Xcursor (cursors/):  con xcursorgen, para GTK, XWayland y el resto.
  * hyprcursor (hyprcursors/ + manifest.hl): SVG escalables para Hyprland.

Sólo usa la biblioteca estándar, GdkPixbuf (el cargador SVG de librsvg que
ya usa GTK) y xcursorgen / hyprcursor-util.

Uso:
  python3 -I cyberpunk-cursor.py BIBATA_SRC DESTINO [--name N] [--variant original|modern]

DESTINO es la carpeta del tema (p. ej. ~/.icons/Cyberpunk-Neon-Cursors); se
reemplaza entera. El tema resultante es una obra derivada de Bibata y se
distribuye bajo GPL-3.0 (se copia su LICENSE dentro).
"""
import argparse
import os
import re
import shutil
import subprocess
import sys
import tempfile
import tomllib
from pathlib import Path

import gi

gi.require_version("GdkPixbuf", "2.0")
from gi.repository import GdkPixbuf  # noqa: E402

PANEL, CYAN, VIOLET, PINK, YELLOW, DIM = (
    "#0c081a", "#05d9e8", "#b967ff", "#ff2a6d", "#f9f002", "#7a6f99")

EDGE_ID = "cpnEdge"
EDGE_DEFS = (
    f'<defs><linearGradient id="{EDGE_ID}" gradientUnits="userSpaceOnUse" '
    'x1="40" y1="20" x2="220" y2="236">'
    f'<stop offset="0" stop-color="{CYAN}"/>'
    f'<stop offset="0.55" stop-color="{VIOLET}"/>'
    f'<stop offset="1" stop-color="{PINK}"/>'
    "</linearGradient></defs>")

# color de marcador de Bibata -> color Cyberpunk-Neon
COLORS = {
    "#00FF00": PANEL,                # relleno
    "#0000FF": f"url(#{EDGE_ID})",   # contorno: degradado como el borde de ventana
    "#FF0000": PANEL,                # disco del spinner
    "#FCB813": YELLOW,               # segmentos del spinner
    "#F05024": PINK,
    "#7EBA41": CYAN,
    "#32A0DA": VIOLET,
    "#FE0000": PINK,                 # "prohibido"
    "#06B231": CYAN,                 # "+" de copiar / enlazar
    "#606060": DIM,
}
HEX_HASH = re.compile(r"^[0-9a-f]{32}$")
CANVAS = 256


def recolor(svg: str) -> str:
    for marker, new in COLORS.items():
        svg = re.sub(re.escape(marker), new, svg, flags=re.IGNORECASE)
    if f"url(#{EDGE_ID})" in svg:
        svg = re.sub(r"(<svg\b[^>]*>)", r"\1" + EDGE_DEFS, svg, count=1)
    return svg


def render_png(svg: str, size: int, out: Path) -> None:
    loader = GdkPixbuf.PixbufLoader.new_with_type("svg")
    loader.set_size(size, size)
    loader.write(svg.encode())
    loader.close()
    loader.get_pixbuf().savev(str(out), "png", [], [])


def frames_for(svg_dir: Path, png_pattern: str) -> list[Path]:
    stem = png_pattern.removesuffix(".png")
    if "*" not in stem:
        return [svg_dir / f"{stem}.svg"]
    base = stem.split("-*")[0]
    return sorted((svg_dir / base).glob("*.svg"))


def write_index(dest: Path, name: str) -> None:
    (dest / "index.theme").write_text(
        f"[Icon Theme]\nName={name}\n"
        "Comment=Cyberpunk-Neon: Bibata Original recoloreado (dotfiles-kali)\n")
    (dest / "cursor.theme").write_text(f"[Icon Theme]\nInherits={name}\n")


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("src", type=Path, help="carpeta del código de Bibata_Cursor")
    ap.add_argument("dest", type=Path, help="carpeta del tema a generar")
    ap.add_argument("--name", default="Cyberpunk-Neon-Cursors")
    ap.add_argument("--variant", default="original", choices=["original", "modern"])
    args = ap.parse_args()

    for tool in ("xcursorgen", "hyprcursor-util"):
        if not shutil.which(tool):
            print(f"falta {tool}", file=sys.stderr)
            return 1

    src = args.src.resolve()
    svg_dir = src / "svg" / args.variant
    config = tomllib.loads((src / "configs/normal/x.build.toml").read_text())
    cursors = config["cursors"]
    fallback = cursors.pop("fallback_settings")
    sizes = fallback["x11_sizes"]

    dest = args.dest.expanduser()
    with tempfile.TemporaryDirectory(prefix="cpn-cursor-") as tmp:
        tmp = Path(tmp)
        build = tmp / "theme"
        (build / "cursors").mkdir(parents=True)
        hypr = tmp / "hypr-src"
        (hypr / "hyprcursors").mkdir(parents=True)
        (hypr / "manifest.hl").write_text(
            f"name = {args.name}\n"
            "description = Cyberpunk-Neon (Bibata Original recoloreado)\n"
            "version = 1.0\ncursors_directory = hyprcursors\n")

        for key, cur in cursors.items():
            name = cur.get("x11_name", key)
            xh = cur.get("x_hotspot", fallback["x_hotspot"])
            yh = cur.get("y_hotspot", fallback["y_hotspot"])
            delay = cur.get("x11_delay", fallback["x11_delay"])
            frames = frames_for(svg_dir, cur["png"])
            if not frames or not all(f.is_file() for f in frames):
                print(f"  ! sin SVG para {name}, se omite", file=sys.stderr)
                continue
            animated = len(frames) > 1

            # hyprcursor: SVG recoloreados + meta.hl
            hdir = hypr / "hyprcursors" / name
            hdir.mkdir()
            meta = [
                "resize_algorithm = none",
                f"hotspot_x = {xh / CANVAS:.3f}",
                f"hotspot_y = {yh / CANVAS:.3f}",
                "",
            ]
            # Xcursor: PNG por tamaño y fotograma
            cfg = []
            for i, frame in enumerate(frames, 1):
                svg = recolor(frame.read_text())
                fname = f"{name}-{i:02d}.svg" if animated else f"{name}.svg"
                (hdir / fname).write_text(svg)
                meta.append(f"define_size = 0, {fname}" + (f", {delay}" if animated else ""))
                for s in sizes:
                    png = tmp / f"{name}-{s}-{i:02d}.png"
                    render_png(svg, s, png)
                    line = f"{s} {round(xh * s / CANVAS)} {round(yh * s / CANVAS)} {png}"
                    cfg.append(line + (f" {delay}" if animated else ""))
            meta.append("")
            for alias in cur.get("x11_symlinks", []):
                if not HEX_HASH.match(alias):
                    meta.append(f"define_override = {alias}")
            (hdir / "meta.hl").write_text("\n".join(meta) + "\n")

            cfg_file = tmp / f"{name}.cfg"
            cfg_file.write_text("\n".join(cfg) + "\n")
            subprocess.run(["xcursorgen", str(cfg_file), str(build / "cursors" / name)],
                           check=True)
            for alias in cur.get("x11_symlinks", []):
                link = build / "cursors" / alias
                if not link.exists():
                    link.symlink_to(name)
            print(f"  {name}{' (animado, %d fotogramas)' % len(frames) if animated else ''}")

        # hyprcursor-util empaqueta cada forma en un .hlc
        out = tmp / "hypr-out"
        out.mkdir()
        subprocess.run(["hyprcursor-util", "--create", str(hypr), "--output", str(out)],
                       check=True, stdout=subprocess.DEVNULL)
        packed = next(out.iterdir())
        shutil.copytree(packed / "hyprcursors", build / "hyprcursors")
        shutil.copy2(packed / "manifest.hl", build / "manifest.hl")

        write_index(build, args.name)
        shutil.copy2(src / "LICENSE", build / "LICENSE")
        (build / "README").write_text(
            "Cyberpunk-Neon-Cursors: obra derivada de Bibata Cursor\n"
            "(https://github.com/ful1e5/Bibata_Cursor), GPL-3.0 (ver LICENSE).\n"
            "Recoloreado con scripts/cyberpunk-cursor.py de dotfiles-kali.\n")

        if dest.exists():
            shutil.rmtree(dest)
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copytree(build, dest, symlinks=True)

    n = len(list((dest / "cursors").iterdir()))
    print(f"[+] {args.name}: {n} cursores X11 + hyprcursor en {dest}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
