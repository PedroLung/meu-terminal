#!/usr/bin/env bash
# Instalador do meu-terminal: tema Cacto verde + zsh turbinado + cacto no fastfetch.
# Uso: ./install.sh [--sem-pacotes] [--sem-shell] [--sem-cores] [--ajuda]
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.config/meu-terminal/backups/$(date +%Y%m%d-%H%M%S)"
PACOTES=1 SHELL_ZSH=1 CORES=1

for arg in "$@"; do
  case $arg in
    --sem-pacotes) PACOTES=0 ;;
    --sem-shell)   SHELL_ZSH=0 ;;
    --sem-cores)   CORES=0 ;;
    -h|--ajuda|--help) sed -n '2,3p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "Opção desconhecida: $arg (use --ajuda)"; exit 1 ;;
  esac
done

verde=$'\e[38;2;79;191;139m' cinza=$'\e[38;2;143;135;123m' verm=$'\e[38;2;236;129;117m' r=$'\e[0m'
passo() { printf '\n%s==>%s %s\n' "$verde" "$r" "$*"; }
info()  { printf '    %s%s%s\n' "$cinza" "$*" "$r"; }
aviso() { printf '    %s!%s %s\n' "$verm" "$r" "$*"; }

if [[ $EUID -eq 0 ]]; then SUDO=''; else SUDO='sudo'; fi
[[ -r /etc/os-release ]] && . /etc/os-release
if [[ ${ID:-} != ubuntu && ${ID_LIKE:-} != *ubuntu* && ${ID_LIKE:-} != *debian* ]]; then
  aviso "Isto foi feito pro Ubuntu; o teu sistema é ${PRETTY_NAME:-desconhecido}. Vou tentar mesmo assim."
fi

# ---------- 1. pacotes ----------
instalar_fastfetch() {
  command -v fastfetch >/dev/null && return 0
  $SUDO apt-get install -y fastfetch >/dev/null 2>&1 && return 0
  # Ubuntu 24.04 e anteriores não têm fastfetch no apt: baixa o .deb oficial do GitHub
  local arch
  case $(dpkg --print-architecture) in
    amd64) arch=amd64 ;; arm64) arch=aarch64 ;;
    *) aviso "fastfetch: arquitetura $(dpkg --print-architecture) sem .deb pronto, pulei"; return 0 ;;
  esac
  local tmp; tmp=$(mktemp -d)
  info "fastfetch não está no apt desta versão, baixando do GitHub..."
  if curl -fsSL -o "$tmp/fastfetch.deb" \
       "https://github.com/fastfetch-cli/fastfetch/releases/latest/download/fastfetch-linux-$arch.deb" &&
     $SUDO apt-get install -y "$tmp/fastfetch.deb" >/dev/null; then
    :
  else
    aviso "não consegui instalar o fastfetch; o terminal funciona, só sem o cacto"
  fi
  rm -rf "$tmp"
}

if (( PACOTES )); then
  passo "Instalando pacotes (vai pedir a tua senha do sudo)"
  export DEBIAN_FRONTEND=noninteractive
  $SUDO apt-get update -qq
  $SUDO apt-get install -y -qq zsh git curl ca-certificates python3 zsh-autosuggestions zsh-syntax-highlighting fzf >/dev/null
  info "zsh, git, curl, python3, zsh-autosuggestions, zsh-syntax-highlighting, fzf"
  if $SUDO apt-get install -y -qq eza >/dev/null 2>&1; then info "eza"
  else aviso "eza não existe no apt desta versão; o ls normal colorido vai ser usado"; fi
  instalar_fastfetch
  command -v fastfetch >/dev/null && info "fastfetch $(fastfetch --version | awk '{print $2}')"
else
  passo "Pulando pacotes (--sem-pacotes)"
fi
command -v python3 >/dev/null || { aviso "preciso do python3 pra continuar (sudo apt install python3)"; exit 1; }

# ---------- 2. arquivos de configuração ----------
copiar() {  # copiar <origem no repo> <destino>
  local src="$REPO/$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [[ -e $dst ]] && ! cmp -s "$src" "$dst"; then
    mkdir -p "$BACKUP"
    cp -a "$dst" "$BACKUP/$(basename "$dst")"
    info "$dst  (o antigo foi pro backup)"
  else
    info "$dst"
  fi
  cp "$src" "$dst"
}

passo "Copiando configurações"
copiar config/zshrc                    "$HOME/.zshrc"
copiar config/fastfetch.jsonc          "$HOME/.config/fastfetch/config.jsonc"
copiar config/cozy.bash                "$HOME/.config/cozy/cozy.bash"
copiar config/claude-theme-cacto.json "$HOME/.claude/themes/cacto.json"

linha='[ -f ~/.config/cozy/cozy.bash ] && . ~/.config/cozy/cozy.bash'
if ! grep -qF 'cozy/cozy.bash' "$HOME/.bashrc" 2>/dev/null; then
  printf '\n# tema cacto (meu-terminal)\n%s\n' "$linha" >> "$HOME/.bashrc"
  info "~/.bashrc: tema ligado também no bash"
fi

