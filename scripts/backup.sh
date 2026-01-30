#!/bin/bash
# backup.sh - Собирает все конфигурационные файлы из текущей WSL системы

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_ROOT="$(dirname "$SCRIPT_DIR")"
BASE_CONFIG_DIR="$BACKUP_ROOT/configs"

echo "=== WSL Configuration Backup Script ==="
echo ""

# Проверка существования папки configs и создание timestamped версии если нужно
if [ -d "$BASE_CONFIG_DIR" ]; then
    TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
    CONFIG_DIR="$BACKUP_ROOT/configs_$TIMESTAMP"
    echo "⚠️  Existing backup found at: $BASE_CONFIG_DIR"
    echo "📁 Creating new timestamped backup: $CONFIG_DIR"
else
    CONFIG_DIR="$BASE_CONFIG_DIR"
    echo "📁 Creating initial backup: $CONFIG_DIR"
fi

echo ""

# Создание структуры директорий
mkdir -p "$CONFIG_DIR"/{shell,terminal,editors,git,overleaf,windows}

# Shell конфигурация
echo "[1/7] Backing up shell configuration..."
if [ -f ~/.zshrc ]; then
    cp ~/.zshrc "$CONFIG_DIR/shell/"
    echo "  ✓ .zshrc"
fi

if [ -f ~/.p10k.zsh ]; then
    cp ~/.p10k.zsh "$CONFIG_DIR/shell/"
    echo "  ✓ .p10k.zsh"
fi

