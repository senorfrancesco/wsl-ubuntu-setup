# Пошаговое руководство по установке WSL окружения разработчика

Детальная инструкция по развертыванию полного окружения разработчика в WSL Ubuntu с использованием готовых конфигурационных файлов из этого репозитория.

## Оглавление

1. [Предварительные требования](#предварительные-требования)
2. [Установка WSL2 с Ubuntu](#установка-wsl2-с-ubuntu)
3. [Первичная настройка Ubuntu](#первичная-настройка-ubuntu)
4. [Клонирование репозитория с бэкапом](#клонирование-репозитория-с-бэкапом)
5. [Установка базовых пакетов](#установка-базовых-пакетов)
6. [Установка языковых окружений](#установка-языковых-окружений)
7. [Восстановление конфигурационных файлов](#восстановление-конфигурационных-файлов)
8. [Настройка Neovim](#настройка-neovim)
9. [Настройка терминала (Alacritty)](#настройка-терминала-alacritty)
10. [Настройка Windows (PowerToys, реестр)](#настройка-windows-powertoys-реестр)
11. [Установка Overleaf (опционально)](#установка-overleaf-опционально)
12. [Проверка работоспособности](#проверка-работоспособности)
13. [Решение проблем](#решение-проблем)

---

## Предварительные требования

### Системные требования

- **ОС:** Windows 10 версия 2004+ (Build 19041+) или Windows 11
- **Архитектура:** x64 или ARM64
- **RAM:** Минимум 4GB (рекомендуется 8GB+)
- **Диск:** Минимум 20GB свободного места
- **Виртуализация:** Включена в BIOS/UEFI

### Проверка версии Windows

Откройте PowerShell и выполните:

```powershell
winver
```

Убедитесь что версия >= 2004 (Build 19041).

### Проверка виртуализации

```powershell
systeminfo | findstr /C:"Hyper-V"
```

Должно быть: `Hyper-V Requirements: A hypervisor has been detected.`

Если виртуализация отключена - включите её в BIOS/UEFI (обычно называется Intel VT-x или AMD-V).

---

## Установка WSL2 с Ubuntu

### Вариант 1: Автоматическая установка (рекомендуется)

Откройте PowerShell **от имени Администратора** и выполните:

```powershell
# Установка WSL2 с Ubuntu (по умолчанию)
wsl --install

# Или явно указать Ubuntu
wsl --install -d Ubuntu
```

Эта команда:
1. Включит необходимые компоненты Windows (WSL, Virtual Machine Platform)
2. Установит WSL2
3. Скачает и установит Ubuntu
4. **Перезагрузит компьютер** (обязательно!)

### Вариант 2: Ручная установка

Если автоматическая установка не работает:

**Шаг 1: Включить WSL**
```powershell
dism.exe /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart
```

**Шаг 2: Включить Virtual Machine Platform**
```powershell
dism.exe /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart
```

**Шаг 3: Перезагрузить Windows**

**Шаг 4: Скачать и установить WSL2 kernel update**
Скачайте с: https://aka.ms/wsl2kernel

**Шаг 5: Установить WSL2 по умолчанию**
```powershell
wsl --set-default-version 2
```

**Шаг 6: Установить Ubuntu из Microsoft Store**
- Откройте Microsoft Store
- Найдите "Ubuntu" или "Ubuntu 22.04 LTS"
- Нажмите "Установить"

### После установки Ubuntu

При первом запуске Ubuntu попросит создать пользователя:

```
Enter new UNIX username: ваш_логин
New password: ваш_пароль
Retype new password: ваш_пароль
```

**Важно:** Запомните этот пароль - он нужен для `sudo`!

### Проверка установки

```powershell
# Список установленных дистрибутивов
wsl --list --verbose

# Должно быть примерно так:
# NAME      STATE           VERSION
# * Ubuntu    Running         2
```

---

## Первичная настройка Ubuntu

Запустите Ubuntu и выполните базовую настройку.

### Обновление системы

```bash
# Обновление списка пакетов
sudo apt update

# Обновление установленных пакетов
sudo apt upgrade -y

# Очистка старых пакетов
sudo apt autoremove -y
```

### Установка необходимых утилит

```bash
# Базовые утилиты
sudo apt install -y \
    ca-certificates \
    gnupg \
    lsb-release \
    software-properties-common
```

### Настройка часового пояса

```bash
# Установка часового пояса (например, Москва)
sudo timedatectl set-timezone Europe/Moscow

# Или интерактивно:
sudo dpkg-reconfigure tzdata
```

---

## Клонирование репозитория с бэкапом

### Вариант 1: Клонирование из Git (если репозиторий на GitHub)

```bash
# Установка Git (если еще не установлен)
sudo apt install -y git

# Клонирование репозитория
cd ~
git clone https://github.com/ваш_аккаунт/wsl-dotfiles-backup.git

# Или по SSH (если настроены ключи)
git clone git@github.com:ваш_аккаунт/wsl-dotfiles-backup.git
```

### Вариант 2: Копирование из Windows

Если репозиторий находится в Windows:

```bash
# Найти Windows диск (обычно /mnt/c/)
ls /mnt/c/

# Копирование из Windows директории
cp -r /mnt/d/DIPLOM/proj/agent-navigator-pro/wsl-backup ~/wsl-dotfiles-backup

# Переход в директорию
cd ~/wsl-dotfiles-backup
```

### Проверка содержимого

```bash
# Проверка структуры
ls -la

# Должно быть:
# - configs/ или configs_YYYYMMDD_HHMMSS/
# - scripts/
# - docs/
# - README.md
```

---

## Установка базовых пакетов

Используем готовый скрипт для установки всех необходимых пакетов.

### Запуск скрипта install-packages.sh

```bash
cd ~/wsl-dotfiles-backup

# Сделать скрипт исполняемым
chmod +x scripts/install-packages.sh

# Запустить установку
./scripts/install-packages.sh
```

### Что будет установлено

**Shell и утилиты:**
- `zsh` - Z Shell
- `git` - система контроля версий
- `tmux` - терминальный мультиплексор
- `curl`, `wget` - загрузка файлов

**Инструменты разработчика:**
- `gcc`, `make`, `build-essential` - компиляция
- `fzf` - fuzzy finder
- `ripgrep` - быстрый поиск
- `bat` - улучшенный cat
- `htop` - монитор системы

**Oh-My-Zsh:**
- Фреймворк для zsh с плагинами и темами
- Тема Powerlevel10k (будет установлена при восстановлении конфигов)

### Переключение на Zsh

```bash
# Сделать Zsh шеллом по умолчанию
chsh -s $(which zsh)

# Выйти и зайти заново для применения
exit
# Откройте Ubuntu снова
```

При первом запуске Zsh спросит о конфигурации - выберите `q` (quit), так как мы восстановим конфигурацию из бэкапа.

---

## Установка языковых окружений

Используем готовый скрипт для установки Python, Go, Rust, Node.js и LSP серверов.

### Запуск скрипта install-languages.sh

```bash
cd ~/wsl-dotfiles-backup

# Сделать скрипт исполняемым
chmod +x scripts/install-languages.sh

# Запустить установку
./scripts/install-languages.sh
```

**Внимание:** Этот процесс может занять 30-60 минут, особенно компиляция Python 3.13!

### Что будет установлено

**Python 3.13:**
- Компиляция из исходников в `~/.python3.13/`
- Установка pip
- Создание алиасов

**Go 1.24.4:**
- Скачивание официального архива
- Установка в `/usr/local/go/`
- Настройка PATH

**Rust:**
- Установка через rustup
- Компилятор rustc и cargo
- Установка в `~/.cargo/`

**Node.js (LTS):**
- Установка через NVM
- Последняя LTS версия
- npm глобальные пакеты

**LSP серверы для Neovim:**
- `pyright` - Python LSP
- `typescript-language-server` - TypeScript/JavaScript LSP
- `gopls` - Go LSP
- `rust-analyzer` - Rust LSP

### Применение изменений PATH

После установки:

```bash
# Перезагрузить shell
source ~/.zshrc

# Проверка установки
python3.13 --version
go version
rustc --version
node --version
npm --version
```

---

## Восстановление конфигурационных файлов

Применяем готовые конфигурационные файлы из бэкапа.

### Запуск скрипта restore.sh

```bash
cd ~/wsl-dotfiles-backup

# Сделать скрипт исполняемым
chmod +x scripts/restore.sh

# Запустить восстановление
./scripts/restore.sh
```

### Что будет восстановлено

**Shell конфигурация:**
- `~/.zshrc` - основной конфиг zsh
- `~/.p10k.zsh` - тема Powerlevel10k
- `~/.config/zsh/*.zsh` - кастомные алиасы и переменные

**Terminal:**
- `~/.config/alacritty/alacritty.toml` - конфиг терминала
- Темы оформления

**Editors:**
- `~/.config/nvim/` - конфигурация Neovim
- `~/.config/tmux/` - конфигурация tmux

**Git (если был в бэкапе):**
- `~/.gitconfig` - настройки Git

### Применение конфигурации Zsh

```bash
# Перезагрузить zsh
source ~/.zshrc

# При первом запуске Powerlevel10k запустит мастер настройки
# Пройдите его или нажмите 'q' чтобы использовать сохраненные настройки
```

---

## Настройка Neovim

### Проверка установки Neovim

Если Neovim был установлен кастомно в `~/.soft/nvim/`:

```bash
# Проверка версии
nvim --version

# Должно быть >= 0.9.0 для корректной работы LSP
```

Если Neovim не установлен, установите его:

```bash
# Установка через apt (может быть старая версия)
sudo apt install -y neovim

# Или скачайте последнюю версию:
cd ~/.soft
curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux64.tar.gz
tar xzf nvim-linux64.tar.gz
mv nvim-linux64 nvim

# Добавьте в PATH (уже в .zshrc если восстановили конфиги)
export PATH="$HOME/.soft/nvim/bin:$PATH"
```

### Установка плагинов Neovim

Конфигурация использует пакетный менеджер (например, Packer или lazy.nvim).

**Для Packer:**

```bash
# Запустить Neovim
nvim

# В командном режиме (:) выполнить:
:PackerSync

# Дождаться установки всех плагинов
# Выйти: :q
```

**Для lazy.nvim:**

```bash
nvim

# Плагины установятся автоматически при первом запуске
# Или вручную:
:Lazy sync
```

### Проверка работы LSP

Откройте файл на Python/JavaScript/Go:

```bash
nvim test.py
```

В файле должна работать:
- Подсветка синтаксиса
- Автодополнение
- Диагностика ошибок
- Go to definition (gd)

Проверка доступности LSP:

```vim
:LspInfo
```

Должны быть подключены соответствующие LSP серверы.

---

## Настройка терминала (Alacritty)

Alacritty - быстрый GPU-ускоренный терминал для Windows.

### Установка Alacritty на Windows

1. Скачайте с: https://github.com/alacritty/alacritty/releases
2. Установите или распакуйте в удобное место
3. (Опционально) Добавьте в PATH

### Применение конфигурации

Конфигурация Alacritty была восстановлена в `~/.config/alacritty/alacritty.toml`.

Скопируйте её в Windows:

**Из WSL:**
```bash
# Создать директорию в Windows
mkdir -p /mnt/c/Users/ВАШ_ЮЗЕР/AppData/Roaming/alacritty

# Скопировать конфиг
cp ~/.config/alacritty/alacritty.toml /mnt/c/Users/ВАШ_ЮЗЕР/AppData/Roaming/alacritty/

# Скопировать темы
cp -r ~/.config/alacritty/themes /mnt/c/Users/ВАШ_ЮЗЕР/AppData/Roaming/alacritty/
```

**Или из Windows:**
```powershell
# Скопировать из WSL в Windows
wsl -- cp ~/.config/alacritty/alacritty.toml /mnt/c/Users/$env:USERNAME/AppData/Roaming/alacritty/
```

### Настройка запуска WSL в Alacritty

Откройте `alacritty.toml` и убедитесь что указана правильная команда:

```toml
[shell]
program = "wsl.exe"
args = ["~"]
```

Перезапустите Alacritty - теперь он будет открывать WSL с вашими настройками zsh и темой!

---

## Настройка Windows (PowerToys, реестр)

Применяем Windows конфигурации из бэкапа.

### Восстановление PowerToys настроек

Если PowerToys не установлен:

1. Скачайте с: https://github.com/microsoft/PowerToys/releases
2. Установите PowerToys
3. Запустите его

**Применение настроек:**

```powershell
# Из PowerShell

# Найти бэкап
cd D:\DIPLOM\proj\agent-navigator-pro\wsl-backup\configs_*\windows

# Скопировать настройки
Copy-Item powertoys-settings.json $env:LOCALAPPDATA\Microsoft\PowerToys\

# Скопировать Keyboard Manager
Copy-Item -Recurse powertoys-keyboard-manager $env:LOCALAPPDATA\Microsoft\PowerToys\

# Перезапустить PowerToys
Stop-Process -Name PowerToys -Force -ErrorAction SilentlyContinue
Start-Process "$env:LOCALAPPDATA\PowerToys\PowerToys.exe"
```

### Применение настроек реестра (Caps Lock → Ctrl)

**Внимание:** Изменение реестра требует осторожности!

```powershell
# Из PowerShell от Администратора

cd D:\DIPLOM\proj\agent-navigator-pro\wsl-backup\configs_*\windows

# Просмотреть содержимое .reg файла
Get-Content keyboard-layout.reg

# Применить (двойной клик или):
reg import keyboard-layout.reg

# ПЕРЕЗАГРУЗИТЬ компьютер для применения!
```

### Настройка WSL Bridge для локального доступа к Overleaf

Если планируете использовать Overleaf:

```powershell
# Скопировать скрипт на рабочий стол
Copy-Item wsl-bridge.ps1 $env:USERPROFILE\Desktop\

# Создать ярлык с запуском от Администратора
# (Вручную: ПКМ на wsl-bridge.ps1 → Создать ярлык → Свойства → Дополнительно → Запуск от имени администратора)
```

---

## Установка Overleaf (опционально)

Если нужен локальный Overleaf с Tailscale SSL.

### Шаг 1: Установка Docker в WSL

```bash
# Используйте официальное руководство:
# https://docs.docker.com/engine/install/ubuntu/

# Или краткая версия:
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# Добавить пользователя в группу docker
sudo usermod -aG docker $USER

# Выйти и зайти заново для применения
exit
# Откройте Ubuntu снова

# Запуск Docker
sudo service docker start

# Проверка
docker --version
docker ps
```

### Шаг 2: Настройка Tailscale

```bash
cd ~/wsl-dotfiles-backup

# Сделать скрипт исполняемым
chmod +x scripts/setup-tailscale.sh

# Запустить установку и настройку Tailscale
./scripts/setup-tailscale.sh
```

Скрипт:
1. Установит Tailscale
2. Выполнит авторизацию (откроет браузер)
3. Сгенерирует SSL сертификаты
4. Сохранит их в `~/tailscale-certs/`

### Шаг 3: Установка Overleaf

```bash
cd ~/wsl-dotfiles-backup

# Сделать скрипт исполняемым
chmod +x scripts/install-overleaf.sh

# Запустить установку
./scripts/install-overleaf.sh
```

Скрипт:
1. Клонирует Overleaf Toolkit
2. Применит готовые конфигурационные файлы
3. Настроит SSL сертификаты (интерактивно)
4. Добавит ZSH алиасы для управления

### Шаг 4: Запуск Overleaf

```bash
# Применить ZSH алиасы
source ~/.zshrc

# Запустить Overleaf
overleaf-up

# Проверить логи
overleaf-logs

# Открыть в браузере
# https://<ваша-машина>.ts.net/launchpad
```

Подробная документация: `docs/OVERLEAF_SETUP.md`

---

## Проверка работоспособности

### Checklist финальной проверки

**Shell и утилиты:**
```bash
# Zsh с темой Powerlevel10k
echo $SHELL
# Должно быть: /usr/bin/zsh

# Проверка темы (должна быть красивая строка приглашения)
# Алиасы
alias | grep bat
# Должен быть: bat='batcat'
```

**Языковые окружения:**
```bash
# Python 3.13
python3.13 --version

# Go
go version

# Rust
rustc --version

# Node.js
node --version
npm --version
```

**LSP серверы:**
```bash
# Проверка наличия
which pyright
which typescript-language-server
which gopls
which rust-analyzer
```

**Neovim:**
```bash
# Запустить Neovim
nvim

# Проверить плагины
:checkhealth

# Проверить LSP
:LspInfo
```

**Tmux:**
```bash
# Запустить tmux
tmux

# Проверить конфигурацию (должны работать кастомные бинды)
# Выход: Ctrl+B, затем d
```

**Git:**
```bash
# Проверить конфигурацию
git config --list

# Должны быть: user.name, user.email (если были в бэкапе)
```

**Docker (если установлен):**
```bash
# Проверка версии
docker --version

# Проверка работы
docker run hello-world
```

**Overleaf (если установлен):**
```bash
# Проверка статуса
overleaf-status

# Должны быть контейнеры в состоянии "Up"
```

---

## Решение проблем

### Проблема: Zsh не применяет тему Powerlevel10k

**Решение:**

```bash
# Переустановить Powerlevel10k
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git ~/.oh-my-zsh/custom/themes/powerlevel10k

# Запустить мастер настройки
p10k configure

# Или использовать сохраненную конфигурацию
source ~/.p10k.zsh
```

### Проблема: LSP не работает в Neovim

**Проверка:**

```bash
# Проверить наличие LSP серверов
which pyright
which gopls

# Проверить логи Neovim
nvim
:messages
```

**Решение:**

```bash
# Переустановить LSP серверы
npm install -g pyright typescript-language-server
go install golang.org/x/tools/gopls@latest
```

### Проблема: Docker не запускается в WSL

**Решение:**

```bash
# Проверить статус
sudo service docker status

# Запустить вручную
sudo service docker start

# Добавить в автозапуск (в ~/.zshrc уже должно быть)
echo 'if ! service docker status > /dev/null 2>&1; then
    sudo service docker start > /dev/null 2>&1
fi' >> ~/.zshrc
```

### Проблема: WSL медленно работает

**Оптимизация:**

Создайте файл `.wslconfig` в Windows:

```powershell
# C:\Users\ВАШ_ЮЗЕР\.wslconfig

[wsl2]
memory=8GB
processors=4
swap=2GB
localhostForwarding=true
```

Перезапустите WSL:

```powershell
wsl --shutdown
wsl
```

### Проблема: Не работает копирование буфера обмена

**Решение для Neovim:**

```bash
# Установить win32yank
curl -sLo /tmp/win32yank.zip https://github.com/equalsraf/win32yank/releases/download/v0.0.4/win32yank-x64.zip
unzip -p /tmp/win32yank.zip win32yank.exe > /tmp/win32yank.exe
chmod +x /tmp/win32yank.exe
sudo mv /tmp/win32yank.exe /usr/local/bin/

# Проверка в Neovim
nvim
:checkhealth clipboard
```

### Проблема: Alacritty не находит шрифты

**Решение:**

1. Установите Nerd Font на Windows: https://www.nerdfonts.com/
2. Рекомендуемые: MesloLGS NF, FiraCode Nerd Font
3. Укажите в `alacritty.toml`:

```toml
[font]
normal = { family = "MesloLGS NF" }
size = 11.0
```

---

## Дополнительные ресурсы

### Документация проекта

- **README.md** - Обзор и быстрый старт
- **docs/OVERLEAF_SETUP.md** - Детальная настройка Overleaf
- **docs/TROUBLESHOOTING.md** - Решение типичных проблем

### Официальная документация

- **WSL:** https://learn.microsoft.com/en-us/windows/wsl/
- **Oh-My-Zsh:** https://ohmyz.sh/
- **Neovim:** https://neovim.io/doc/
- **Tmux:** https://github.com/tmux/tmux/wiki
- **Alacritty:** https://alacritty.org/
- **PowerToys:** https://learn.microsoft.com/en-us/windows/powertoys/

### Полезные команды WSL

```powershell
# Из Windows PowerShell:

# Список дистрибутивов
wsl --list --verbose

# Запуск конкретного дистрибутива
wsl -d Ubuntu

# Остановка WSL
wsl --shutdown

# Экспорт дистрибутива в .tar
wsl --export Ubuntu D:\backup\ubuntu.tar

# Импорт дистрибутива
wsl --import Ubuntu D:\WSL\Ubuntu D:\backup\ubuntu.tar

# Удаление дистрибутива
wsl --unregister Ubuntu
```

---

## Заключение

Поздравляем! Вы успешно развернули полное окружение разработчика в WSL с:

✅ **Современным shell** (Zsh + Oh-My-Zsh + Powerlevel10k)
✅ **Языковыми окружениями** (Python 3.13, Go, Rust, Node.js)
✅ **Редактором с LSP** (Neovim с автодополнением)
✅ **Терминальным мультиплексором** (Tmux)
✅ **Быстрым терминалом** (Alacritty)
✅ **Windows интеграцией** (PowerToys, горячие клавиши)
✅ **Локальным LaTeX сервером** (Overleaf - опционально)

### Следующие шаги

1. **Настройте Git:**
   ```bash
   git config --global user.name "Ваше Имя"
   git config --global user.email "your@email.com"
   ```

2. **Создайте SSH ключ для GitHub:**
   ```bash
   ssh-keygen -t ed25519 -C "your@email.com"
   cat ~/.ssh/id_ed25519.pub
   # Добавьте вывод в GitHub: Settings → SSH Keys
   ```

3. **Персонализируйте конфигурацию:**
   - Измените алиасы в `~/.config/zsh/aliases.zsh`
   - Настройте переменные в `~/.config/zsh/env.zsh`
   - Кастомизируйте Neovim в `~/.config/nvim/`

4. **Изучите документацию:**
   - Все возможности Neovim LSP
   - Продвинутое использование Tmux
   - Настройка Overleaf для совместной работы

Удачной разработки! 🚀
