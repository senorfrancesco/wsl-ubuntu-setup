# ⚡ Quick Start Guide - WSL Ubuntu Setup

**Get a complete development environment in under 10 minutes!**

This is the fastest path from zero to fully configured WSL Ubuntu developer workstation.

---

### 📖 Language Selection / Выбор языка

[🇬🇧 **English**](QUICKSTART.md) | [🇷🇺 Русский](QUICKSTART.ru.md)

---

## 📋 Prerequisites Check (2 minutes)

Before starting, verify you have:

### ✅ Windows 10/11 Compatibility

1. Press `Win + R`, type `winver`, press Enter
2. Check version: **Must be Build 19041 or higher**

If your build is lower, update Windows first.

### ✅ Administrator Access

You need admin rights to install WSL. Right-click PowerShell → "Run as Administrator" should work.

### ✅ 20GB Free Disk Space

Open File Explorer → This PC → Check C: drive has at least 20GB free.

### ✅ Stable Internet Connection

You'll download ~2-3GB of packages and tools.

---

## 🚀 Installation (5-7 minutes for minimal, 45 minutes for full)

### Step 1: Install WSL2 with Ubuntu (3 minutes)

**Open PowerShell as Administrator:**

```powershell
wsl --install -d Ubuntu
```

**Wait for installation to complete, then reboot your computer.**

---

### Step 2: First Boot - Create User (1 minute)

After reboot, launch **Ubuntu** from Start Menu.

You'll see:

```
Enter new UNIX username: your_username
New password: ********
Retype new password: ********
```

**Remember this password!** You'll need it for `sudo` commands.

---

### Step 3: Initial Update (2 minutes)

Once inside Ubuntu, run:

```bash
sudo apt update && sudo apt upgrade -y
```

Enter your password when prompted.

---

### Step 4: Clone This Repository (1 minute)

```bash
cd ~
git clone https://github.com/YOUR-USERNAME/wsl-ubuntu-setup.git
cd wsl-ubuntu-setup
```

**Note:** Replace `YOUR-USERNAME` with the actual GitHub username/org where this repo lives.

---

### Step 5: Run Automated Setup (Choose Your Speed)

Make the script executable:

```bash
chmod +x setup.sh
```

Now pick one:

#### ⚡ Option A: Minimal Setup (5 minutes) - Recommended for First-Timers

```bash
./setup.sh --minimal
```

**Installs:**
- ✅ Zsh with Oh-My-Zsh + Powerlevel10k theme
- ✅ Modern CLI tools (fzf, ripgrep, bat, fd, tmux)
- ✅ All configuration files
- ✅ Git setup

**Skips:**
- ⏭️ Language environments (Python, Go, Rust, Node.js)
- ⏭️ LSP servers
- ⏭️ Docker, PostgreSQL

**Time:** ~5-7 minutes
**Perfect for:** Quick shell customization, trying out the setup

---

#### 🔧 Option B: Developer Setup (40 minutes) - Recommended for Developers

```bash
./setup.sh
```

When the menu appears, press **`D`** (Developer installation).

**Installs:**
- ✅ Everything from Minimal
- ✅ Python 3.13 (compiled from source)
- ✅ Go 1.22, Rust, Node.js LTS
- ✅ All LSP servers (pyright, gopls, rust-analyzer, typescript-ls)
- ✅ Neovim plugin manager

**Skips:**
- ⏭️ Docker, PostgreSQL

**Time:** ~40 minutes
**Perfect for:** Most developers

---

#### 🚀 Option C: Full Installation (50 minutes) - Everything

```bash
./setup.sh --auto
```

**Installs:**
- ✅ Everything from Developer setup
- ✅ Docker + Docker Compose
- ✅ PostgreSQL 17
- ✅ win32yank (clipboard integration)

**Time:** ~45-50 minutes
**Perfect for:** Complete workstation setup

---

### Step 6: Reload Shell

After installation completes:

```bash
exec zsh
```

You should see a beautiful new prompt with Powerlevel10k theme!

If prompted by Powerlevel10k configuration wizard:
- Answer questions about your preferences
- Or press `q` to use saved defaults

---

## ✅ Verify Installation

### Check Shell

```bash
echo $SHELL
# Should output: /usr/bin/zsh
```

### Check Languages (if installed)

```bash
python3.13 --version
go version
rustc --version
node --version
```

### Check Tools

```bash
# Fuzzy finder
fzf --version

# Fast search
rg --version

# Better cat
bat --version

# Multiplexer
tmux -V
```

### Check Neovim (if configs were installed)

```bash
nvim --version
```

Then open Neovim:

```bash
nvim
```

If you installed developer/full setup, run inside Neovim:

```vim
:PackerSync
```

This installs all Neovim plugins.

---

## 🎯 What to Do Next