if [ -d ~/.config/zsh ]; then
    cp ~/.config/zsh/*.zsh "$CONFIG_DIR/shell/" 2>/dev/null || true
    echo "  ✓ custom zsh configs"
fi

# Terminal конфигурация
echo "[2/7] Backing up terminal configuration..."
if [ -f ~/.config/alacritty/alacritty.toml ]; then
    cp ~/.config/alacritty/alacritty.toml "$CONFIG_DIR/terminal/"
    echo "  ✓ alacritty.toml"
elif [ -f ~/.config/alacritty/alacritty.yml ]; then
    cp ~/.config/alacritty/alacritty.yml "$CONFIG_DIR/terminal/"
    echo "  ✓ alacritty.yml"
fi

if [ -d ~/.config/alacritty/themes ]; then
    mkdir -p "$CONFIG_DIR/terminal/themes"
    cp -r ~/.config/alacritty/themes/* "$CONFIG_DIR/terminal/themes/" 2>/dev/null || true
    echo "  ✓ alacritty themes"
fi

# Editors конфигурация
echo "[3/7] Backing up editor configurations..."
if [ -d ~/.config/nvim ]; then
    mkdir -p "$CONFIG_DIR/editors/nvim"
    cp -r ~/.config/nvim/* "$CONFIG_DIR/editors/nvim/"
    echo "  ✓ Neovim config (~/.config/nvim)"
fi

# Кастомная установка Neovim (если существует)
if [ -d ~/.soft/nvim ]; then
    mkdir -p "$CONFIG_DIR/editors/nvim-soft"
    cp -r ~/.soft/nvim/* "$CONFIG_DIR/editors/nvim-soft/"
    echo "  ✓ Neovim custom installation (~/.soft/nvim)"
fi

if [ -d ~/.config/tmux ]; then
    mkdir -p "$CONFIG_DIR/editors/tmux"
    cp -r ~/.config/tmux/* "$CONFIG_DIR/editors/tmux/"
    echo "  ✓ tmux config (~/.config/tmux/)"
fi

# Git конфигурация
echo "[4/7] Backing up git configuration..."
if [ -f ~/.gitconfig ]; then
    cp ~/.gitconfig "$CONFIG_DIR/git/"
    echo "  ✓ .gitconfig"
fi

if [ -f ~/.gitignore_global ]; then
    cp ~/.gitignore_global "$CONFIG_DIR/git/"
    echo "  ✓ .gitignore_global"
fi

# Overleaf конфигурация (если существует)
echo "[5/7] Backing up Overleaf configuration..."
if [ -d ~/overleaf-deployment ]; then
    # Основной конфиг overleaf.rc
    if [ -f ~/overleaf-deployment/config/overleaf.rc ]; then
        cp ~/overleaf-deployment/config/overleaf.rc "$CONFIG_DIR/overleaf/"
        echo "  ✓ overleaf.rc"
    fi

    # Variables environment файл
    if [ -f ~/overleaf-deployment/config/variables.env ]; then
        cp ~/overleaf-deployment/config/variables.env "$CONFIG_DIR/overleaf/"
        echo "  ✓ variables.env"
    fi

    # Nginx конфигурация
    if [ -f ~/overleaf-deployment/config/nginx/nginx.conf ]; then
        cp ~/overleaf-deployment/config/nginx/nginx.conf "$CONFIG_DIR/overleaf/"
        echo "  ✓ nginx.conf"
    fi

    # Docker Compose override (если есть)
    if [ -f ~/overleaf-deployment/config/docker-compose.override.yml ]; then
        cp ~/overleaf-deployment/config/docker-compose.override.yml "$CONFIG_DIR/overleaf/"
        echo "  ✓ docker-compose.override.yml"
    fi

    # Version файл
    if [ -f ~/overleaf-deployment/config/version ]; then
        cp ~/overleaf-deployment/config/version "$CONFIG_DIR/overleaf/"
        echo "  ✓ version"
    fi

    # Сохранить список установленных TeX Live пакетов
    if command -v tlmgr &> /dev/null; then
        tlmgr list --only-installed > "$CONFIG_DIR/overleaf/texlive-packages.txt" 2>/dev/null || true
        echo "  ✓ TeX Live packages list"
    fi
else
    echo "  ⓘ Overleaf deployment not found, skipping"
fi

# Языковые окружения - сохранить версии и пути
echo "[6/7] Saving language environment info..."
ENV_INFO="$CONFIG_DIR/language-versions.txt"
echo "Language Versions and Paths" > "$ENV_INFO"
echo "===========================" >> "$ENV_INFO"
echo "" >> "$ENV_INFO"

if command -v python3 &> /dev/null; then
    echo "Python: $(python3 --version)" >> "$ENV_INFO"
    echo "Path: $(which python3)" >> "$ENV_INFO"
    echo "" >> "$ENV_INFO"
fi

if command -v go &> /dev/null; then
    echo "Go: $(go version)" >> "$ENV_INFO"
    echo "Path: $(which go)" >> "$ENV_INFO"
    echo "" >> "$ENV_INFO"
fi

if command -v rustc &> /dev/null; then
    echo "Rust: $(rustc --version)" >> "$ENV_INFO"
    echo "Path: $(which rustc)" >> "$ENV_INFO"
    echo "" >> "$ENV_INFO"
fi

if command -v node &> /dev/null; then
    echo "Node.js: $(node --version)" >> "$ENV_INFO"
    echo "Path: $(which node)" >> "$ENV_INFO"
    echo "npm: $(npm --version)" >> "$ENV_INFO"
    echo "" >> "$ENV_INFO"
fi

echo "  ✓ language-versions.txt"

# Дополнительные утилиты
echo "[7/7] Backing up additional configs..."

if [ -f ~/.fzf.zsh ]; then
    cp ~/.fzf.zsh "$CONFIG_DIR/shell/"
    echo "  ✓ .fzf.zsh"
fi

if [ -f ~/.bashrc ]; then
    cp ~/.bashrc "$CONFIG_DIR/shell/.bashrc.backup"
    echo "  ✓ .bashrc (backup)"
fi

# Создать README в configs/
cat > "$CONFIG_DIR/README.md" << 'EOF'
# Backed Up Configuration Files

This directory contains configuration files backed up from a WSL Ubuntu system.

## Contents

- **shell/** - zsh, Oh-My-Zsh, Powerlevel10k configs
- **terminal/** - Alacritty terminal emulator config
- **editors/** - Neovim and tmux configurations
- **git/** - Git configuration
- **overleaf/** - Overleaf and nginx configs (if applicable)
- **windows/** - Windows-specific configs (PowerToys, registry)

## Restoration

Use `../scripts/restore.sh` to apply these configurations to a fresh WSL installation.

## Privacy Note

This backup does NOT include:
- SSH keys (~/.ssh/)
- GPG keys
- Environment variables with secrets
- Docker credentials

Copy these manually if needed.
EOF

echo ""
echo "=== Backup Complete ==="
echo "Configuration files saved to: $CONFIG_DIR"
echo ""
echo "Next steps:"
echo "  1. Review the backed up files"
echo "  2. Run ./scripts/collect-info.sh to inventory installed packages"
echo "  3. Manually copy SSH keys if needed"
echo "  4. Commit changes to version control (check .gitignore first!)"
