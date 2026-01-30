#!/bin/bash
# install-languages.sh - Устанавливает языковые окружения (Python, Go, Rust, Node.js)

set -e

echo "=== Language Environments Installation Script ==="
echo ""

# Функция для проверки успешной установки
check_installed() {
    if command -v "$1" &> /dev/null; then
        echo "  ✓ $1 installed: $($1 --version 2>&1 | head -n1)"
        return 0
    else
        echo "  ✗ $1 not found"
        return 1
    fi
}

# Python 3.13
echo "[1/4] Installing Python 3.13..."
if command -v python3.13 &> /dev/null; then
    echo "  ⓘ Python 3.13 already installed"
    python3.13 --version
else
    echo "  Installing dependencies..."
    sudo apt update
    sudo apt install -y \
        build-essential \
        libssl-dev \
        zlib1g-dev \
        libbz2-dev \
        libreadline-dev \
        libsqlite3-dev \
        wget \
        curl \
        llvm \
        libncursesw5-dev \
        xz-utils \
        tk-dev \
        libxml2-dev \
        libxmlsec1-dev \
        libffi-dev \
        liblzma-dev

    echo "  Downloading Python 3.13..."
    cd /tmp
    wget https://www.python.org/ftp/python/3.13.1/Python-3.13.1.tgz
    tar -xzf Python-3.13.1.tgz
    cd Python-3.13.1

    echo "  Configuring and compiling (this may take several minutes)..."
    ./configure --enable-optimizations --prefix=$HOME/.python3.13
    make -j$(nproc)
    make install

    # Добавить в PATH
    if ! grep -q ".python3.13/bin" ~/.zshrc 2>/dev/null; then
        echo 'export PATH="$HOME/.python3.13/bin:$PATH"' >> ~/.zshrc
    fi

    export PATH="$HOME/.python3.13/bin:$PATH"

    echo "  Installing pip packages..."
    pip3.13 install --upgrade pip setuptools wheel

    # Очистка
    cd ~
    rm -rf /tmp/Python-3.13.1*

    check_installed python3.13
fi

# Go
echo "[2/4] Installing Go..."
if command -v go &> /dev/null; then
    echo "  ⓘ Go already installed"
    go version
else
    GO_VERSION="1.22.0"
    echo "  Downloading Go ${GO_VERSION}..."
    cd /tmp
    wget https://go.dev/dl/go${GO_VERSION}.linux-amd64.tar.gz

    echo "  Installing to /usr/local/go..."
    sudo rm -rf /usr/local/go
    sudo tar -C /usr/local -xzf go${GO_VERSION}.linux-amd64.tar.gz

    # Добавить в PATH
    if ! grep -q "/usr/local/go/bin" ~/.zshrc 2>/dev/null; then
        echo 'export PATH="/usr/local/go/bin:$PATH"' >> ~/.zshrc
        echo 'export GOPATH="$HOME/go"' >> ~/.zshrc
        echo 'export PATH="$GOPATH/bin:$PATH"' >> ~/.zshrc
    fi

    export PATH="/usr/local/go/bin:$PATH"
    export GOPATH="$HOME/go"

    # Очистка
    rm -f /tmp/go${GO_VERSION}.linux-amd64.tar.gz

    check_installed go
fi

# Rust
echo "[3/4] Installing Rust..."
if command -v rustc &> /dev/null; then
    echo "  ⓘ Rust already installed"
    rustc --version
else
    echo "  Installing rustup..."
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y

    # Загрузить cargo env
    source "$HOME/.cargo/env"

    # Добавить в zshrc если еще не добавлено
    if ! grep -q ".cargo/env" ~/.zshrc 2>/dev/null; then
        echo 'source "$HOME/.cargo/env"' >> ~/.zshrc
    fi

    check_installed rustc
    check_installed cargo
fi

# Node.js через nvm
echo "[4/4] Installing Node.js via nvm..."
if [ -d "$HOME/.nvm" ]; then
    echo "  ⓘ nvm already installed"
    export NVM_DIR="$HOME/.nvm"
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
    nvm --version
else
    echo "  Installing nvm..."
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash

    # Загрузить nvm
    export NVM_DIR="$HOME/.nvm"
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

    # Добавить в zshrc если еще не добавлено
    if ! grep -q "NVM_DIR" ~/.zshrc 2>/dev/null; then
        cat >> ~/.zshrc << 'EOF'

# NVM
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
EOF
    fi
fi

# Установка LTS версии Node.js
echo "  Installing Node.js LTS..."
nvm install --lts
nvm use --lts
nvm alias default 'lts/*'

check_installed node
check_installed npm

echo ""
echo "=== Installing LSP Servers ==="
echo ""

# Python LSP
echo "Installing pyright (Python LSP)..."
npm install -g pyright
check_installed pyright

# TypeScript/JavaScript LSP
echo "Installing typescript-language-server..."
npm install -g typescript typescript-language-server
check_installed typescript-language-server

# Go LSP
echo "Installing gopls (Go LSP)..."
go install golang.org/x/tools/gopls@latest
export PATH="$GOPATH/bin:$PATH"
check_installed gopls

# Rust LSP (rust-analyzer устанавливается через rustup)
echo "Installing rust-analyzer..."
rustup component add rust-analyzer
echo "  ✓ rust-analyzer component added"

# Lua LSP (для Neovim конфигурации)
echo "Installing lua-language-server..."
if ! command -v lua-language-server &> /dev/null; then
    cd /tmp
    git clone https://github.com/LuaLS/lua-language-server
    cd lua-language-server
    ./make.sh
    sudo cp -r bin/lua-language-server /usr/local/bin/
    cd ~
    rm -rf /tmp/lua-language-server
    check_installed lua-language-server
else
    echo "  ⓘ lua-language-server already installed"
fi

echo ""
echo "=== Language Installation Complete ==="
echo ""
echo "Installed languages:"
check_installed python3.13 || true
check_installed go || true
check_installed rustc || true
check_installed node || true
echo ""
echo "Installed LSP servers:"
check_installed pyright || true
check_installed typescript-language-server || true
check_installed gopls || true
echo "  • rust-analyzer (via rustup component)"
check_installed lua-language-server || true
echo ""
echo "Next steps:"
echo "  1. Restart your shell or run: exec zsh"
echo "  2. Verify installations by running language commands"
echo "  3. Open Neovim and check LSP status with :LspInfo"
