# Contributing to WSL Ubuntu Development Environment

First off, thank you for considering contributing to this project! This repository aims to help developers quickly set up a fully-configured WSL Ubuntu environment with modern tools, language runtimes, and development utilities. Every contribution, whether it's a bug report, feature suggestion, or code improvement, helps make this setup better for everyone.

## Table of Contents

- [How to Contribute](#how-to-contribute)
- [Pull Request Guidelines](#pull-request-guidelines)
- [Code Style](#code-style)
- [Project Structure](#project-structure)
- [Testing](#testing)
- [Documentation](#documentation)
- [Code of Conduct](#code-of-conduct)

## How to Contribute

There are many ways you can contribute to this project:

### Report Bugs

Found a bug? Help us fix it:

1. **Check existing issues** to avoid duplicates
2. **Create a new issue** with a clear title and description
3. **Include details:**
   - Your Windows version (e.g., Windows 11 Build 22621)
   - WSL version (`wsl --version`)
   - Ubuntu version (`lsb_release -a`)
   - Steps to reproduce the issue
   - Expected vs actual behavior
   - Error messages or logs

### Suggest Features

Have an idea for improvement?

1. **Open an issue** with the tag `enhancement`
2. **Describe the feature** and why it would be useful
3. **Explain use cases** where this feature would help
4. **Consider edge cases** and potential conflicts

### Submit Pull Requests

Ready to contribute code? Awesome! See [Pull Request Guidelines](#pull-request-guidelines) below.

### Improve Documentation

Documentation is critical for this project:

- Fix typos or unclear instructions
- Add examples for complex setups
- Translate documentation (especially for Overleaf/Tailscale sections)
- Update troubleshooting guides with solutions you've found

## Pull Request Guidelines

### Before You Start

1. **Fork the repository** to your GitHub account
2. **Clone your fork** locally:
   ```bash
   git clone https://github.com/YOUR-USERNAME/wsl-dotfiles-backup.git
   cd wsl-dotfiles-backup
   ```
3. **Create a feature branch** from `main`:
   ```bash
   git checkout -b feature/your-feature-name
   ```
   Use prefixes like `feature/`, `fix/`, `docs/`, or `refactor/`

### Making Changes

1. **Keep changes focused** - one feature or fix per PR
2. **Write clear commit messages**:
   ```
   Add fzf configuration for project navigation

   - Include fzf keybindings in .zshrc
   - Add example fzf commands to docs
   - Update install-packages.sh to install fzf
   ```
3. **Test thoroughly** on a clean WSL instance (see [Testing](#testing))
4. **Update documentation** if you change functionality
5. **Check for secrets** - never commit private keys, tokens, or passwords

### Submitting the PR

1. **Push to your fork**:
   ```bash
   git push origin feature/your-feature-name
   ```
2. **Open a Pull Request** on GitHub
3. **Write a clear PR description:**
   - What problem does this solve?
   - What changes were made?
   - How was it tested?
   - Are there breaking changes?
4. **Link related issues** using keywords like "Fixes #123"
5. **Be responsive** to review feedback

### PR Checklist

Before submitting, ensure:

- [ ] Code follows project style guidelines
- [ ] Changes tested on clean WSL Ubuntu installation
- [ ] Documentation updated (README, relevant docs/)
- [ ] No sensitive data included
- [ ] Commit messages are clear and descriptive
- [ ] Scripts have proper error handling
- [ ] New scripts are executable (`chmod +x`)

## Code Style

### Bash Scripting Conventions

Follow these guidelines for shell scripts:

**1. Shebang and set options:**
```bash
#!/usr/bin/env bash
set -euo pipefail  # Exit on error, undefined vars, pipe failures
```

**2. Error handling:**
```bash
# Check command success
if ! command -v git &> /dev/null; then
    echo "Error: git is not installed" >&2
    exit 1
fi

# Validate file existence
if [[ ! -f "$CONFIG_FILE" ]]; then
    echo "Error: Config file not found: $CONFIG_FILE" >&2
    exit 1
fi
```

**3. Variables:**
```bash
# Use uppercase for constants
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly CONFIG_DIR="${SCRIPT_DIR}/../configs"

# Use lowercase for local variables
local package_name="neovim"
```

**4. Functions:**
```bash
# Document complex functions
# Install a package if not already installed
# Arguments:
#   $1 - package name
install_if_missing() {
    local package="$1"
    if ! dpkg -l | grep -q "^ii  $package "; then
        sudo apt install -y "$package"
    fi
}
```

**5. Comments:**
- Comment WHY, not WHAT (code should be self-explanatory)
- Use `#` for single-line comments
- Add section headers for logical blocks:
  ```bash
  # ============================================
  # Install Development Tools
  # ============================================
  ```

**6. Output formatting:**
```bash
# Use colors for readability
echo -e "\e[32m✓\e[0m Package installed successfully"
echo -e "\e[33m⚠\e[0m Warning: Config already exists"
echo -e "\e[31m✗\e[0m Error: Installation failed" >&2
```

### Configuration File Style

- **Shell configs**: Follow existing .zshrc formatting
- **YAML/TOML**: Use 2-space indentation
- **JSON**: Use 2-space indentation, no trailing commas
- **Markdown**: Use ATX-style headers (`#`), 80-character line limit when possible

## Project Structure

Understanding the repository layout helps you contribute effectively:

```
wsl-backup/
├── scripts/              # Automation scripts
│   ├── backup.sh         # Collect configs from current system
│   ├── restore.sh        # Deploy configs to fresh system
│   ├── install-*.sh      # Installation scripts (modular)
│   ├── setup-*.sh        # Service setup scripts
│   └── collect-info.sh   # System inventory generation
│
├── configs/              # Configuration files (organized by category)
│   ├── shell/            # .zshrc, .p10k.zsh, aliases
│   ├── terminal/         # alacritty, Windows Terminal configs
│   ├── editors/          # nvim, tmux configurations
│   ├── git/              # .gitconfig, .gitignore templates
│   ├── overleaf/         # Overleaf docker configs, nginx
│   └── windows/          # PowerToys, registry scripts
│
└── docs/                 # Documentation (user-facing)
    ├── INSTALL.md        # Step-by-step installation guide
    ├── OVERLEAF_SETUP.md # Overleaf + Tailscale SSL setup
    ├── TROUBLESHOOTING.md# Common issues and solutions
    └── PACKAGES.md       # Package list with descriptions
```

### When Adding Files

- **Scripts**: Place in `scripts/`, make executable, follow naming convention `verb-noun.sh`
- **Configs**: Place in appropriate `configs/` subdirectory, use original filenames
- **Docs**: Place in `docs/`, use descriptive UPPERCASE names with .md extension

### Modifying Existing Scripts

- **install-packages.sh**: Core system packages (apt)
- **install-languages.sh**: Language runtimes (Python, Go, Rust, Node)
- **restore.sh**: Symlink/copy configs to home directory
- **backup.sh**: Collect configs from home directory to repo

If adding a new category (e.g., Kubernetes tools), create `install-kubernetes.sh` rather than bloating existing scripts.

## Testing

Testing is critical because this project deploys to clean systems. A bug could break someone's fresh WSL installation.

### Testing Requirements

**For all PRs:**
1. Test on a **clean WSL Ubuntu installation** (not your daily driver)
2. Document testing steps in PR description
3. Include test output/screenshots for significant changes

### How to Test on Clean WSL

**Option 1: New WSL instance**
```powershell
# Windows PowerShell (as Administrator)
wsl --install -d Ubuntu-24.04  # or Ubuntu-22.04
wsl -d Ubuntu-24.04
```

**Option 2: WSL snapshot/restore**
```powershell
# Export current state before testing
wsl --export Ubuntu D:\wsl-backup.tar

# Test your changes...

# Restore if needed
wsl --unregister Ubuntu
wsl --import Ubuntu C:\WSL\Ubuntu D:\wsl-backup.tar
```

**Option 3: Docker container (for script testing)**
```bash
# Not a perfect match, but good for quick script validation
docker run -it --rm ubuntu:22.04 /bin/bash
```

### Testing Checklist

For scripts in `scripts/`:
- [ ] Runs without errors on clean Ubuntu 22.04 LTS
- [ ] Runs without errors on clean Ubuntu 24.04 LTS (if applicable)
- [ ] Handles missing dependencies gracefully
- [ ] Provides clear error messages
- [ ] Exits with appropriate status codes (0 = success, 1+ = error)
- [ ] Idempotent (can run multiple times safely)

For configs in `configs/`:
- [ ] No hardcoded paths specific to your system
- [ ] No sensitive data (check with `git diff` before commit)
- [ ] Works with default Ubuntu home directory structure

### Integration Testing

After running all installation scripts, verify:
```bash
# Full installation test
./scripts/install-packages.sh
./scripts/install-languages.sh
./scripts/restore.sh

# Verify key functionality
zsh --version          # Should show zsh
nvim --version         # Should show Neovim 0.9+
python3 --version      # Should show Python 3.13+
go version             # Should show Go 1.21+
rustc --version        # Should show Rust
node --version         # Should show Node.js 20+
```

## Documentation

Good documentation is as important as good code. When contributing:

### When to Update Documentation

**Always update docs when:**
- Adding a new script or feature
- Changing installation steps
- Modifying configuration file locations
- Fixing a bug that affects user workflow
- Discovering a new troubleshooting solution

### Documentation Files to Consider

- **README.md**: Update if project structure or quick start changes
- **docs/INSTALL.md**: Update for installation process changes
- **docs/TROUBLESHOOTING.md**: Add new issues and solutions
- **docs/PACKAGES.md**: Add new packages with descriptions
- **docs/OVERLEAF_SETUP.md**: Update for Overleaf/Tailscale changes

### Documentation Style

- **Be concise** - respect the reader's time
- **Use examples** - show, don't just tell
- **Include context** - explain WHY, not just HOW
- **Test commands** - ensure all examples actually work
- **Use proper Markdown** - headings, code blocks, lists

**Code blocks:**
```bash
# Always specify language for syntax highlighting
sudo apt update
```

**Inline commands:** Use backticks for `command names` and `file paths`

**Warnings and notes:**
```markdown
> **Note:** This requires WSL2, not WSL1.

⚠️ **Warning:** This will overwrite existing configurations.
```

## Code of Conduct

This project is a welcoming space for developers of all skill levels.

### Our Standards

**Be respectful:**
- Use welcoming and inclusive language
- Respect differing viewpoints and experiences
- Accept constructive criticism gracefully

**Be constructive:**
- Provide actionable feedback in reviews
- Focus on improving the code, not criticizing the person
- Help newcomers learn and grow

**Be collaborative:**
- Ask questions when unclear
- Offer help when you can
- Share knowledge and resources

### Unacceptable Behavior

- Harassment, trolling, or personal attacks
- Publishing others' private information
- Spam or off-topic content
- Any conduct that would be inappropriate in a professional setting

### Enforcement

Project maintainers have the right and responsibility to remove, edit, or reject comments, commits, code, issues, and other contributions that do not align with this Code of Conduct. Violations may result in temporary or permanent ban from the project.

## Questions?

Don't hesitate to ask questions:

- **Open an issue** with the `question` tag
- **Check existing issues** - your question may already be answered
- **Review documentation** in the `docs/` directory

Thank you for contributing to making WSL development environments better for everyone!

---

Happy contributing! 🚀
