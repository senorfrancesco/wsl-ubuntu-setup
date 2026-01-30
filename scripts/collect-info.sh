#!/bin/bash
# collect-info.sh - Собирает информацию об установленных пакетах и настройках

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_ROOT="$(dirname "$SCRIPT_DIR")"
DOCS_DIR="$BACKUP_ROOT/docs"

mkdir -p "$DOCS_DIR"

OUTPUT_FILE="$DOCS_DIR/PACKAGES.md"

echo "=== System Information Collection Script ==="
echo "Generating: $OUTPUT_FILE"
echo ""

# Начало генерации файла
cat > "$OUTPUT_FILE" << 'EOF'
# Installed Packages and System Information

This file contains information about installed packages and system configuration.
Generated automatically by `scripts/collect-info.sh`.

---

## System Information

EOF

# Системная информация
echo "Collecting system information..."
{
    echo "**OS:** $(lsb_release -d | cut -f2)"
    echo "**Kernel:** $(uname -r)"
    echo "**Architecture:** $(uname -m)"
    echo "**Hostname:** $(hostname)"
    echo "**Generated:** $(date)"
    echo ""
} >> "$OUTPUT_FILE"

# APT пакеты
echo "Collecting APT packages..."
cat >> "$OUTPUT_FILE" << 'EOF'
## APT Packages

### Manually Installed Packages

EOF

apt-mark showmanual | sort >> "$OUTPUT_FILE"

echo "" >> "$OUTPUT_FILE"
echo "### All Installed Packages" >> "$OUTPUT_FILE"
echo "" >> "$OUTPUT_FILE"
echo '```' >> "$OUTPUT_FILE"
dpkg --get-selections | grep -v deinstall | awk '{print $1}' | sort >> "$OUTPUT_FILE"
echo '```' >> "$OUTPUT_FILE"
echo "" >> "$OUTPUT_FILE"

# Python пакеты
echo "Collecting Python packages..."
cat >> "$OUTPUT_FILE" << 'EOF'
## Python Packages

EOF

if command -v pip3 &> /dev/null; then
    echo '```' >> "$OUTPUT_FILE"
    pip3 list --format=freeze >> "$OUTPUT_FILE"
    echo '```' >> "$OUTPUT_FILE"
else
    echo "Python pip not found." >> "$OUTPUT_FILE"
fi

echo "" >> "$OUTPUT_FILE"

# Node.js пакеты
echo "Collecting Node.js packages..."
cat >> "$OUTPUT_FILE" << 'EOF'
## Node.js Global Packages

EOF

if command -v npm &> /dev/null; then
    echo '```' >> "$OUTPUT_FILE"
    npm list -g --depth=0 >> "$OUTPUT_FILE" 2>&1
    echo '```' >> "$OUTPUT_FILE"
else
    echo "npm not found." >> "$OUTPUT_FILE"
fi

echo "" >> "$OUTPUT_FILE"

# Go пакеты
echo "Collecting Go packages..."
cat >> "$OUTPUT_FILE" << 'EOF'
## Go Installed Tools

EOF

if [ -d "$HOME/go/bin" ]; then
    echo '```' >> "$OUTPUT_FILE"
    ls -1 "$HOME/go/bin" >> "$OUTPUT_FILE"
    echo '```' >> "$OUTPUT_FILE"
else
    echo "No Go tools found in ~/go/bin" >> "$OUTPUT_FILE"
fi

echo "" >> "$OUTPUT_FILE"

# Cargo пакеты
echo "Collecting Rust packages..."
cat >> "$OUTPUT_FILE" << 'EOF'
## Rust Installed Crates

EOF

if command -v cargo &> /dev/null; then
    echo '```' >> "$OUTPUT_FILE"
    cargo install --list >> "$OUTPUT_FILE"
    echo '```' >> "$OUTPUT_FILE"
else
    echo "Cargo not found." >> "$OUTPUT_FILE"
fi

echo "" >> "$OUTPUT_FILE"

# Языковые версии
echo "Collecting language versions..."
cat >> "$OUTPUT_FILE" << 'EOF'
## Language Versions

EOF

echo '```' >> "$OUTPUT_FILE"

if command -v python3 &> /dev/null; then
    echo "Python: $(python3 --version)" >> "$OUTPUT_FILE"
fi

if command -v go &> /dev/null; then
    echo "Go: $(go version)" >> "$OUTPUT_FILE"
fi

