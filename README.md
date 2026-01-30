<div align="center">

# 🚀 WSL Ubuntu Setup

### Complete WSL Development Environment - One Command Installation

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Platform: WSL2](https://img.shields.io/badge/Platform-WSL2-0078D4?logo=windows)](https://docs.microsoft.com/windows/wsl/)
[![Shell: Zsh](https://img.shields.io/badge/Shell-Zsh-4EAA25?logo=gnu-bash)](https://www.zsh.org/)

**Production-ready development environment for WSL2 Ubuntu with fully automated setup**

---

### 📖 Language Selection / Выбор языка

[🇬🇧 **English**](README.md) | [🇷🇺 Русский](README.ru.md)

---

[Quick Start](#-quick-start) • [Features](#-features) • [Documentation](#-documentation) • [Setup Script](#-automated-setup)

---

</div>

## 📑 Table of Contents

- [✨ Features](#-features)
- [🚀 Quick Start](#-quick-start)
- [🎯 Automated Setup](#-automated-setup)
- [📦 What's Included](#-whats-included)
- [📂 Repository Structure](#-repository-structure)
- [💾 Backup Your System](#-backup-your-system)
- [📚 Documentation](#-documentation)
- [⚙️ Requirements](#️-requirements)
- [🔒 Security](#-security)
- [🤝 Contributing](#-contributing)
- [📄 License](#-license)

## ✨ Features

### 🎨 Modern Development Environment
- **Beautiful Shell** - Zsh with Oh-My-Zsh + Powerlevel10k theme
- **Powerful Editor** - Neovim with LSP support and full IDE features
- **Terminal Multiplexer** - tmux with custom layouts and keybindings
- **Fast Terminal** - Alacritty GPU-accelerated with 200+ themes

### 🔧 Multi-Language Development
- **Python 3.13** - Built from source with pip and virtualenv
- **Go 1.22** - Latest stable with gopls LSP
- **Rust** - Complete toolchain via rustup with rust-analyzer
- **Node.js LTS** - Managed via nvm with npm packages

### 🛠️ Developer Productivity
- **Modern CLI Tools** - fzf, ripgrep, bat, fd, htop, tree
- **LSP Servers** - pyright, gopls, rust-analyzer, typescript-language-server
- **Version Control** - Git with custom aliases and global config
- **Windows Integration** - PowerToys configs, clipboard sync, WSL bridge

### 🤖 Fully Automated
- **One-Command Installation** - `./setup.sh` handles everything
- **Interactive Menu** - Choose exactly what you need
- **Idempotent** - Safe to run multiple times
- **Comprehensive Logging** - Full installation logs for debugging

### 📦 Optional Components
- **Docker** - Full Docker + Docker Compose setup
- **PostgreSQL 17** - Latest stable database server
- **Overleaf** - Local LaTeX editor with Tailscale SSL
- **win32yank** - Windows↔WSL clipboard integration

## 🚀 Quick Start

### For Impatient Developers (1 Minute Setup)

See **[docs/QUICKSTART.md](docs/QUICKSTART.md)** for the fastest installation path.

### Standard Installation

#### 1️⃣ Install WSL2 with Ubuntu

Open PowerShell as Administrator:

```powershell
wsl --install -d Ubuntu
```

**Reboot after installation completes.**

#### 2️⃣ Clone This Repository

Launch Ubuntu and run:

```bash
cd ~
git clone https://github.com/YOUR-USERNAME/wsl-ubuntu-setup.git
cd wsl-ubuntu-setup
```

#### 3️⃣ Run Automated Setup

```bash
chmod +x setup.sh
./setup.sh
```

**That's it!** The interactive menu will guide you through installation.

#### 4️⃣ Reload Shell

```bash
exec zsh
```

Your complete development environment is ready! 🎉

---

## 🎯 Automated Setup

The `setup.sh` master script provides three installation modes:

### 🔵 Interactive Mode (Recommended)

```bash
./setup.sh
```

Choose components via interactive menu:
- ✅ Base packages (zsh, tmux, git, fzf, ripgrep)
- ✅ Language environments (Python, Go, Rust, Node.js)
- ✅ LSP servers (pyright, gopls, rust-analyzer)
- ✅ Configuration files (nvim, tmux, zsh, alacritty)
- ⬜ Docker + Docker Compose
- ⬜ PostgreSQL 17
- ⬜ win32yank (clipboard)
- ⬜ Neovim plugins (Packer)

### 🟢 Full Automatic Mode

```bash
./setup.sh --auto
```

Installs **everything** including all optional components.
Perfect for: Complete fresh setup, maximum features.
**Time:** ~45 minutes

### 🟡 Minimal Mode

```bash
./setup.sh --minimal
```

Installs only:
- Base packages (zsh, git, tmux, utilities)
- Configuration files

Perfect for: Quick setup, lightweight environments.
**Time:** ~5-7 minutes

### 📊 Installation Time Estimates

| Component | Time Required |
|-----------|---------------|
| Base packages | ~5 minutes |
| Python 3.13 (from source) | ~25 minutes |
| Go, Rust, Node.js | ~10 minutes |
| LSP servers | ~5 minutes |
| Configs restoration | ~1 minute |
| Docker | ~5 minutes |
| PostgreSQL | ~3 minutes |
| **Total (Full)** | **~45-50 minutes** |

### 🎨 What the Setup Script Does

1. ✅ **System Requirements Check** - Validates WSL, Ubuntu, internet, disk space
2. ✅ **Component Selection** - Interactive menu or automatic mode
3. ✅ **Package Installation** - apt packages, Oh-My-Zsh, Powerlevel10k
4. ✅ **Language Environments** - Compiles Python, installs Go/Rust/Node
5. ✅ **LSP Servers** - IDE features for all languages
6. ✅ **Config Restoration** - Applies all dotfiles and settings
7. ✅ **Health Check** - Verifies everything installed correctly
8. ✅ **Final Report** - Summary with next steps

### 📝 Detailed Logging

All operations are logged to `/tmp/wsl-setup-YYYYMMDD-HHMMSS.log` for debugging.

---

## 📦 What's Included

### 🔧 Scripts (9 automation tools)

| Script | Purpose | Time |
|--------|---------|------|
| **`setup.sh`** | **Master installation script (NEW!)** | 5-50 min |
| `install-packages.sh` | Install base apt packages | ~5 min |
| `install-languages.sh` | Install Python, Go, Rust, Node.js | ~35 min |
| `restore.sh` | Deploy configuration files | ~1 min |
| `backup.sh` | Collect configs from current system | ~1 min |
| `collect-info.sh` | Generate system inventory | ~1 min |
| `install-overleaf.sh` | Configure Overleaf + Docker | ~10 min |
| `setup-tailscale.sh` | Setup Tailscale VPN + SSL | ~5 min |

### 📄 Documentation (5 comprehensive guides)

| Document | Description |
|----------|-------------|
| **`QUICKSTART.md`** | **Fastest installation path (NEW!)** |
| `INSTALL.md` | Step-by-step detailed installation |
| `OVERLEAF_SETUP.md` | Overleaf + Tailscale configuration |
| `TROUBLESHOOTING.md` | Common issues and solutions |
| `PACKAGES.md` | Complete package list |

### ⚙️ Configuration Coverage

```
configs_YYYYMMDD_HHMMSS/
├── shell/              # Zsh (.zshrc, .p10k.zsh, aliases, env)
├── terminal/           # Alacritty config + 200+ themes
├── editors/
│   ├── nvim/          # Full Neovim configuration
│   ├── nvim-soft/     # Neovim binary installation
│   └── tmux/          # Tmux configuration
├── git/               # Git global config
├── overleaf/          # Overleaf + nginx configs
└── windows/           # PowerToys, registry, WSL bridge
```

### 🎯 Language Support

| Language | Version | LSP Server | Package Manager |
|----------|---------|------------|-----------------|
| **Python** | 3.13.1 | pyright | pip |
| **Go** | 1.22.0 | gopls | go modules |
| **Rust** | stable | rust-analyzer | cargo |
| **Node.js** | LTS | typescript-language-server | npm |

### 🛠️ Installed Tools

**Shell & Terminal:**
- zsh, Oh-My-Zsh, Powerlevel10k
- zsh-autosuggestions, zsh-syntax-highlighting
- tmux, alacritty

**Modern CLI:**
- fzf (fuzzy finder)
- ripgrep (fast search)
- bat (cat with syntax highlighting)
- fd (fast find)
- htop (process monitor)
- tree, jq

**Development:**
- git, curl, wget
- gcc, g++, make, build-essential
- Docker, docker-compose (optional)
- PostgreSQL 17 (optional)

## 📂 Repository Structure

```
wsl-ubuntu-setup/
├── README.md                          # This file
├── setup.sh                           # 🆕 Master installation script
├── configs_YYYYMMDD_HHMMSS/          # Timestamped configuration backup
│   ├── shell/                         # .zshrc, .p10k.zsh, aliases
│   ├── terminal/                      # alacritty.toml + themes
│   ├── editors/                       # nvim/, nvim-soft/, tmux/
│   ├── git/                           # .gitconfig
│   ├── overleaf/                      # Overleaf configs
│   └── windows/                       # PowerToys, registry
├── scripts/                           # Component installation scripts
│   ├── install-packages.sh
│   ├── install-languages.sh
│   ├── restore.sh
│   ├── backup.sh
│   ├── collect-info.sh
│   ├── install-overleaf.sh
│   └── setup-tailscale.sh
└── docs/                              # Documentation
    ├── QUICKSTART.md                  # 🆕 Fast installation guide
    ├── INSTALL.md                     # Detailed step-by-step guide
    ├── OVERLEAF_SETUP.md              # Overleaf configuration
    └── TROUBLESHOOTING.md             # Problem solving
```

## 💾 Backup Your System

Want to save your current WSL configuration?

```bash
cd ~/wsl-ubuntu-setup
./scripts/backup.sh
./scripts/collect-info.sh
```

This creates a timestamped snapshot in `configs_YYYYMMDD_HHMMSS/` with:
- All dotfiles (`.zshrc`, `.gitconfig`, etc.)
- Editor configurations (Neovim, tmux)
- Terminal settings (Alacritty)
- System inventory report

## 📚 Documentation

- **[QUICKSTART.md](docs/QUICKSTART.md)** - 🆕 Fastest way to get started (1-minute read)
- **[INSTALL.md](docs/INSTALL.md)** - Comprehensive installation guide with explanations
- **[OVERLEAF_SETUP.md](docs/OVERLEAF_SETUP.md)** - Local LaTeX server with SSL
- **[TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md)** - Common issues and fixes

## ⚙️ Requirements

### Minimum System Requirements

- **OS**: Windows 10 version 2004+ (Build 19041+) or Windows 11
- **WSL**: WSL2 (not WSL1)
- **RAM**: 4GB minimum (8GB recommended)
- **Storage**: 20GB free space (50GB with all optional components)
- **Internet**: Stable connection for downloads

### Check Your Windows Version

```powershell
winver
```

Ensure Build >= 19041.

### Check WSL Version

```powershell
wsl --list --verbose
```

Ensure VERSION = 2.

## 🔒 Security

### Protected Data (NOT Included)

This repository **DOES NOT** include:

- 🔑 SSH private keys (copy manually to `~/.ssh/`)
- 🔐 GPG keys (import separately with `gpg --import`)
- 🔒 Passwords, tokens, secrets
- 🛡️ Tailscale auth keys (generate new ones)
- 📧 Email credentials
- 🌐 API keys

### Automatic Exclusions

The `.gitignore` protects:
- Private keys (`*.key`, `*.pem`, `id_rsa`, `id_ed25519`)
- Certificates (`*.crt`, `*.cert`)
- Environment files (`.env`, `.env.local`)
- Shell history (`.zsh_history`, `.bash_history`)
- Auth tokens (`*.token`, `auth.json`)

### Before Pushing to GitHub

⚠️ **Always review** configs before committing:

```bash
# Check what will be committed
git status
git diff

# Search for sensitive data
grep -r "password\|token\|secret\|api_key" configs/

# Review staged changes
git diff --cached
```

## 🤝 Contributing

Contributions welcome! Please:

1. **Fork** this repository
2. **Create** a feature branch (`git checkout -b feature/improvement`)
3. **Test** on fresh WSL installation
4. **Document** changes in README/docs
5. **Submit** Pull Request

### Contribution Ideas

- 🐛 Bug fixes and improvements
- 📝 Documentation enhancements
- 🎨 New themes or configs
- 🔧 Additional language support
- 🛠️ New automation scripts

## 📄 License

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

This project is licensed under the MIT License - see [LICENSE](LICENSE) for details.

## 🙏 Acknowledgments

Special thanks to:

- [Oh-My-Zsh](https://github.com/ohmyzsh/ohmyzsh) - Zsh configuration framework
- [Powerlevel10k](https://github.com/romkatv/powerlevel10k) - Beautiful Zsh theme
- [Neovim](https://neovim.io/) - Hyperextensible Vim editor
- [tmux](https://github.com/tmux/tmux) - Terminal multiplexer
- [Alacritty](https://github.com/alacritty/alacritty) - GPU-accelerated terminal
- [Overleaf](https://github.com/overleaf/toolkit) - LaTeX collaboration platform
- [Tailscale](https://tailscale.com/) - Zero-config VPN

---

<div align="center">

**Made with ❤️ for the WSL community**

[⬆ Back to Top](#-wsl-ubuntu-setup)

</div>
