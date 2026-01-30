#!/bin/bash
#═══════════════════════════════════════════════════════════════════════════════
# WSL Ubuntu Setup - Автоматическая Установка Окружения Разработчика
#═══════════════════════════════════════════════════════════════════════════════
#
# Автоматизирует полную настройку WSL Ubuntu окружения:
# - Базовые пакеты и утилиты (zsh, tmux, git, fzf, ripgrep)
# - Языковые окружения (Python 3.13, Go, Rust, Node.js)
# - LSP серверы (pyright, gopls, rust-analyzer, typescript-language-server)
# - Конфигурационные файлы (nvim, tmux, zsh, alacritty)
# - Опциональные компоненты (Docker, PostgreSQL, win32yank)
#
# Использование:
#   ./setup.sh              # Интерактивный режим с меню
#   ./setup.sh --auto       # Автоматическая установка всех компонентов
#   ./setup.sh --minimal    # Только базовые пакеты и конфиги
#
#═══════════════════════════════════════════════════════════════════════════════

set -euo pipefail

#═══════════════════════════════════════════════════════════════════════════════
# Константы и Настройки
#═══════════════════════════════════════════════════════════════════════════════

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_ROOT="$SCRIPT_DIR"
LOG_FILE="/tmp/wsl-setup-$(date +%Y%m%d-%H%M%S).log"
START_TIME=$(date +%s)

# Цвета для вывода
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
NC='\033[0m' # No Color

# Символы для статусов
CHECK="${GREEN}✓${NC}"
CROSS="${RED}✗${NC}"
INFO="${BLUE}ⓘ${NC}"
WARN="${YELLOW}⚠${NC}"
ARROW="${CYAN}→${NC}"

# Версии компонентов
PYTHON_VERSION="3.13.1"
GO_VERSION="1.22.0"
NVM_VERSION="0.39.7"

#═══════════════════════════════════════════════════════════════════════════════
# Утилиты и Вспомогательные Функции
#═══════════════════════════════════════════════════════════════════════════════

# Логирование
log() {
    echo -e "$@" | tee -a "$LOG_FILE"
}

log_step() {
    log "\n${BLUE}═══${NC} $1 ${BLUE}═══${NC}"
}

log_substep() {
    log "${CYAN}───${NC} $1"
}

log_success() {
    log "  ${CHECK} $1"
}

log_error() {
    log "  ${CROSS} $1"
}

log_info() {
    log "  ${INFO} $1"
}

log_warn() {
    log "  ${WARN} $1"
}

# Показать прогресс-бар
show_progress() {
    local current=$1
    local total=$2
    local width=50
    local percentage=$((current * 100 / total))
    local completed=$((width * current / total))
    local remaining=$((width - completed))

    printf "\r${CYAN}Progress:${NC} ["
    printf "%${completed}s" | tr ' ' '█'
    printf "%${remaining}s" | tr ' ' '░'
    printf "] ${WHITE}%3d%%${NC} " "$percentage"
}

# Проверка команды
command_exists() {
    command -v "$1" &> /dev/null
}

# Проверка прав sudo
check_sudo() {
    if ! sudo -v; then
        log_error "This script requires sudo privileges"
        exit 1
    fi
}

# Найти директорию с конфигами (обрабатывает timestamped директории)
find_config_dir() {
    if [ -d "$BACKUP_ROOT/configs" ]; then
        echo "$BACKUP_ROOT/configs"
    else
        # Ищем configs_YYYYMMDD_HHMMSS директорию
        local config_dir=$(find "$BACKUP_ROOT" -maxdepth 1 -type d -name "configs_*" | sort -r | head -n1)
        if [ -n "$config_dir" ]; then
            echo "$config_dir"
        else
            log_error "Configuration directory not found"
            exit 1
        fi
    fi
}

CONFIG_DIR=$(find_config_dir)

#═══════════════════════════════════════════════════════════════════════════════
# Проверка Системных Требований
#═══════════════════════════════════════════════════════════════════════════════

