#!/bin/bash
# restore.sh - Восстанавливает конфигурационные файлы в домашнюю директорию

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_ROOT="$(dirname "$SCRIPT_DIR")"
CONFIG_DIR="$BACKUP_ROOT/configs"

echo "=== WSL Configuration Restore Script ==="
echo "Source directory: $CONFIG_DIR"
echo ""

if [ ! -d "$CONFIG_DIR" ]; then
    echo "Error: Configuration directory not found: $CONFIG_DIR"
    exit 1
fi

# Функция для создания резервной копии существующего файла
backup_existing() {
    local file="$1"
    if [ -e "$file" ]; then
        local backup="${file}.backup-$(date +%Y%m%d-%H%M%S)"
        mv "$file" "$backup"
        echo "  ⓘ Existing file backed up: $backup"
    fi
}

# Shell конфигурация
echo "[1/6] Restoring shell configuration..."
if [ -f "$CONFIG_DIR/shell/.zshrc" ]; then
    backup_existing ~/.zshrc
    cp "$CONFIG_DIR/shell/.zshrc" ~/.zshrc
    echo "  ✓ .zshrc"
fi

if [ -f "$CONFIG_DIR/shell/.p10k.zsh" ]; then
    backup_existing ~/.p10k.zsh
    cp "$CONFIG_DIR/shell/.p10k.zsh" ~/.p10k.zsh
    echo "  ✓ .p10k.zsh"
fi

if [ -d "$CONFIG_DIR/shell" ] && [ -n "$(ls -A "$CONFIG_DIR/shell/"*.zsh 2>/dev/null)" ]; then
    mkdir -p ~/.config/zsh
    cp "$CONFIG_DIR/shell/"*.zsh ~/.config/zsh/ 2>/dev/null || true
    echo "  ✓ custom zsh configs"
fi

# Terminal конфигурация
echo "[2/6] Restoring terminal configuration..."
mkdir -p ~/.config/alacritty

if [ -f "$CONFIG_DIR/terminal/alacritty.toml" ]; then
    backup_existing ~/.config/alacritty/alacritty.toml
    cp "$CONFIG_DIR/terminal/alacritty.toml" ~/.config/alacritty/
    echo "  ✓ alacritty.toml"
elif [ -f "$CONFIG_DIR/terminal/alacritty.yml" ]; then
    backup_existing ~/.config/alacritty/alacritty.yml
    cp "$CONFIG_DIR/terminal/alacritty.yml" ~/.config/alacritty/
    echo "  ✓ alacritty.yml"
fi

if [ -d "$CONFIG_DIR/terminal/themes" ]; then
    mkdir -p ~/.config/alacritty/themes
    cp -r "$CONFIG_DIR/terminal/themes"/* ~/.config/alacritty/themes/
    echo "  ✓ alacritty themes"
fi

# Editors конфигурация
echo "[3/6] Restoring editor configurations..."
if [ -d "$CONFIG_DIR/editors/nvim" ]; then
    if [ -d ~/.config/nvim ]; then
        backup_existing ~/.config/nvim
    fi
    mkdir -p ~/.config/nvim
    cp -r "$CONFIG_DIR/editors/nvim"/* ~/.config/nvim/
    echo "  ✓ Neovim config"
    echo "  ⓘ Run ':PackerSync' in Neovim to install plugins"
fi

if [ -d "$CONFIG_DIR/editors/tmux" ]; then
    mkdir -p ~/.config/tmux
    cp -r "$CONFIG_DIR/editors/tmux"/* ~/.config/tmux/
    echo "  ✓ tmux config (to .config/tmux)"
fi

if [ -f "$CONFIG_DIR/editors/.tmux.conf" ]; then
    backup_existing ~/.tmux.conf
    cp "$CONFIG_DIR/editors/.tmux.conf" ~/.tmux.conf
    echo "  ✓ .tmux.conf"
fi

# Git конфигурация
echo "[4/6] Restoring git configuration..."
if [ -f "$CONFIG_DIR/git/.gitconfig" ]; then
    backup_existing ~/.gitconfig
    cp "$CONFIG_DIR/git/.gitconfig" ~/.gitconfig
    echo "  ✓ .gitconfig"
fi

if [ -f "$CONFIG_DIR/git/.gitignore_global" ]; then
    backup_existing ~/.gitignore_global
    cp "$CONFIG_DIR/git/.gitignore_global" ~/.gitignore_global
    echo "  ✓ .gitignore_global"
fi

# Overleaf конфигурация (требует ручной настройки)
echo "[5/6] Checking Overleaf configuration..."
if [ -d "$CONFIG_DIR/overleaf" ] && [ -n "$(ls -A "$CONFIG_DIR/overleaf" 2>/dev/null)" ]; then
    echo "  ⓘ Overleaf configs found but not restored automatically"
    echo "  ⓘ Run ./scripts/install-overleaf.sh to set up Overleaf"
else
    echo "  ⓘ No Overleaf configs to restore"
fi

# Дополнительные конфиги
echo "[6/6] Restoring additional configs..."
if [ -f "$CONFIG_DIR/shell/.fzf.zsh" ]; then
    backup_existing ~/.fzf.zsh
    cp "$CONFIG_DIR/shell/.fzf.zsh" ~/.fzf.zsh
    echo "  ✓ .fzf.zsh"
fi

echo ""
echo "=== Restore Complete ==="
echo ""
echo "Post-restoration steps:"
echo "  1. Restart your shell or run: exec zsh"
echo "  2. Open Neovim and run :PackerSync to install plugins"
echo "  3. Install LSP servers if needed (see docs/INSTALL.md)"
echo "  4. Copy SSH keys manually if needed"
echo "  5. Review language-versions.txt in configs/ for installed versions"
echo ""
echo "To complete setup, you may need to:"
echo "  - Configure git user.name and user.email"
echo "  - Import GPG keys"
echo "  - Set up Tailscale (./scripts/setup-tailscale.sh)"
