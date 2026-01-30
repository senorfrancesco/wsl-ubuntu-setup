#!/bin/bash
# install-packages.sh - Устанавливает все необходимые пакеты для WSL окружения

set -e

echo "=== WSL Package Installation Script ==="
echo "This will install base packages, development tools, and Oh-My-Zsh"
echo ""

# Проверка прав sudo
if ! sudo -v; then
    echo "Error: This script requires sudo privileges"
    exit 1
fi

# Обновление списка пакетов
echo "[1/5] Updating package lists..."
sudo apt update

# Установка базовых утилит и инструментов разработки
echo "[2/5] Installing base packages and development tools..."
sudo apt install -y \
    zsh \
    git \
    curl \
    wget \
    gpg \
    pass \
    zip \
    unzip \
    tmux \
    gcc \
    g++ \
    make \
    bsdmainutils \
    htop \
    fzf \
    bat \
    ripgrep \
    fd-find \
    tree \
    jq \
    build-essential \
    libssl-dev \
    zlib1g-dev \
    libbz2-dev \
    libreadline-dev \
    libsqlite3-dev \
    llvm \
    libncursesw5-dev \
    xz-utils \
    tk-dev \
    libxml2-dev \
    libxmlsec1-dev \
    libffi-dev \
    liblzma-dev \
    ca-certificates \
    gnupg \
    lsb-release

echo "  ✓ Base packages installed"

# Создание символических ссылок для утилит с нестандартными именами
echo "[3/5] Creating symbolic links for utilities..."
sudo ln -sf $(which batcat) /usr/local/bin/bat 2>/dev/null || true
sudo ln -sf $(which fdfind) /usr/local/bin/fd 2>/dev/null || true
echo "  ✓ Symlinks created (bat, fd)"

# Установка Oh-My-Zsh
echo "[4/5] Installing Oh-My-Zsh..."
if [ ! -d ~/.oh-my-zsh ]; then
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
    echo "  ✓ Oh-My-Zsh installed"
else
    echo "  ⓘ Oh-My-Zsh already installed, skipping"
fi

# Установка Powerlevel10k темы
echo "[5/5] Installing Powerlevel10k theme..."
if [ ! -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k" ]; then
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git \
        ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k
    echo "  ✓ Powerlevel10k installed"
else
    echo "  ⓘ Powerlevel10k already installed, skipping"
fi

# Установка популярных плагинов Oh-My-Zsh
echo "[5/5] Installing Oh-My-Zsh plugins..."

# zsh-autosuggestions
if [ ! -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions" ]; then
    git clone https://github.com/zsh-users/zsh-autosuggestions \
        ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions
    echo "  ✓ zsh-autosuggestions installed"
fi

# zsh-syntax-highlighting
if [ ! -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting" ]; then
    git clone https://github.com/zsh-users/zsh-syntax-highlighting.git \
        ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting
    echo "  ✓ zsh-syntax-highlighting installed"
fi

# Изменение оболочки по умолчанию на zsh
echo ""
echo "Changing default shell to zsh..."
if [ "$SHELL" != "$(which zsh)" ]; then
    chsh -s $(which zsh)
    echo "  ✓ Default shell changed to zsh"
    echo "  ⓘ You need to log out and log back in for this to take effect"
else
    echo "  ⓘ zsh is already the default shell"
fi

echo ""
echo "=== Package Installation Complete ==="
echo ""
echo "Installed:"
echo "  • zsh with Oh-My-Zsh and Powerlevel10k"
echo "  • Development tools (gcc, make, build-essential)"
echo "  • Modern CLI utilities (bat, ripgrep, fd, fzf)"
echo "  • tmux, git, curl, wget"
echo ""
echo "Next steps:"
echo "  1. Run ./scripts/install-languages.sh to install language environments"
echo "  2. Run ./scripts/restore.sh to apply your configuration files"
echo "  3. Restart your terminal or run: exec zsh"