check_system_requirements() {
    log_step "Checking System Requirements"

    local errors=0

    # Проверка WSL
    if ! grep -qi microsoft /proc/version; then
        log_error "Not running in WSL environment"
        ((errors++))
    else
        log_success "WSL environment detected"
    fi

    # Проверка Ubuntu
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        log_info "OS: $NAME $VERSION"
        if [[ ! "$NAME" =~ "Ubuntu" ]] && [[ ! "$NAME" =~ "Debian" ]]; then
            log_warn "Not running Ubuntu/Debian (found: $NAME)"
        fi
    fi

    # Проверка интернет-соединения
    if ping -c 1 8.8.8.8 &> /dev/null; then
        log_success "Internet connection available"
    else
        log_error "No internet connection"
        ((errors++))
    fi

    # Проверка свободного места (минимум 5GB)
    local free_space=$(df -BG / | tail -1 | awk '{print $4}' | sed 's/G//')
    if [ "$free_space" -lt 5 ]; then
        log_warn "Low disk space: ${free_space}GB (recommended: 10GB+)"
    else
        log_success "Disk space: ${free_space}GB available"
    fi

    # Проверка памяти (минимум 2GB)
    local total_mem=$(free -g | awk '/^Mem:/{print $2}')
    if [ "$total_mem" -lt 2 ]; then
        log_warn "Low memory: ${total_mem}GB (recommended: 4GB+)"
    else
        log_success "Memory: ${total_mem}GB available"
    fi

    if [ $errors -gt 0 ]; then
        log_error "System requirements check failed with $errors error(s)"
        exit 1
    fi

    log_success "All system requirements met"
}

#═══════════════════════════════════════════════════════════════════════════════
# Интерактивное Меню Выбора Компонентов
#═══════════════════════════════════════════════════════════════════════════════

show_menu() {
    clear
    cat << 'EOF'
╔══════════════════════════════════════════════════════════════════════════════╗
║                                                                              ║
║        WSL Ubuntu Setup - Автоматическая Установка Окружения                ║
║                                                                              ║
╚══════════════════════════════════════════════════════════════════════════════╝
EOF
    echo ""
    log_info "Configuration directory: ${CYAN}$CONFIG_DIR${NC}"
    log_info "Installation log: ${CYAN}$LOG_FILE${NC}"
    echo ""
    echo -e "${WHITE}Выберите компоненты для установки:${NC}"
    echo ""
    echo -e "  ${GREEN}[1]${NC} Базовые пакеты (zsh, tmux, git, fzf, ripgrep, bat)"
    echo -e "  ${GREEN}[2]${NC} Языковые окружения (Python 3.13, Go, Rust, Node.js)"
    echo -e "  ${GREEN}[3]${NC} LSP серверы (pyright, gopls, rust-analyzer, typescript-ls)"
    echo -e "  ${GREEN}[4]${NC} Конфигурационные файлы (nvim, tmux, zsh, alacritty)"
    echo -e "  ${YELLOW}[5]${NC} Docker + Docker Compose"
    echo -e "  ${YELLOW}[6]${NC} PostgreSQL 17"
    echo -e "  ${YELLOW}[7]${NC} win32yank (буфер обмена Windows↔WSL)"
    echo -e "  ${YELLOW}[8]${NC} Neovim плагины (Packer)"
    echo ""
    echo -e "${WHITE}Быстрый выбор:${NC}"
    echo -e "  ${CYAN}[A]${NC} Установить ВСЁ (полная установка)"
    echo -e "  ${CYAN}[M]${NC} Минимальная установка (только 1,4)"
    echo -e "  ${CYAN}[D]${NC} Установка для разработчика (1,2,3,4,8)"
    echo ""
    echo -e "  ${RED}[Q]${NC} Выход"
    echo ""
}

