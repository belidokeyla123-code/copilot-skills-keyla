#!/usr/bin/env bash
# Instalador universal para GitHub Copilot Instructions
# Funciona em Linux e Windows (Git Bash / WSL)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_INSTRUCTIONS="$SCRIPT_DIR/.github/copilot-instructions.md"
SRC_INSTRUCTIONS_DIR="$SCRIPT_DIR/.github/instructions"
SRC_SKILLS="$SCRIPT_DIR/skills"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

ok() { echo -e "${GREEN}[OK]${NC} $*"; }
warn() { echo -e "${YELLOW}[!!]${NC} $*"; }
err() { echo -e "${RED}[ERR]${NC} $*" >&2; }

detect_os() {
  case "$(uname -s)" in
    Linux*)   echo "linux" ;;
    Darwin*)  echo "macos" ;;
    CYGWIN*|MINGW*|MSYS*) echo "windows" ;;
    *)        echo "unknown" ;;
  esac
}

install_local() {
  local target_dir="${1:-$PWD}"

  if [ ! -f "$SRC_INSTRUCTIONS" ]; then
    err "Arquivo copilot-instructions.md não encontrado em $SRC_INSTRUCTIONS"
    exit 1
  fi

  mkdir -p "$target_dir/.github"
  cp "$SRC_INSTRUCTIONS" "$target_dir/.github/copilot-instructions.md"
  ok "Instalado: $target_dir/.github/copilot-instructions.md"

  if [ -d "$SRC_INSTRUCTIONS_DIR" ]; then
    mkdir -p "$target_dir/.github/instructions"
    cp -r "$SRC_INSTRUCTIONS_DIR/." "$target_dir/.github/instructions/"
    local count
    count=$(find "$target_dir/.github/instructions" -maxdepth 1 -name "*.md" | wc -l)
    ok "Instaladas $count instruções em $target_dir/.github/instructions/"
  fi

  if [ -d "$SRC_SKILLS" ]; then
    mkdir -p "$target_dir/.github/skills"
    cp -r "$SRC_SKILLS/." "$target_dir/.github/skills/"
    local count
    count=$(find "$target_dir/.github/skills" -maxdepth 2 -name "SKILL.md" | wc -l)
    ok "Instaladas $count skills em $target_dir/.github/skills/"
  fi
}

install_global() {
  local os
  os=$(detect_os)

  case "$os" in
    linux|macos)
      local config_dir="${HOME}/.config/Code/User"
      if [ ! -d "$config_dir" ]; then
        warn "VS Code config não encontrado em $config_dir"
        warn "Instalando no diretório atual como fallback"
        install_local "$PWD"
        return
      fi
      mkdir -p "$config_dir"
      cp "$SRC_INSTRUCTIONS" "$config_dir/copilot-instructions.md"
      ok "Instalado globalmente: $config_dir/copilot-instructions.md"
      ;;
    windows)
      local appdata="${APPDATA:-$USERPROFILE/AppData/Roaming}"
      local config_dir="${appdata}/Code/User"
      if [ ! -d "$config_dir" ]; then
        warn "VS Code config não encontrado em $config_dir"
        install_local "$PWD"
        return
      fi
      mkdir -p "$config_dir"
      cp "$SRC_INSTRUCTIONS" "$config_dir/copilot-instructions.md"
      ok "Instalado globalmente: $config_dir/copilot-instructions.md"
      ;;
    *)
      warn "SO não reconhecido, instalando localmente"
      install_local "$PWD"
      ;;
  esac
}

echo ""
echo "===================================="
echo "  GitHub Copilot Instructions Setup"
echo "  Universal (Linux / Windows / Mac)"
echo "===================================="
echo ""

case "${1:-}" in
  --local)
    install_local "${2:-$PWD}"
    ;;
  --global|"")
    install_global
    ;;
  --help|-h)
    echo "Uso: $0 [--local <dir> | --global]"
    echo "  --local <dir>   Instala no diretório do projeto (default: current dir)"
    echo "  --global        Instala no VS Code global (detecta SO automaticamente)"
    echo "  --help          Mostra esta ajuda"
    exit 0
    ;;
  *)
    err "Argumento desconhecido: $1"
    exit 1
    ;;
esac

echo ""
ok "Instalação concluída!"
echo ""
echo "Reinicie o VS Code para ativar as novas instruções."
echo "O Copilot usará automaticamente estas regras nos seus projetos."
