#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Completa el tema de iconos Cyberpunk-Neon con alias de tipos de archivo.

candy-icons trae ~280 iconos de tipos de archivo. Para el resto, Thunar y GTK
eligen el icono más específico que exista en *cualquier* tema de la cadena
(p. ej. application-x-shellscript de breeze-dark, gris) antes que el genérico
de candy. Este script recorre la base de datos MIME del sistema y, para cada
tipo que candy no tenga, crea en el tema envoltorio un enlace al icono
genérico de candy de su familia (texto, script, imagen, audio, comprimido...).

Uso: python3 -I cyberpunk-icon-aliases.py ~/.icons/Cyberpunk-Neon ~/.icons/candy-icons
"""
import os
import sys
from pathlib import Path

MIME_DIRS = [Path("/usr/share/mime"), Path.home() / ".local/share/mime"]

# genéricos que candy no tiene -> sustituto que sí tiene
GENERIC_SUBST = {
    "text-plain": "text-x-generic",
    "text-x-generic-template": "text-x-generic",
    "application-xml": "text-html",
    "application-x-generic": "application-octet-stream",
    "org.wireshark.Wireshark-mimetype": "wireshark",
    "org.wireshark.Stratoshark-mimetype": "wireshark",
}


def candy_index(candy: Path) -> dict[str, Path]:
    idx: dict[str, Path] = {}
    for sub in ("mimetypes", "apps", "places", "devices", "status", "preferences"):
        for p in sorted((candy / sub).rglob("*.svg")):
            idx.setdefault(p.stem, p)
    return idx


def mime_types() -> dict[str, str]:
    """tipo MIME -> nombre de icono genérico (como lo calcula GIO)"""
    generic: dict[str, str] = {}
    for d in MIME_DIRS:
        f = d / "generic-icons"
        if f.is_file():
            for line in f.read_text().splitlines():
                if ":" in line:
                    mt, icon = line.split(":", 1)
                    generic[mt] = icon
    result = {}
    for d in MIME_DIRS:
        f = d / "types"
        if f.is_file():
            for mt in f.read_text().split():
                media = mt.split("/", 1)[0]
                result[mt] = generic.get(mt, f"{media}-x-generic")
    return result


def main() -> int:
    if len(sys.argv) != 3:
        print(__doc__.strip().splitlines()[-1], file=sys.stderr)
        return 2
    wrapper, candy = Path(sys.argv[1]).expanduser(), Path(sys.argv[2]).expanduser()
    idx = candy_index(candy)
    out = wrapper / "mimetypes" / "scalable"
    out.mkdir(parents=True, exist_ok=True)
    made = 0
    for mt, gen in mime_types().items():
        specific = mt.replace("/", "-")
        if specific in idx:
            continue
        target = idx.get(gen) or idx.get(GENERIC_SUBST.get(gen, ""))
        if target is None:
            continue
        link = out / f"{specific}.svg"
        if link.is_symlink() or link.exists():
            link.unlink()
        link.symlink_to(os.path.relpath(target, out))
        made += 1
    print(f"{made} alias de tipos de archivo -> iconos genéricos de candy")
    return 0


if __name__ == "__main__":
    sys.exit(main())
