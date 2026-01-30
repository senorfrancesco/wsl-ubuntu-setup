# ⚡ Быстрый старт - Настройка WSL Ubuntu

**Получите полное окружение разработки менее чем за 10 минут!**

Это самый быстрый путь от нуля до полностью настроенной рабочей станции разработчика WSL Ubuntu.

---

### 📖 Выбор языка / Language Selection

**🇷🇺 Русский** | [🇬🇧 English](QUICKSTART.md)

---

## 📋 Проверка предварительных требований (2 минуты)

Перед началом убедитесь, что у вас есть:

### ✅ Совместимость с Windows 10/11

1. Нажмите `Win + R`, введите `winver`, нажмите Enter
2. Проверьте версию: **Должна быть Build 19041 или выше**

Если ваш build ниже, сначала обновите Windows.

### ✅ Права администратора

Вам нужны права администратора для установки WSL. Клик правой кнопкой на PowerShell → "Запуск от имени администратора" должен работать.

### ✅ 20GB свободного места на диске

Откройте Проводник → Этот компьютер → Проверьте, что на диске C: есть минимум 20GB свободного места.

### ✅ Стабильное интернет-соединение

Вам нужно будет скачать ~2-3GB пакетов и инструментов.

---

## 🚀 Установка (5-7 минут для минимальной, 45 минут для полной)

### Шаг 1: Установите WSL2 с Ubuntu (3 минуты)

**Откройте PowerShell от имени Администратора:**

```powershell
wsl --install -d Ubuntu
```

**Дождитесь завершения установки, затем перезагрузите компьютер.**

---

### Шаг 2: Первый запуск - Создание пользователя (1 минута)

После перезагрузки запустите **Ubuntu** из меню Пуск.

Вы увидите:

```
Enter new UNIX username: ваше_имя_пользователя
New password: ********
Retype new password: ********
```

**Запомните этот пароль!** Он понадобится для команд `sudo`.

---

### Шаг 3: Начальное обновление (2 минуты)

Находясь в Ubuntu, выполните:

```bash
sudo apt update && sudo apt upgrade -y
```

Введите пароль когда потребуется.

---

### Шаг 4: Клонируйте этот репозиторий (1 минута)

```bash
cd ~
git clone https://github.com/YOUR-USERNAME/wsl-ubuntu-setup.git
cd wsl-ubuntu-setup
```

**Примечание:** Замените `YOUR-USERNAME` на актуальное имя пользователя/организации GitHub, где живёт этот репозиторий.

---

### Шаг 5: Запустите автоматическую установку (Выберите вашу скорость)

Сделайте скрипт исполняемым:

```bash
chmod +x setup.sh
```

Теперь выберите один из вариантов:

#### ⚡ Вариант A: Минимальная установка (5 минут) - Рекомендуется для новичков

```bash
./setup.sh --minimal
```

**Установит:**
- ✅ Zsh с Oh-My-Zsh + тема Powerlevel10k
- ✅ Современные CLI-инструменты (fzf, ripgrep, bat, fd, tmux)
- ✅ Все конфигурационные файлы
- ✅ Настройку Git

**Пропустит:**
- ⏭️ Языковые окружения (Python, Go, Rust, Node.js)
- ⏭️ LSP-серверы
- ⏭️ Docker, PostgreSQL

**Время:** ~5-7 минут
**Подходит для:** Быстрой настройки shell, знакомства с setup

---

#### 🔧 Вариант B: Установка для разработчика (40 минут) - Рекомендуется для разработчиков

```bash
./setup.sh
```

Когда появится меню, нажмите **`D`** (Developer installation).

**Установит:**
- ✅ Всё из минимальной установки
- ✅ Python 3.13 (компиляция из исходников)
- ✅ Go 1.22, Rust, Node.js LTS
- ✅ Все LSP-серверы (pyright, gopls, rust-analyzer, typescript-ls)
- ✅ Менеджер плагинов Neovim

**Пропустит:**
- ⏭️ Docker, PostgreSQL

**Время:** ~40 минут
**Подходит для:** Большинства разработчиков

---

#### 🚀 Вариант C: Полная установка (50 минут) - Всё включено

```bash
./setup.sh --auto
```

**Установит:**
- ✅ Всё из установки для разработчика
- ✅ Docker + Docker Compose
- ✅ PostgreSQL 17
- ✅ win32yank (интеграция буфера обмена)

**Время:** ~45-50 минут
**Подходит для:** Полной настройки рабочей станции

---

### Шаг 6: Перезагрузите shell

После завершения установки:

```bash
exec zsh
```

Вы должны увидеть красивое новое приглашение с темой Powerlevel10k!

Если появится мастер настройки Powerlevel10k:
- Отвечайте на вопросы о ваших предпочтениях
- Или нажмите `q` чтобы использовать сохранённые настройки по умолчанию

---

## ✅ Проверка установки

### Проверка shell

```bash
echo $SHELL
# Должен вывести: /usr/bin/zsh
```

### Проверка языков (если были установлены)

```bash
python3.13 --version
go version
rustc --version
node --version
```

### Проверка инструментов

```bash
# Fuzzy finder
fzf --version

# Быстрый поиск
rg --version

# Улучшенный cat
bat --version

# Мультиплексор
tmux -V
```

### Проверка Neovim (если конфиги были установлены)

```bash
nvim --version
```

Затем откройте Neovim:

```bash
nvim
```

Если вы установили вариант для разработчика/полный, выполните внутри Neovim:

```vim
:PackerSync
```

Это установит все плагины Neovim.

