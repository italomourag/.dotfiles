#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="$HOME/.config/build-openbox/openbox"

echo "==> Garantindo ferramentas de compilacao..."
sudo pacman -S --needed base-devel

echo "==> Preparando pasta de build em $BUILD_DIR..."
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"
find "$SCRIPT_DIR" -maxdepth 1 -type f ! -name 'install.sh' ! -name '.*' -exec cp -a {} "$BUILD_DIR"/ \;

echo "==> Compilando e instalando Openbox com o patch..."
cd "$BUILD_DIR"
makepkg -siC --skippgpcheck

if grep -qE '^\s*pkgname=("|'"'"')?openbox("|'"'"')?\s*$' "$BUILD_DIR/PKGBUILD"; then
    if ! grep -qE '^\s*IgnorePkg\s*=.*\bopenbox\b' /etc/pacman.conf; then
        echo ""
        echo "Lembrete: adicione 'IgnorePkg = openbox' em /etc/pacman.conf para o pacman -Syu nao sobrescrever o patch."
    fi
fi

echo ""
echo "Concluido! Se ja estiver no Openbox, encerre a sessao e entre novamente para carregar o novo binario."
