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