get_user_selection() {
    local install_base=0
    local install_languages=0
    local install_lsp=0
    local install_configs=0
    local install_docker=0
    local install_postgres=0
    local install_win32yank=0
    local install_nvim_plugins=0

    # Режим --auto: установить всё
    if [ "${AUTO_MODE:-0}" = "1" ]; then
        install_base=1
        install_languages=1
        install_lsp=1
        install_configs=1
        install_docker=1
        install_postgres=1
        install_win32yank=1
        install_nvim_plugins=1
    # Режим --minimal: только базовое
    elif [ "${MINIMAL_MODE:-0}" = "1" ]; then
        install_base=1
        install_configs=1
    else
        # Интерактивный режим
        show_menu

        while true; do
            read -p "$(echo -e ${WHITE}Your choice:${NC} )" choice
            case $choice in
                1) install_base=1; log_info "Selected: Base packages" ;;
                2) install_languages=1; log_info "Selected: Language environments" ;;
                3) install_lsp=1; log_info "Selected: LSP servers" ;;
                4) install_configs=1; log_info "Selected: Configuration files" ;;
                5) install_docker=1; log_info "Selected: Docker" ;;
                6) install_postgres=1; log_info "Selected: PostgreSQL" ;;
                7) install_win32yank=1; log_info "Selected: win32yank" ;;
                8) install_nvim_plugins=1; log_info "Selected: Neovim plugins" ;;
                A|a)
                    install_base=1
                    install_languages=1
                    install_lsp=1
                    install_configs=1
                    install_docker=1
                    install_postgres=1
                    install_win32yank=1
                    install_nvim_plugins=1
                    log_success "Selected: Full installation"
                    break
                    ;;
                M|m)
                    install_base=1
                    install_configs=1
                    log_success "Selected: Minimal installation"
                    break
                    ;;
                D|d)
                    install_base=1
                    install_languages=1
                    install_lsp=1
                    install_configs=1
                    install_nvim_plugins=1
                    log_success "Selected: Developer installation"
                    break
                    ;;
                Q|q)
                    log_info "Installation cancelled by user"
                    exit 0
                    ;;
                "")
                    break
                    ;;
                *)
                    log_error "Invalid choice: $choice"
                    ;;
            esac
        done

        echo ""
        read -p "$(echo -e ${WHITE}Proceed with installation? [y/N]:${NC} )" confirm
        if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
            log_info "Installation cancelled by user"
            exit 0
        fi
    fi

    # Экспорт выбора в глобальные переменные
    INSTALL_BASE=$install_base
    INSTALL_LANGUAGES=$install_languages
    INSTALL_LSP=$install_lsp
    INSTALL_CONFIGS=$install_configs
    INSTALL_DOCKER=$install_docker
    INSTALL_POSTGRES=$install_postgres
    INSTALL_WIN32YANK=$install_win32yank
    INSTALL_NVIM_PLUGINS=$install_nvim_plugins
}

#═══════════════════════════════════════════════════════════════════════════════
# Модуль 1: Установка Базовых Пакетов
#═══════════════════════════════════════════════════════════════════════════════