---

## 🎯 Что делать дальше

### 1. Настройте Git (2 минуты)

```bash
git config --global user.name "Ваше Имя"
git config --global user.email "your.email@example.com"
```

### 2. Сгенерируйте SSH-ключ для GitHub (3 минуты)

```bash
ssh-keygen -t ed25519 -C "your.email@example.com"
```

Нажмите Enter чтобы принять значения по умолчанию.

Покажите ваш публичный ключ:

```bash
cat ~/.ssh/id_ed25519.pub
```

Скопируйте вывод и добавьте на GitHub:
**GitHub** → **Settings** → **SSH and GPG keys** → **New SSH key**

### 3. Скопируйте конфиг Alacritty в Windows (Опционально, 1 минута)

Если вы хотите использовать терминал Alacritty на Windows:

```bash
# Замените YOUR_USERNAME на ваше имя пользователя Windows
mkdir -p /mnt/c/Users/YOUR_USERNAME/AppData/Roaming/alacritty

cp ~/.config/alacritty/alacritty.toml \
   /mnt/c/Users/YOUR_USERNAME/AppData/Roaming/alacritty/

cp -r ~/.config/alacritty/themes \
      /mnt/c/Users/YOUR_USERNAME/AppData/Roaming/alacritty/
```

Скачайте Alacritty для Windows: https://github.com/alacritty/alacritty/releases

### 4. Изучите ваши новые инструменты

**Fuzzy file finder:**
```bash
# Нажмите Ctrl+T для поиска файлов
# Нажмите Ctrl+R для поиска в истории команд
```

**Tmux (терминальный мультиплексор):**
```bash
tmux
# Префикс: Ctrl+B
# Горизонтальный split: Ctrl+B затем "
# Вертикальный split: Ctrl+B затем %
# Переключение между панелями: Ctrl+B затем стрелки
# Отсоединиться: Ctrl+B затем d
```

**Neovim:**
```bash
nvim filename.py
# Основные команды:
# :w = сохранить
# :q = выйти
# :wq = сохранить и выйти
# i = режим вставки
# Esc = нормальный режим
# dd = удалить строку
# u = отменить
```

---

## 🔧 Частые проблемы новичков

### Проблема: "zsh: command not found: python3.13"

**Решение:** Перезагрузите конфигурацию shell:

```bash
source ~/.zshrc
```

Или перезапустите терминал:

```bash
exec zsh
```

---

### Проблема: "permission denied" при запуске setup.sh

**Решение:** Сделайте его исполняемым:

```bash
chmod +x setup.sh
```

---

### Проблема: Приглашение Powerlevel10k выглядит сломанным (странные символы)

**Решение:** Установите Nerd Font.

1. Скачайте MesloLGS NF с: https://github.com/romkatv/powerlevel10k#fonts
2. Установите все 4 файла `.ttf` на Windows
3. Установите шрифт терминала на "MesloLGS NF"

Если используете Windows Terminal, отредактируйте settings.json:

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

### Проблема: "Error: cannot connect to Docker daemon"

**Решение:** Сервис Docker не запущен:

```bash
sudo service docker start
```

Для автозапуска Docker, добавьте в `~/.zshrc`:

```bash
# Автозапуск Docker
if ! service docker status > /dev/null 2>&1; then
    sudo service docker start > /dev/null 2>&1
fi
```

---

### Проблема: LSP не работает в Neovim

**Решение:**

1. Проверьте что LSP-серверы установлены:
   ```bash
   which pyright
   which gopls
   ```

2. Откройте Neovim и проверьте статус LSP:
   ```vim
   :LspInfo
   ```

3. Если отсутствуют, переустановите LSP-серверы:
   ```bash
   cd ~/wsl-ubuntu-setup
   ./scripts/install-languages.sh
   ```

---

## 📚 Следующие шаги - Узнайте больше

Теперь когда у вас рабочая установка:

- **[README.ru.md](../README.ru.md)** - Полный обзор возможностей
- **[INSTALL.md](INSTALL.md)** - Детальное объяснение каждого компонента
- **[OVERLEAF_SETUP.md](OVERLEAF_SETUP.md)** - Настройка локального LaTeX-редактора
- **[TROUBLESHOOTING.md](TROUBLESHOOTING.md)** - Больше решений проблем

---

## 💡 Профессиональные советы

### Алиасы для быстрой навигации

Добавьте в `~/.config/zsh/aliases.zsh`:

```bash
alias work="cd ~/projects"
alias dotfiles="cd ~/wsl-ubuntu-setup"
```

Затем перезагрузите:

```bash
source ~/.zshrc
```

### Используйте `bat` вместо `cat`

Уже настроен алиас! Просто используйте:

```bash
bat filename.py
```

Автоматическая подсветка синтаксиса.

### Используйте `fd` вместо `find`

```bash
fd "*.py"  # Найти все Python файлы
```

### Быстрый Git Status

Уже настроен алиас:

```bash
git st  # То же что и git status
```

---

## 🎉 Вы готовы к работе!

Теперь у вас профессиональное окружение разработки WSL Ubuntu.

**Приятного кодинга!** 🚀

---

<div align="center">

### 📖 Выбор языка / Language Selection

**🇷🇺 Русский** | [🇬🇧 English](QUICKSTART.md)

[⬆ Вернуться к началу](#-быстрый-старт---настройка-wsl-ubuntu)

[📖 Главная README](../README.ru.md) • [📚 Полное руководство](INSTALL.md) • [🐛 Решение проблем](TROUBLESHOOTING.md)

</div>
