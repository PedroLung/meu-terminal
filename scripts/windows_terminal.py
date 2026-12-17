"""Põe o esquema Cacto no settings.json do Windows Terminal e liga no perfil do WSL.

Uso: python3 windows_terminal.py <settings.json> <cacto-colors.json> [nome da distro]
"""
import json
import re
import sys

settings_path, colors_path = sys.argv[1], sys.argv[2]
distro = sys.argv[3] if len(sys.argv) > 3 else ""

texto = open(settings_path, encoding="utf-8-sig").read()
try:
    settings = json.loads(texto)
except json.JSONDecodeError:
    # o Windows Terminal aceita comentários e vírgulas sobrando; tira e tenta de novo
    sem_coment = re.sub(r'("(?:\\.|[^"\\])*")|//[^\n]*|/\*.*?\*/', lambda m: m.group(1) or "", texto, flags=re.S)
    settings = json.loads(re.sub(r",(\s*[}\]])", r"\1", sem_coment))

cacto = json.load(open(colors_path, encoding="utf-8"))
esquemas = [s for s in settings.get("schemes", []) if s.get("name") != cacto["name"]]
settings["schemes"] = [cacto] + esquemas

perfis = settings.setdefault("profiles", {})
lista = perfis.get("list", []) if isinstance(perfis, dict) else perfis
wsl = [p for p in lista if p.get("source") in ("Microsoft.WSL", "Windows.Terminal.Wsl")]
alvo = [p for p in wsl if distro and p.get("name") == distro] or wsl
if not alvo:
    sys.exit("nenhum perfil do WSL encontrado no Windows Terminal")

for p in alvo:
    p["colorScheme"] = cacto["name"]
    p.setdefault("cursorShape", "bar")
    p.setdefault("padding", "14")
    # transparência simples: o acrílico some quando a janela perde o foco
    p.setdefault("opacity", 97)
    p.setdefault("useAcrylic", False)
    p.setdefault("font", {"size": 14, "weight": "semi-bold", "cellHeight": "1.2"})

with open(settings_path, "w", encoding="utf-8") as f:
    json.dump(settings, f, indent=4, ensure_ascii=False)
    f.write("\n")