# ---------- 3. zsh como shell padrão ----------
if (( SHELL_ZSH )); then
  passo "Deixando o zsh como shell padrão"
  zsh_bin=$(command -v zsh || true)
  atual=$(getent passwd "$(id -un)" | cut -d: -f7)
  if [[ -z $zsh_bin ]]; then
    aviso "zsh não está instalado; rode sem --sem-pacotes ou: sudo apt install zsh"
  elif [[ $atual == "$zsh_bin" || $atual == */zsh ]]; then
    info "já é o zsh"
  elif $SUDO chsh -s "$zsh_bin" "$(id -un)"; then
    info "pronto: $atual -> $zsh_bin"
  else
    aviso "não deu pra trocar; rode depois: chsh -s $zsh_bin"
  fi
fi

# ---------- 4. cores do terminal ----------
cores_windows_terminal() {
  local local_app wt achou=0
  local_app=$(cmd.exe /c 'echo %LOCALAPPDATA%' 2>/dev/null | tr -d '\r') || true
  [[ -n $local_app ]] && local_app=$(wslpath "$local_app" 2>/dev/null) || true
  for wt in "$local_app"/Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json \
            "$local_app"/Packages/Microsoft.WindowsTerminalPreview_8wekyb3d8bbwe/LocalState/settings.json \
            "$local_app"/Microsoft/Windows\ Terminal/settings.json; do
    [[ -f $wt ]] || continue
    achou=1
    mkdir -p "$BACKUP"
    cp "$wt" "$BACKUP/windows-terminal-settings.json"
    python3 -I "$REPO/scripts/windows_terminal.py" "$wt" "$REPO/config/cacto-colors.json" "${WSL_DISTRO_NAME:-}" \
      && info "Windows Terminal: esquema Cacto aplicado no perfil ${WSL_DISTRO_NAME:-do WSL}" \
      || aviso "não consegui editar $wt (backup em $BACKUP)"
  done
  (( achou )) || aviso "não achei o settings.json do Windows Terminal; veja no README como pôr as cores na mão"
}

cores_gnome_terminal() {
  # Perfil "Cacto" com um UUID fixo, pra rodar de novo sem duplicar
  local uuid=6d1f5a2e-3c4b-4f7a-9e8d-5a6b7c8d9e0f
  local base=org.gnome.Terminal.Legacy.Profile:/org/gnome/terminal/legacy/profiles:/:$uuid/
  local lista
  lista=$(gsettings get org.gnome.Terminal.ProfilesList list)
  if [[ $lista != *"$uuid"* ]]; then
    lista=$(python3 -I -c 'import ast,sys; l=ast.literal_eval(sys.argv[1].replace("@as ","")); l.append(sys.argv[2]); print(l)' "$lista" "$uuid")
    gsettings set org.gnome.Terminal.ProfilesList list "$lista"
  fi
  # lê as cores do mesmo arquivo usado pelo Windows Terminal
  local bg fg cursor sel palette
  read -r bg fg cursor sel palette < <(python3 -I -c '
import json,sys
c=json.load(open(sys.argv[1]))
nomes="black red green yellow blue purple cyan white".split()
pal=[c[n] for n in nomes]+[c["bright"+n.capitalize()] for n in nomes]
print(c["background"],c["foreground"],c["cursorColor"],c["selectionBackground"],str(pal).replace(" ",""))' "$REPO/config/cacto-colors.json")
  gsettings set "$base" visible-name 'Cacto'
  gsettings set "$base" use-theme-colors false
  gsettings set "$base" background-color "$bg"
  gsettings set "$base" foreground-color "$fg"
  gsettings set "$base" palette "$palette"
  gsettings set "$base" bold-is-bright false
  gsettings set "$base" cursor-colors-set true
  gsettings set "$base" cursor-background-color "$cursor"
  gsettings set "$base" cursor-foreground-color "$bg"
  gsettings set "$base" highlight-colors-set true
  gsettings set "$base" highlight-background-color "$sel"
  gsettings set "$base" highlight-foreground-color "$fg"
  gsettings set "$base" cursor-shape 'ibeam'
  gsettings set org.gnome.Terminal.ProfilesList default "$uuid"
  info "GNOME Terminal: perfil Cacto criado e escolhido como padrão"
}

if (( CORES )); then
  passo "Aplicando as cores Cacto no terminal"
  if grep -qi microsoft /proc/version 2>/dev/null; then
    cores_windows_terminal
  elif command -v gsettings >/dev/null && gsettings list-schemas 2>/dev/null | grep -q '^org.gnome.Terminal.ProfilesList$' \
       && [[ -n ${DBUS_SESSION_BUS_ADDRESS:-} || -n ${DISPLAY:-}${WAYLAND_DISPLAY:-} ]]; then
    cores_gnome_terminal || aviso "não consegui criar o perfil no GNOME Terminal"
  else
    aviso "não reconheci o teu terminal; as cores estão em config/cacto-colors.json pra pôr na mão"
  fi
fi

# ---------- fim ----------
printf '\n%s Pronto!%s\n' "$verde" "$r"
info "1. Feche e abra o terminal de novo (ou uma aba nova) pra ver o cacto."
info "2. Se usa o Claude Code, digite /theme lá dentro e escolha Cacto."
[[ -d $BACKUP ]] && info "Os arquivos antigos estão em $BACKUP"
exit 0