if command -v rustc &> /dev/null; then
    echo "Rust: $(rustc --version)" >> "$OUTPUT_FILE"
    echo "Cargo: $(cargo --version)" >> "$OUTPUT_FILE"
fi

if command -v node &> /dev/null; then
    echo "Node.js: $(node --version)" >> "$OUTPUT_FILE"
    echo "npm: $(npm --version)" >> "$OUTPUT_FILE"
fi

if command -v nvim &> /dev/null; then
    echo "Neovim: $(nvim --version | head -n1)" >> "$OUTPUT_FILE"
fi

if command -v tmux &> /dev/null; then
    echo "tmux: $(tmux -V)" >> "$OUTPUT_FILE"
fi

if command -v git &> /dev/null; then
    echo "Git: $(git --version)" >> "$OUTPUT_FILE"
fi

if command -v docker &> /dev/null; then
    echo "Docker: $(docker --version)" >> "$OUTPUT_FILE"
fi

if command -v docker-compose &> /dev/null; then
    echo "Docker Compose: $(docker-compose --version)" >> "$OUTPUT_FILE"
fi

echo '```' >> "$OUTPUT_FILE"
echo "" >> "$OUTPUT_FILE"

# Oh-My-Zsh плагины
echo "Collecting Oh-My-Zsh information..."
cat >> "$OUTPUT_FILE" << 'EOF'
## Oh-My-Zsh Configuration

EOF

if [ -d ~/.oh-my-zsh ]; then
    echo "**Version:** $(cd ~/.oh-my-zsh && git describe --tags)" >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"

    echo "**Installed Plugins:**" >> "$OUTPUT_FILE"
    echo '```' >> "$OUTPUT_FILE"
    if [ -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins" ]; then
        ls -1 "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins" >> "$OUTPUT_FILE"
    fi
    echo '```' >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"

    echo "**Installed Themes:**" >> "$OUTPUT_FILE"
    echo '```' >> "$OUTPUT_FILE"
    if [ -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes" ]; then
        ls -1 "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes" >> "$OUTPUT_FILE"
    fi
    echo '```' >> "$OUTPUT_FILE"
else
    echo "Oh-My-Zsh not installed." >> "$OUTPUT_FILE"
fi

echo "" >> "$OUTPUT_FILE"

# Overleaf информация
echo "Collecting Overleaf information..."
cat >> "$OUTPUT_FILE" << 'EOF'
## Overleaf Configuration

EOF

if [ -d ~/overleaf-deployment ]; then
    echo "Overleaf deployment found at ~/overleaf-deployment" >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"

    if [ -f ~/overleaf-deployment/overleaf.rc ]; then
        echo "**Configuration:** overleaf.rc exists" >> "$OUTPUT_FILE"
    fi

    if command -v docker &> /dev/null; then
        echo "" >> "$OUTPUT_FILE"
        echo "**Docker Containers:**" >> "$OUTPUT_FILE"
        echo '```' >> "$OUTPUT_FILE"
        docker ps -a --filter "name=overleaf" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}" >> "$OUTPUT_FILE" 2>&1 || true
        echo '```' >> "$OUTPUT_FILE"
    fi
else
    echo "Overleaf not installed." >> "$OUTPUT_FILE"
fi

echo "" >> "$OUTPUT_FILE"

# Tailscale информация
echo "Collecting Tailscale information..."
cat >> "$OUTPUT_FILE" << 'EOF'
## Tailscale

EOF

if command -v tailscale &> /dev/null; then
    echo '```' >> "$OUTPUT_FILE"
    tailscale status 2>&1 | head -n 20 >> "$OUTPUT_FILE" || echo "Tailscale not running" >> "$OUTPUT_FILE"
    echo '```' >> "$OUTPUT_FILE"
else
    echo "Tailscale not installed." >> "$OUTPUT_FILE"
fi

echo "" >> "$OUTPUT_FILE"

# Завершение
cat >> "$OUTPUT_FILE" << 'EOF'

---

*This file was automatically generated. To update, run `./scripts/collect-info.sh`*
EOF

echo ""
echo "=== Collection Complete ==="
echo "System information saved to: $OUTPUT_FILE"
echo ""
echo "Summary:"
echo "  • APT packages: $(dpkg --get-selections | grep -v deinstall | wc -l)"
echo "  • Python packages: $(pip3 list 2>/dev/null | wc -l || echo 0)"
echo "  • npm global packages: $(npm list -g --depth=0 2>/dev/null | grep -c "├─\|└─" || echo 0)"
echo ""
echo "Review the file and commit to version control."