### 1. Configure Git (2 minutes)

```bash
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"
```

### 2. Generate SSH Key for GitHub (3 minutes)

```bash
ssh-keygen -t ed25519 -C "your.email@example.com"
```

Press Enter to accept defaults.

Display your public key:

```bash
cat ~/.ssh/id_ed25519.pub
```

Copy the output and add to GitHub:
**GitHub** → **Settings** → **SSH and GPG keys** → **New SSH key**

### 3. Copy Alacritty Config to Windows (Optional, 1 minute)

If you want to use Alacritty terminal on Windows:

```bash
# Replace YOUR_USERNAME with your Windows username
mkdir -p /mnt/c/Users/YOUR_USERNAME/AppData/Roaming/alacritty

cp ~/.config/alacritty/alacritty.toml \
   /mnt/c/Users/YOUR_USERNAME/AppData/Roaming/alacritty/

cp -r ~/.config/alacritty/themes \
      /mnt/c/Users/YOUR_USERNAME/AppData/Roaming/alacritty/
```

Download Alacritty for Windows: https://github.com/alacritty/alacritty/releases

### 4. Explore Your New Tools

**Fuzzy file finder:**
```bash
# Press Ctrl+T to search files
# Press Ctrl+R to search command history
```

**Tmux (terminal multiplexer):**
```bash
tmux
# Prefix: Ctrl+B
# Split horizontal: Ctrl+B then "
# Split vertical: Ctrl+B then %
# Switch pane: Ctrl+B then arrow keys
# Detach: Ctrl+B then d
```

**Neovim:**
```bash
nvim filename.py
# Basic commands:
# :w = save
# :q = quit
# :wq = save and quit
# i = insert mode
# Esc = normal mode
# dd = delete line
# u = undo
```

---

## 🔧 Common First-Time Issues

### Issue: "zsh: command not found: python3.13"

**Solution:** Reload your shell config:

```bash
source ~/.zshrc
```

Or restart terminal:

```bash
exec zsh
```

---

### Issue: "permission denied" when running setup.sh

**Solution:** Make it executable:

```bash
chmod +x setup.sh
```

---

### Issue: Powerlevel10k prompt looks broken (weird characters)

**Solution:** Install a Nerd Font.

1. Download MesloLGS NF from: https://github.com/romkatv/powerlevel10k#fonts
2. Install all 4 `.ttf` files on Windows
3. Set terminal font to "MesloLGS NF"

If using Windows Terminal, edit settings.json:

```json
{
  "profiles": {
    "defaults": {
      "font": {
        "face": "MesloLGS NF"
      }
    }
  }
}
```

---

### Issue: "Error: cannot connect to Docker daemon"

**Solution:** Docker service isn't running:

```bash
sudo service docker start
```

To auto-start Docker, add to `~/.zshrc`:

```bash
# Auto-start Docker
if ! service docker status > /dev/null 2>&1; then
    sudo service docker start > /dev/null 2>&1
fi
```

---

### Issue: LSP not working in Neovim

**Solution:**

1. Check LSP servers are installed:
   ```bash
   which pyright
   which gopls
   ```

2. Open Neovim and check LSP status:
   ```vim
   :LspInfo
   ```

3. If missing, reinstall LSP servers:
   ```bash
   cd ~/wsl-ubuntu-setup
   ./scripts/install-languages.sh
   ```

---

## 📚 Next Steps - Learn More

Now that you have a working setup:

- **[README.md](../README.md)** - Full feature overview
- **[INSTALL.md](INSTALL.md)** - Detailed explanation of each component
- **[OVERLEAF_SETUP.md](OVERLEAF_SETUP.md)** - Set up local LaTeX editor
- **[TROUBLESHOOTING.md](TROUBLESHOOTING.md)** - More problem-solving

---

## 💡 Pro Tips

### Alias for Quick Navigation

Add to `~/.config/zsh/aliases.zsh`:

```bash
alias work="cd ~/projects"
alias dotfiles="cd ~/wsl-ubuntu-setup"
```

Then reload:

```bash
source ~/.zshrc
```

### Use `bat` Instead of `cat`

Already aliased! Just use:

```bash
bat filename.py
```

Syntax highlighting automatically.

### Use `fd` Instead of `find`

```bash
fd "*.py"  # Find all Python files
```

### Quick Git Status

Already aliased:

```bash
git st  # Same as git status
```

---

## 🎉 You're All Set!

You now have a professional WSL Ubuntu development environment.

**Enjoy coding!** 🚀

---

<div align="center">

[⬆ Back to Top](#-quick-start-guide---wsl-ubuntu-setup)

[📖 Main README](../README.md) • [📚 Full Installation Guide](INSTALL.md) • [🐛 Troubleshooting](TROUBLESHOOTING.md)

</div>
