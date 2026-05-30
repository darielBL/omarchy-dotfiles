#!/bin/bash
# install.sh - Restaura TODO (aplicaciones + configuraciones)

set -e  # Detener si hay error

echo "🚀 Restaurando sistema completo desde dotfiles..."

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$DOTFILES_DIR"

# ============================================
# 1. INSTALAR APLICACIONES
# ============================================

echo ""
echo "📦 Instalando paquetes desde pacman..."
if [ -f "pkglist-pacman.txt" ] && [ -s "pkglist-pacman.txt" ]; then
    sudo pacman -S --needed - < pkglist-pacman.txt
else
    echo "⚠️  No se encontró pkglist-pacman.txt o está vacío"
fi

echo ""
echo "📦 Instalando paquetes desde AUR..."
if [ -f "pkglist-aur.txt" ] && [ -s "pkglist-aur.txt" ]; then
    if command -v yay &> /dev/null; then
        yay -S --needed - < pkglist-aur.txt
    elif command -v paru &> /dev/null; then
        paru -S --needed - < pkglist-aur.txt
    else
        echo "📦 Instalando yay..."
        sudo pacman -S --needed git base-devel
        git clone https://aur.archlinux.org/yay.git /tmp/yay
        cd /tmp/yay
        makepkg -si --noconfirm
        cd "$DOTFILES_DIR"
        yay -S --needed - < pkglist-aur.txt
    fi
else
    echo "⚠️  No se encontró pkglist-aur.txt o está vacío"
fi

echo ""
echo "📦 Instalando paquetes desde flatpak..."
if [ -f "pkglist-flatpak.txt" ] && [ -s "pkglist-flatpak.txt" ]; then
    if ! command -v flatpak &> /dev/null; then
        sudo pacman -S flatpak
    fi
    while read -r app; do
        [ -n "$app" ] && flatpak install -y "$app"
    done < pkglist-flatpak.txt
else
    echo "⚠️  No se encontró pkglist-flatpak.txt o está vacío"
fi

# ============================================
# 2. INSTALAR STOW
# ============================================

echo ""
echo "🔧 Instalando stow..."
if ! command -v stow &> /dev/null; then
    sudo pacman -S stow
fi

# ============================================
# 3. APLICAR CONFIGURACIONES
# ============================================

echo ""
echo "🔗 Aplicando configuraciones..."
for pkg in hypr waybar nvim zsh ghostty; do
    if [ -d "$DOTFILES_DIR/$pkg" ] && [ -n "$(ls -A "$DOTFILES_DIR/$pkg" 2>/dev/null)" ]; then
        echo "   Stowing $pkg..."
        stow "$pkg" 2>/dev/null
    fi
done

# ============================================
# 4. RECARGAR SERVICIOS
# ============================================

echo ""
echo "🔄 Reiniciando Waybar..."
if command -v omarchy-restart-waybar &> /dev/null; then
    omarchy-restart-waybar
else
    pkill waybar 2>/dev/null; waybar &
fi

# ============================================
# 5. FINAL
# ============================================

echo ""
echo "✅ ¡Sistema completamente restaurado!"
echo ""
echo "📊 Resumen:"
[ -f "pkglist-pacman.txt" ] && echo "   - Pacman: $(wc -l < pkglist-pacman.txt) paquetes"
[ -f "pkglist-aur.txt" ] && echo "   - AUR: $(wc -l < pkglist-aur.txt) paquetes"
[ -f "pkglist-flatpak.txt" ] && echo "   - Flatpak: $(wc -l < pkglist-flatpak.txt) aplicaciones"
echo ""
echo "💡 Para aplicar cambios en Zsh, ejecuta: source ~/.zshrc"
echo "🔁 Se recomienda reiniciar Omarchy":
