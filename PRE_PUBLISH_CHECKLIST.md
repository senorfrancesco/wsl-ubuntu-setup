# Pre-Publication Security Checklist

**Project:** wsl-backup
**Date:** 2026-01-30
**Purpose:** Ensure no sensitive data is committed to public GitHub repository

---

## ✅ Automated Checks (Completed)

- [x] **Script Permissions** - All `.sh` files have executable permissions
- [x] **Portable Paths** - No hardcoded user-specific paths found
- [x] **Core .gitignore** - SSH keys, SSL certs, secrets patterns covered

---

## ⚠️ Manual Verification Required

### 1. Timestamped Backup Review

**Directory:** `configs_20260130_080521/`

- [ ] Check for SSL certificates
  ```bash
  find configs_20260130_080521/ -name "*.key" -o -name "*.pem" -o -name "*.crt"
  # Expected: No files found (covered by .gitignore)
  ```

- [ ] Check for environment files with secrets
  ```bash
  find configs_20260130_080521/ -name "*.env" -o -name "*secret*" -o -name "*password*"
  # Expected: No files found
  ```

- [ ] Verify git config doesn't expose personal email
  ```bash
  cat configs_20260130_080521/git/.gitconfig 2>/dev/null
  # Action: Ensure this file is gitignored (already in .gitignore ✅)
  ```

- [ ] Check Windows configs for credentials
  ```bash
  ls configs_20260130_080521/windows/
  # Review: wsl-bridge.ps1, PowerToys settings, registry exports
  ```

### 2. Current Backup Review

**Directory:** `configs/`

- [ ] Repeat the same checks as above for `configs/` directory
- [ ] Verify no live SSH keys in `configs/ssh/`
- [ ] Check Overleaf directory for actual certificates

### 3. .gitignore Enhancement (Recommended)

Add these additional patterns to `.gitignore`:

```gitignore
# Additional secret patterns
*secret*
*SECRET*
*token*
*TOKEN*
*.env.local
*.env.production

# SSH key patterns
id_rsa*
id_ed25519*
id_ecdsa*

# Additional certificate patterns
fullchain.pem
privkey.pem
*authkey*
```

### 4. Test Git Status

- [ ] Run `git status` in wsl-backup/
- [ ] Verify no unexpected files are staged
- [ ] Check `git status --ignored` to see what's properly excluded

```bash
cd wsl-backup/
git status
git status --ignored
```

### 5. Test .gitignore Effectiveness

- [ ] Create test secret files and verify they're ignored:

```bash
# Test in wsl-backup/
touch configs/overleaf/test.key
touch configs/overleaf/test.pem
touch configs/.env
touch configs/ssh/id_rsa

git status
# Expected: None of these should appear in untracked files

# Cleanup
rm configs/overleaf/test.key configs/overleaf/test.pem configs/.env configs/ssh/id_rsa
```

---

## 🔍 Security Patterns to Search For

### Critical Patterns (MUST NOT be in repo)

Run these searches before publishing:

```bash
# Search for private keys
grep -r "BEGIN PRIVATE KEY" configs*/ || echo "✓ No private keys found"
grep -r "BEGIN RSA PRIVATE KEY" configs*/ || echo "✓ No RSA keys found"

# Search for passwords
grep -ri "password=" configs*/ || echo "✓ No passwords found"
grep -ri "passwd=" configs*/ || echo "✓ No passwords found"

# Search for tokens
grep -ri "token=" configs*/ || echo "✓ No tokens found"
grep -ri "api_key=" configs*/ || echo "✓ No API keys found"

# Search for email addresses (review each)
grep -r "@" configs*/ --include="*.env" --include="*.conf" || echo "✓ No emails in config files"
```

---

## 📋 File-Specific Checks

### Overleaf Configurations

- [ ] **overleaf.rc** - Should contain only hostnames/ports, no secrets
- [ ] **nginx.conf** - Should be generic, no hardcoded domains/IPs
- [ ] **variables.env** - MUST be gitignored if contains secrets
- [ ] **SSL certificates** - MUST NOT be committed (gitignored)

### Windows Configurations

- [ ] **keyboard-layout.reg** - Safe (only Scancode Map)
- [ ] **wsl-bridge.ps1** - Check for hardcoded IPs/tokens
- [ ] **PowerToys settings** - Safe (keyboard mappings, layouts)
- [ ] **system-info.txt** - Review for sensitive machine info

### Shell Configurations

- [ ] **.zshrc** - Check for exported secrets/tokens
- [ ] **.p10k.zsh** - Safe (theme configuration)
- [ ] **Git config** - Gitignored (may contain email)

---

## 🚀 Final Pre-Publish Steps

### 1. Clean Working Directory

```bash
# Remove any temporary or backup files
find . -name "*.bak" -o -name "*.tmp" -o -name "*.old" -delete

# Remove system files
find . -name ".DS_Store" -o -name "Thumbs.db" -delete
```

### 2. Update Documentation

- [ ] README.md has clear usage instructions
- [ ] No sensitive examples in documentation
- [ ] Installation scripts are tested

### 3. Test Fresh Clone

```bash
# Simulate what others will see
cd /tmp
git clone <your-repo-url> test-clone
cd test-clone

# Verify structure
ls -la
cat .gitignore

# Check for any sensitive files
find . -name "*.key" -o -name "*.pem"
```

### 4. Final Git Commands

```bash
# Review what will be committed
git add -n .  # Dry run

# Add files
git add .

# Review staged changes
git status

# Commit
git commit -m "Initial commit: WSL development environment backup"

# Push to GitHub
git push origin main
```

---

## ✅ Sign-Off

**Validated by:** _______________
**Date:** _______________
**Status:** [ ] APPROVED for publication | [ ] REQUIRES FIXES

### Notes:
```
(Add any additional findings or concerns here)
```

---

## 📚 Reference: Current .gitignore Coverage

**Protected:**
- SSH keys (`configs*/ssh/`)
- SSL certificates (`*.crt`, `*.key`, `*.pem`)
- Git config (`configs*/git/.gitconfig`)
- Environment files (`*.env`)
- Credentials (`*credentials*`, `*password*`)
- Tailscale certs (`tailscale-certs/`, `*.ts.net.key`)
- GPG keys (`*.gpg`, `*.asc`)
- Large binaries (Neovim runtime, node_modules)

**Templates Allowed (explicitly):**
- `overleaf.rc.example`
- `nginx.conf.example`
- `wsl-bridge-template.ps1`
- All `README.md` files
