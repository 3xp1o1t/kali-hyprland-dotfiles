#!/usr/bin/env python3
"""Crea configs/TOP-HTB-Kali a partir de un layout de KooL, añadiendo los
módulos HTB al inicio de modules-right. Uso: htb-waybar-layout.py <origen> <destino>"""
import sys, re
src, dst = sys.argv[1], sys.argv[2]
t = open(src, encoding="utf-8").read()
if "custom/htb-vpn" in t:
    sys.exit("el origen ya tiene los módulos HTB")
m = re.search(r'"modules-right"\s*:\s*\[', t)
if not m:
    sys.exit("no encontré modules-right en " + src)
ins = ('\n\t"custom/htb-vpn",\n\t"custom/separator#dot-line",'
       '\n\t"custom/htb-target",\n\t"custom/separator#dot-line",')
t = t[:m.end()] + ins + t[m.end():]
t = t.replace("// ### DEFAULT - Top ### //", "// ### HTB-Kali (dotfiles-kali, basado en TOP-Default) ### //", 1)
open(dst, "w", encoding="utf-8").write(t)