install_base_packages() {
    log_step "Installing Base Packages"

    # Обновление списка пакетов
    log_substep "Updating package lists"
    sudo apt update | tee -a "$LOG_FILE"
    log_success "Package lists updated"

    # Установка базовых пакетов
    log_substep "Installing base packages and development tools"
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
        lsb-release 2>&1 | tee -a "$LOG_FILE"

    log_success "Base packages installed"

    # Создание символических ссылок
    log_substep "Creating symbolic links"
    sudo ln -sf $(which batcat) /usr/local/bin/bat 2>/dev/null || true
    sudo ln -sf $(which fdfind) /usr/local/bin/fd 2>/dev/null || true
    log_success "Symlinks created (bat, fd)"

    # Установка Oh-My-Zsh
    log_substep "Installing Oh-My-Zsh"
    if [ ! -d ~/.oh-my-zsh ]; then
        sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
        log_success "Oh-My-Zsh installed"
    else
        log_info "Oh-My-Zsh already installed, skipping"
    fi

    # Установка Powerlevel10k
    log_substep "Installing Powerlevel10k theme"
    if [ ! -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k" ]; then
        git clone --depth=1 https://github.com/romkatv/powerlevel10k.git \
            ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k
        log_success "Powerlevel10k installed"
    else
        log_info "Powerlevel10k already installed, skipping"
    fi

    # Установка плагинов Oh-My-Zsh
    log_substep "Installing Oh-My-Zsh plugins"

    if [ ! -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions" ]; then
        git clone https://github.com/zsh-users/zsh-autosuggestions \
            ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions
        log_success "zsh-autosuggestions installed"
    fi

    if [ ! -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting" ]; then
        git clone https://github.com/zsh-users/zsh-syntax-highlighting.git \
            ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting
        log_success "zsh-syntax-highlighting installed"
    fi

    # Смена оболочки по умолчанию
    log_substep "Setting zsh as default shell"
    if [ "$SHELL" != "$(which zsh)" ]; then
        chsh -s $(which zsh)
        log_success "Default shell changed to zsh"
        log_warn "You need to log out and log back in for shell change to take effect"
    else
        log_info "zsh is already the default shell"
    fi

    log_success "Base packages installation complete"
}

#═══════════════════════════════════════════════════════════════════════════════
# Модуль 2: Установка Языковых Окружений
#═══════════════════════════════════════════════════════════════════════════════

install_language_environments() {
    log_step "Installing Language Environments"

    # Python 3.13
    log_substep "Installing Python $PYTHON_VERSION"
    if command_exists python3.13; then
        log_info "Python 3.13 already installed: $(python3.13 --version)"
    else
        log_info "This may take 20-30 minutes..."

        cd /tmp
        wget "https://www.python.org/ftp/python/$PYTHON_VERSION/Python-$PYTHON_VERSION.tgz" 2>&1 | tee -a "$LOG_FILE"
        tar -xzf "Python-$PYTHON_VERSION.tgz"
        cd "Python-$PYTHON_VERSION"

        ./configure --enable-optimizations --prefix=$HOME/.python3.13 2>&1 | tee -a "$LOG_FILE"
        make -j$(nproc) 2>&1 | tee -a "$LOG_FILE"
        make install 2>&1 | tee -a "$LOG_FILE"

        # Добавить в PATH
        if ! grep -q ".python3.13/bin" ~/.zshrc 2>/dev/null; then
            echo 'export PATH="$HOME/.python3.13/bin:$PATH"' >> ~/.zshrc
        fi

        export PATH="$HOME/.python3.13/bin:$PATH"

        # Обновить pip
        $HOME/.python3.13/bin/pip3.13 install --upgrade pip setuptools wheel 2>&1 | tee -a "$LOG_FILE"

        # Очистка
        cd ~
        rm -rf /tmp/Python-$PYTHON_VERSION*

        log_success "Python 3.13 installed: $(python3.13 --version)"
    fi

    # Go
    log_substep "Installing Go $GO_VERSION"
    if command_exists go; then
        log_info "Go already installed: $(go version)"
    else
        cd /tmp
        wget "https://go.dev/dl/go${GO_VERSION}.linux-amd64.tar.gz" 2>&1 | tee -a "$LOG_FILE"

        sudo rm -rf /usr/local/go
        sudo tar -C /usr/local -xzf "go${GO_VERSION}.linux-amd64.tar.gz"

        # Добавить в PATH
        if ! grep -q "/usr/local/go/bin" ~/.zshrc 2>/dev/null; then
            echo 'export PATH="/usr/local/go/bin:$PATH"' >> ~/.zshrc
            echo 'export GOPATH="$HOME/go"' >> ~/.zshrc
            echo 'export PATH="$GOPATH/bin:$PATH"' >> ~/.zshrc
        fi

        export PATH="/usr/local/go/bin:$PATH"
        export GOPATH="$HOME/go"

        rm -f "/tmp/go${GO_VERSION}.linux-amd64.tar.gz"

        log_success "Go installed: $(go version)"
    fi

    # Rust
    log_substep "Installing Rust"
    if command_exists rustc; then
        log_info "Rust already installed: $(rustc --version)"
    else
        curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y 2>&1 | tee -a "$LOG_FILE"

        source "$HOME/.cargo/env"

        if ! grep -q ".cargo/env" ~/.zshrc 2>/dev/null; then
            echo 'source "$HOME/.cargo/env"' >> ~/.zshrc
        fi

        log_success "Rust installed: $(rustc --version)"
    fi

    # Node.js через NVM
    log_substep "Installing Node.js via NVM"
    if [ -d "$HOME/.nvm" ]; then
        log_info "NVM already installed"
        export NVM_DIR="$HOME/.nvm"
        [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
    else
        curl -o- "https://raw.githubusercontent.com/nvm-sh/nvm/v${NVM_VERSION}/install.sh" | bash 2>&1 | tee -a "$LOG_FILE"

        export NVM_DIR="$HOME/.nvm"
        [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

        if ! grep -q "NVM_DIR" ~/.zshrc 2>/dev/null; then
            cat >> ~/.zshrc << 'EOF'

# NVM
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
EOF
        fi
    fi

    # Установка Node.js LTS
    nvm install --lts 2>&1 | tee -a "$LOG_FILE"
    nvm use --lts
    nvm alias default 'lts/*'

    log_success "Node.js installed: $(node --version)"
    log_success "npm installed: $(npm --version)"

    log_success "Language environments installation complete"
}

#═══════════════════════════════════════════════════════════════════════════════
# Модуль 3: Установка LSP Серверов
#═══════════════════════════════════════════════════════════════════════════════

install_lsp_servers() {
    log_step "Installing LSP Servers"

    # Убедиться, что NVM загружен
    export NVM_DIR="$HOME/.nvm"
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

    # Убедиться, что PATH правильный
    export PATH="$HOME/.python3.13/bin:/usr/local/go/bin:$HOME/go/bin:$HOME/.cargo/bin:$PATH"

    # Python LSP
    log_substep "Installing pyright (Python LSP)"
    npm install -g pyright 2>&1 | tee -a "$LOG_FILE"
    log_success "pyright installed: $(pyright --version 2>&1 | head -n1)"

    # TypeScript/JavaScript LSP
    log_substep "Installing typescript-language-server"
    npm install -g typescript typescript-language-server 2>&1 | tee -a "$LOG_FILE"
    log_success "typescript-language-server installed"

    # Go LSP
    log_substep "Installing gopls (Go LSP)"
    go install golang.org/x/tools/gopls@latest 2>&1 | tee -a "$LOG_FILE"
    log_success "gopls installed: $(gopls version 2>&1 | head -n1)"

    # Rust LSP
    log_substep "Installing rust-analyzer"
    source "$HOME/.cargo/env"
    rustup component add rust-analyzer 2>&1 | tee -a "$LOG_FILE"
    log_success "rust-analyzer component added"

    log_success "LSP servers installation complete"
}

#═══════════════════════════════════════════════════════════════════════════════
# Модуль 4: Восстановление Конфигурационных Файлов
#═══════════════════════════════════════════════════════════════════════════════

backup_existing_file() {
    local file="$1"
    if [ -e "$file" ]; then
        local backup="${file}.backup-$(date +%Y%m%d-%H%M%S)"
        mv "$file" "$backup"
        log_info "Existing file backed up: $backup"
    fi
}

restore_configurations() {
    log_step "Restoring Configuration Files"

    log_info "Using config directory: $CONFIG_DIR"

    # Shell конфигурация
    log_substep "Restoring shell configuration"
    if [ -f "$CONFIG_DIR/shell/.zshrc" ]; then
        backup_existing_file ~/.zshrc
        cp "$CONFIG_DIR/shell/.zshrc" ~/.zshrc
        log_success ".zshrc restored"
    fi

    if [ -f "$CONFIG_DIR/shell/.p10k.zsh" ]; then
        backup_existing_file ~/.p10k.zsh
        cp "$CONFIG_DIR/shell/.p10k.zsh" ~/.p10k.zsh
        log_success ".p10k.zsh restored"
    fi

    if [ -d "$CONFIG_DIR/shell" ]; then
        mkdir -p ~/.config/zsh
        cp "$CONFIG_DIR/shell/"*.zsh ~/.config/zsh/ 2>/dev/null || true
        log_success "Custom zsh configs restored"
    fi

    # Terminal конфигурация
    log_substep "Restoring terminal configuration"
    mkdir -p ~/.config/alacritty

    if [ -f "$CONFIG_DIR/terminal/alacritty.toml" ]; then
        backup_existing_file ~/.config/alacritty/alacritty.toml
        cp "$CONFIG_DIR/terminal/alacritty.toml" ~/.config/alacritty/
        log_success "alacritty.toml restored"
    fi

    if [ -d "$CONFIG_DIR/terminal/themes" ]; then
        mkdir -p ~/.config/alacritty/themes
        cp -r "$CONFIG_DIR/terminal/themes"/* ~/.config/alacritty/themes/
        log_success "Alacritty themes restored"
    fi

    # Neovim конфигурация
    log_substep "Restoring Neovim configuration"
    if [ -d "$CONFIG_DIR/editors/nvim" ]; then
        backup_existing_file ~/.config/nvim
        mkdir -p ~/.config/nvim
        cp -r "$CONFIG_DIR/editors/nvim"/* ~/.config/nvim/
        log_success "Neovim config restored"
        log_warn "Run ':PackerSync' in Neovim to install plugins"
    fi

    # Tmux конфигурация
    log_substep "Restoring tmux configuration"
    if [ -d "$CONFIG_DIR/editors/tmux" ]; then
        mkdir -p ~/.config/tmux
        cp -r "$CONFIG_DIR/editors/tmux"/* ~/.config/tmux/
        log_success "tmux config restored"
    fi

    # Git конфигурация
    log_substep "Restoring git configuration"
    if [ -f "$CONFIG_DIR/git/.gitconfig" ]; then
        backup_existing_file ~/.gitconfig
        cp "$CONFIG_DIR/git/.gitconfig" ~/.gitconfig
        log_success ".gitconfig restored"
    fi

    if [ -f "$CONFIG_DIR/git/.gitignore_global" ]; then
        backup_existing_file ~/.gitignore_global
        cp "$CONFIG_DIR/git/.gitignore_global" ~/.gitignore_global
        log_success ".gitignore_global restored"
    fi

    log_success "Configuration files restoration complete"
}

#═══════════════════════════════════════════════════════════════════════════════
# Модуль 5: Установка Docker
#═══════════════════════════════════════════════════════════════════════════════

install_docker() {
    log_step "Installing Docker"

    if command_exists docker; then
        log_info "Docker already installed: $(docker --version)"
        return
    fi

    log_substep "Installing Docker"
    curl -fsSL https://get.docker.com -o /tmp/get-docker.sh
    sudo sh /tmp/get-docker.sh 2>&1 | tee -a "$LOG_FILE"
    rm /tmp/get-docker.sh

    # Добавить пользователя в группу docker
    sudo usermod -aG docker $USER
    log_success "Docker installed"
    log_warn "You need to log out and log back in for docker group to take effect"

    # Запуск Docker
    sudo service docker start
    log_success "Docker service started"
}

#═══════════════════════════════════════════════════════════════════════════════
# Модуль 6: Установка PostgreSQL
#═══════════════════════════════════════════════════════════════════════════════

install_postgresql() {
    log_step "Installing PostgreSQL 17"

    if command_exists psql; then
        log_info "PostgreSQL already installed: $(psql --version)"
        return
    fi

    log_substep "Adding PostgreSQL APT repository"
    sudo sh -c 'echo "deb http://apt.postgresql.org/pub/repos/apt $(lsb_release -cs)-pgdg main" > /etc/apt/sources.list.d/pgdg.list'
    wget --quiet -O - https://www.postgresql.org/media/keys/ACCC4CF8.asc | sudo apt-key add -

    sudo apt update 2>&1 | tee -a "$LOG_FILE"

    log_substep "Installing PostgreSQL 17"
    sudo apt install -y postgresql-17 postgresql-contrib-17 2>&1 | tee -a "$LOG_FILE"

    log_success "PostgreSQL 17 installed"
    log_info "Start service with: sudo service postgresql start"
}

#═══════════════════════════════════════════════════════════════════════════════
# Модуль 7: Установка win32yank (буфер обмена)
#═══════════════════════════════════════════════════════════════════════════════

install_win32yank() {
    log_step "Installing win32yank"

    if command_exists win32yank.exe; then
        log_info "win32yank already installed"
        return
    fi

    log_substep "Downloading win32yank"
    curl -sLo /tmp/win32yank.zip https://github.com/equalsraf/win32yank/releases/download/v0.0.4/win32yank-x64.zip

    unzip -p /tmp/win32yank.zip win32yank.exe > /tmp/win32yank.exe
    chmod +x /tmp/win32yank.exe

    # Копировать в Windows System32 (доступно из WSL)
    cp /tmp/win32yank.exe /mnt/c/Windows/System32/ 2>/dev/null || \
        sudo mv /tmp/win32yank.exe /usr/local/bin/

    rm /tmp/win32yank.zip

    log_success "win32yank installed"
    log_info "Use 'win32yank.exe -i' for clipboard copy"
}

#═══════════════════════════════════════════════════════════════════════════════
# Модуль 8: Установка Neovim плагинов
#═══════════════════════════════════════════════════════════════════════════════

install_neovim_plugins() {
    log_step "Installing Neovim Plugins"

    if [ ! -f ~/.config/nvim/init.lua ]; then
        log_warn "Neovim config not found, skipping plugin installation"
        return
    fi

    log_substep "Installing Packer plugin manager"
    if [ ! -d ~/.local/share/nvim/site/pack/packer/start/packer.nvim ]; then
        git clone --depth 1 https://github.com/wbthomason/packer.nvim \
            ~/.local/share/nvim/site/pack/packer/start/packer.nvim
        log_success "Packer installed"
    else
        log_info "Packer already installed"
    fi

    log_info "To install plugins, run Neovim and execute: :PackerSync"
}

#═══════════════════════════════════════════════════════════════════════════════
# Финальная Проверка и Отчет
#═══════════════════════════════════════════════════════════════════════════════

final_health_check() {
    log_step "Running Health Check"

    local errors=0

    # Проверка shell
    log_substep "Checking shell"
    if [ "$SHELL" = "$(which zsh)" ]; then
        log_success "zsh is default shell"
    else
        log_warn "zsh is not default shell (current: $SHELL)"
    fi

    # Проверка языков
    if [ "$INSTALL_LANGUAGES" = "1" ]; then
        log_substep "Checking language installations"
        command_exists python3.13 && log_success "Python 3.13: $(python3.13 --version)" || { log_error "Python 3.13 not found"; ((errors++)); }
        command_exists go && log_success "Go: $(go version)" || { log_error "Go not found"; ((errors++)); }
        command_exists rustc && log_success "Rust: $(rustc --version)" || { log_error "Rust not found"; ((errors++)); }
        command_exists node && log_success "Node.js: $(node --version)" || { log_error "Node.js not found"; ((errors++)); }
    fi

    # Проверка LSP
    if [ "$INSTALL_LSP" = "1" ]; then
        log_substep "Checking LSP servers"
        command_exists pyright && log_success "pyright installed" || log_warn "pyright not found"
        command_exists gopls && log_success "gopls installed" || log_warn "gopls not found"
        command_exists typescript-language-server && log_success "typescript-language-server installed" || log_warn "typescript-language-server not found"
    fi

    # Проверка конфигов
    if [ "$INSTALL_CONFIGS" = "1" ]; then
        log_substep "Checking configuration files"
        [ -f ~/.zshrc ] && log_success ".zshrc exists" || log_warn ".zshrc not found"
        [ -f ~/.config/nvim/init.lua ] && log_success "Neovim config exists" || log_warn "Neovim config not found"
        [ -f ~/.config/alacritty/alacritty.toml ] && log_success "Alacritty config exists" || log_warn "Alacritty config not found"
    fi

    if [ $errors -gt 0 ]; then
        log_warn "Health check completed with $errors error(s)"
    else
        log_success "All health checks passed"
    fi
}

show_final_report() {
    local end_time=$(date +%s)
    local duration=$((end_time - START_TIME))
    local minutes=$((duration / 60))
    local seconds=$((duration % 60))

    clear
    cat << 'EOF'
╔══════════════════════════════════════════════════════════════════════════════╗
║                                                                              ║
║                    🎉 Installation Complete! 🎉                              ║
║                                                                              ║
╚══════════════════════════════════════════════════════════════════════════════╝
EOF
    echo ""
    log_success "WSL Ubuntu setup completed in ${minutes}m ${seconds}s"
    echo ""

    log_info "Installed components:"
    [ "$INSTALL_BASE" = "1" ] && echo "  ${CHECK} Base packages (zsh, tmux, git, fzf, ripgrep)"
    [ "$INSTALL_LANGUAGES" = "1" ] && echo "  ${CHECK} Language environments (Python, Go, Rust, Node.js)"
    [ "$INSTALL_LSP" = "1" ] && echo "  ${CHECK} LSP servers (pyright, gopls, typescript-ls)"
    [ "$INSTALL_CONFIGS" = "1" ] && echo "  ${CHECK} Configuration files (nvim, tmux, zsh, alacritty)"
    [ "$INSTALL_DOCKER" = "1" ] && echo "  ${CHECK} Docker + Docker Compose"
    [ "$INSTALL_POSTGRES" = "1" ] && echo "  ${CHECK} PostgreSQL 17"
    [ "$INSTALL_WIN32YANK" = "1" ] && echo "  ${CHECK} win32yank (clipboard)"
    [ "$INSTALL_NVIM_PLUGINS" = "1" ] && echo "  ${CHECK} Neovim plugin manager (Packer)"

    echo ""
    log_info "Next steps:"
    echo ""
    echo "  1. ${ARROW} Restart your terminal or run: ${CYAN}exec zsh${NC}"
    echo "  2. ${ARROW} Open Neovim and run: ${CYAN}:PackerSync${NC} to install plugins"
    echo "  3. ${ARROW} Configure git user:"
    echo "       ${CYAN}git config --global user.name \"Your Name\"${NC}"
    echo "       ${CYAN}git config --global user.email \"your@email.com\"${NC}"
    echo "  4. ${ARROW} Copy Alacritty config to Windows:"
    echo "       ${CYAN}cp ~/.config/alacritty/alacritty.toml /mnt/c/Users/\$USER/AppData/Roaming/alacritty/${NC}"

    if [ "$INSTALL_DOCKER" = "1" ]; then
        echo "  5. ${ARROW} Start Docker service: ${CYAN}sudo service docker start${NC}"
    fi

    echo ""
    log_info "Installation log saved to: ${CYAN}$LOG_FILE${NC}"
    log_info "Documentation: ${CYAN}$BACKUP_ROOT/docs/${NC}"
    echo ""

    cat << 'EOF'
                          Happy Coding! 🚀
EOF
    echo ""
}

#═══════════════════════════════════════════════════════════════════════════════
# Главная Функция
#═══════════════════════════════════════════════════════════════════════════════

main() {
    # Парсинг аргументов командной строки
    AUTO_MODE=0
    MINIMAL_MODE=0

    for arg in "$@"; do
        case $arg in
            --auto)
                AUTO_MODE=1
                ;;
            --minimal)
                MINIMAL_MODE=1
                ;;
            --help|-h)
                cat << 'EOF'
WSL Ubuntu Setup - Automated Installation Script

Usage:
  ./setup.sh              Interactive mode with menu
  ./setup.sh --auto       Automatic installation of all components
  ./setup.sh --minimal    Minimal installation (base packages + configs only)
  ./setup.sh --help       Show this help message

Components:
  - Base packages: zsh, tmux, git, fzf, ripgrep, bat
  - Languages: Python 3.13, Go, Rust, Node.js
  - LSP servers: pyright, gopls, rust-analyzer, typescript-language-server
  - Configurations: nvim, tmux, zsh, alacritty
  - Optional: Docker, PostgreSQL, win32yank, Neovim plugins

For more information, see docs/INSTALL.md
EOF
                exit 0
                ;;
        esac
    done

    # Приветствие
    clear
    cat << 'EOF'
╔══════════════════════════════════════════════════════════════════════════════╗
║                                                                              ║
║        WSL Ubuntu Setup - Автоматическая Установка Окружения                ║
║                          Version 1.0.0                                       ║
║                                                                              ║
╚══════════════════════════════════════════════════════════════════════════════╝
EOF
    echo ""
    log_info "Starting installation at $(date)"
    log_info "Log file: $LOG_FILE"
    echo ""

    # Проверка системных требований
    check_system_requirements

    # Проверка sudo
    check_sudo

    # Выбор компонентов
    get_user_selection

    echo ""
    log_step "Starting Installation"
    echo ""

    # Установка компонентов
    [ "$INSTALL_BASE" = "1" ] && install_base_packages
    [ "$INSTALL_LANGUAGES" = "1" ] && install_language_environments
    [ "$INSTALL_LSP" = "1" ] && install_lsp_servers
    [ "$INSTALL_CONFIGS" = "1" ] && restore_configurations
    [ "$INSTALL_DOCKER" = "1" ] && install_docker
    [ "$INSTALL_POSTGRES" = "1" ] && install_postgresql
    [ "$INSTALL_WIN32YANK" = "1" ] && install_win32yank
    [ "$INSTALL_NVIM_PLUGINS" = "1" ] && install_neovim_plugins

    # Финальная проверка
    final_health_check

    # Показать итоговый отчет
    show_final_report
}

#═══════════════════════════════════════════════════════════════════════════════
# Точка Входа
#═══════════════════════════════════════════════════════════════════════════════

# Обработка Ctrl+C
trap 'echo ""; log_error "Installation interrupted by user"; exit 130' INT

# Запуск
main "$@"
