# Решение типичных проблем WSL окружения

Руководство по диагностике и устранению наиболее распространенных проблем при работе с WSL окружением разработчика.

## Оглавление

1. [Проблемы с WSL](#проблемы-с-wsl)
2. [Проблемы с Zsh и Oh-My-Zsh](#проблемы-с-zsh-и-oh-my-zsh)
3. [Проблемы с Neovim](#проблемы-с-neovim)
4. [Проблемы с LSP серверами](#проблемы-с-lsp-серверами)
5. [Проблемы с Tmux](#проблемы-с-tmux)
6. [Проблемы с Docker](#проблемы-с-docker)
7. [Проблемы с Tailscale](#проблемы-с-tailscale)
8. [Проблемы с Overleaf](#проблемы-с-overleaf)
9. [Проблемы с производительностью](#проблемы-с-производительностью)
10. [Проблемы с сетью](#проблемы-с-сетью)

---

## Проблемы с WSL

### WSL не запускается после установки

**Симптомы:**
- Ошибка при запуске: "The WSL optional component is not enabled"
- WSL не найден в системе

**Решение:**

```powershell
# 1. Включить компоненты Windows (от Администратора)
dism.exe /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart
dism.exe /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart

# 2. Перезагрузить компьютер
shutdown /r /t 0

# 3. Установить WSL2 kernel
# Скачать: https://aka.ms/wsl2kernel

# 4. Установить WSL2 по умолчанию
wsl --set-default-version 2
```

### WSL медленно запускается

**Причины:**
- Антивирус сканирует файлы WSL
- Включен Windows Defender для WSL директорий
- Недостаточно ресурсов

**Решение:**

**1. Исключить WSL из Windows Defender:**

```powershell
# От Администратора
Add-MpPreference -ExclusionPath "C:\Users\$env:USERNAME\AppData\Local\Packages\CanonicalGroupLimited*"
Add-MpPreference -ExclusionProcess "wsl.exe"
Add-MpPreference -ExclusionProcess "wslhost.exe"
```

**2. Оптимизировать ресурсы (.wslconfig):**

Создайте `C:\Users\ВАШ_ЮЗЕР\.wslconfig`:

```ini
[wsl2]
# Память
memory=8GB

# Процессоры
processors=4

# Swap
swap=2GB

# Отключить страничный файл (если достаточно RAM)
# swap=0
# pageReporting=false

# Сеть
localhostForwarding=true
```

Перезапустите WSL:

```powershell
wsl --shutdown
wsl
```

### IP адрес WSL постоянно меняется

**Проблема:** После перезагрузки Windows IP WSL изменяется.

**Решение для Overleaf (wsl-bridge.ps1):**

Используйте динамический скрипт:

```powershell
# wsl-bridge.ps1 автоматически получает текущий IP
$wslIP = (wsl -- ip addr show eth0 | Select-String '^\s*inet\s+(\d+\.\d+\.\d+\.\d+)').Matches.Groups[1].Value

netsh interface portproxy delete v4tov4 listenport=443 listenaddress=127.0.0.1
netsh interface portproxy add v4tov4 listenport=443 listenaddress=127.0.0.1 connectport=443 connectaddress=$wslIP
```

**Альтернатива:** Использовать Tailscale (статический IP в VPN).

### WSL занимает много места на диске

**Проблема:** Файл `ext4.vhdx` разрастается и не уменьшается.

**Решение:**

```powershell
# 1. Остановить WSL
wsl --shutdown

# 2. Найти расположение VHDX
Get-ChildItem -Path "$env:LOCALAPPDATA\Packages" -Recurse -Filter ext4.vhdx

# 3. Оптимизировать VHDX (от Администратора)
# Замените путь на ваш
diskpart

# В diskpart:
select vdisk file="C:\Users\USERNAME\AppData\Local\Packages\...\ext4.vhdx"
attach vdisk readonly
compact vdisk
detach vdisk
exit

# 4. Запустить WSL
wsl
```

---

## Проблемы с Zsh и Oh-My-Zsh

### Тема Powerlevel10k не отображается

**Симптомы:**
- Вместо иконок - квадраты или вопросительные знаки
- Строка приглашения некрасивая

**Решение:**

**1. Установить Nerd Font на Windows:**

Скачайте и установите: https://www.nerdfonts.com/

Рекомендуемые:
- MesloLGS NF (рекомендуется Powerlevel10k)
- FiraCode Nerd Font
- JetBrainsMono Nerd Font

**2. Настроить терминал:**

**Windows Terminal:**
```json
{
  "profiles": {
    "defaults": {
      "font": {
        "face": "MesloLGS NF",
        "size": 11
      }
    }
  }
}
```

**Alacritty:**
```toml
[font]
normal = { family = "MesloLGS NF" }
size = 11.0
```

**3. Перезапустить терминал**

### Powerlevel10k мастер настройки не запускается

**Решение:**

```bash
# Запустить мастер вручную
p10k configure

# Или переустановить тему
rm -rf ~/.oh-my-zsh/custom/themes/powerlevel10k
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git ~/.oh-my-zsh/custom/themes/powerlevel10k

# Перезагрузить zsh
source ~/.zshrc
```

### Алиасы не работают

**Проблема:** Команды типа `bat` не найдены.

**Решение:**

```bash
# Проверить загрузку конфигов
echo $ZSH_CUSTOM

# Перезагрузить конфигурацию
source ~/.zshrc

# Проверить существование файла с алиасами
ls -la ~/.config/zsh/aliases.zsh

# Убедиться что файл подключен в .zshrc
grep "aliases.zsh" ~/.zshrc
```

### Медленная загрузка Zsh

**Решение:**

```bash
# Профилирование загрузки
zmodload zsh/zprof
source ~/.zshrc
zprof

# Отключить медленные плагины в .zshrc
# Например, закомментировать:
# plugins=(git docker docker-compose nvm)
# Оставить только необходимые
```

---

## Проблемы с Neovim

### Плагины не установились

**Симптомы:**
- Ошибки при запуске Neovim
- "Module not found"
- LSP не работает

**Решение для Packer:**

```bash
# Удалить кеш плагинов
rm -rf ~/.local/share/nvim
rm -rf ~/.cache/nvim

# Запустить Neovim
nvim

# Переустановить Packer
:PackerSync

# Перезапустить Neovim
```

**Решение для lazy.nvim:**

```bash
# Удалить директорию плагинов
rm -rf ~/.local/share/nvim/lazy

# Запустить Neovim (плагины установятся автоматически)
nvim

# Или вручную
:Lazy sync
```

### Копирование в буфер обмена не работает

**Проблема:** Текст скопированный в Neovim недоступен в Windows.

**Решение:**

```bash
# Установить win32yank
curl -sLo /tmp/win32yank.zip https://github.com/equalsraf/win32yank/releases/download/v0.0.4/win32yank-x64.zip
unzip -p /tmp/win32yank.zip win32yank.exe > /tmp/win32yank.exe
chmod +x /tmp/win32yank.exe
sudo mv /tmp/win32yank.exe /usr/local/bin/

# Проверить в Neovim
nvim
:checkhealth clipboard

# Должно быть: clipboard: OK
```

### Neovim падает с ошибкой "treesitter"

**Решение:**

```bash
# Обновить treesitter парсеры
nvim
:TSUpdate

# Или переустановить все парсеры
:TSInstall all
```

---

## Проблемы с LSP серверами

### LSP не запускается для Python

**Проверка:**

```bash
nvim test.py
# В командном режиме:
:LspInfo

# Проверить наличие pyright
which pyright
```

**Решение:**

```bash
# Переустановить pyright
npm install -g pyright

# Проверить версию
pyright --version

# Перезапустить Neovim
```

### LSP не находит модули Python

**Проблема:** Ошибки импорта в Neovim, хотя код работает.

**Решение:**

```bash
# Настроить pyrightconfig.json в корне проекта
cat > pyrightconfig.json << EOF
{
  "venvPath": ".",
  "venv": ".venv",
  "executionEnvironments": [
    {
      "root": "."
    }
  ]
}
EOF

# Или указать Python interpreter в Neovim
# В .nvim.lua проекта:
require('lspconfig').pyright.setup{
  settings = {
    python = {
      pythonPath = "/путь/к/python"
    }
  }
}
```

### Автодополнение не работает

**Решение:**

```bash
# Проверить nvim-cmp
nvim
:checkhealth nvim-cmp

# Переустановить completion плагины
:PackerSync
# или
:Lazy sync
```

---

## Проблемы с Tmux

### Tmux не применяет конфигурацию

**Проблема:** Изменения в конфиге не применяются.

**Решение:**

```bash
# Перезагрузить конфигурацию внутри tmux
# Нажать prefix (обычно Ctrl+B), затем:
:source-file ~/.config/tmux/tmux.conf

# Или из командной строки
tmux source-file ~/.config/tmux/tmux.conf

# Убедиться что tmux читает правильный конфиг
tmux show-environment
```

### Цвета в Tmux некорректные

**Решение:**

```bash
# Добавить в ~/.config/tmux/tmux.conf
set -g default-terminal "screen-256color"
set -ga terminal-overrides ",xterm-256color:Tc"

# Проверить поддержку цветов
echo $TERM
# Должно быть: screen-256color или tmux-256color
```

### Копирование из Tmux не работает

**Решение:**

```bash
# Убедиться что в конфиге включен vim mode
set-window-option -g mode-keys vi

# Биндинги для копирования (в ~/.config/tmux/tmux.conf)
bind-key -T copy-mode-vi v send-keys -X begin-selection
bind-key -T copy-mode-vi y send-keys -X copy-pipe-and-cancel "win32yank.exe -i"
```

---

## Проблемы с Docker

### Docker daemon не запускается

**Симптомы:**
- `Cannot connect to the Docker daemon`
- `docker ps` не работает

**Решение:**

```bash
# Проверить статус
sudo service docker status

# Запустить daemon
sudo service docker start

# Проверить логи
sudo journalctl -u docker -n 50

# Если ошибка с iptables:
sudo update-alternatives --set iptables /usr/sbin/iptables-legacy
sudo update-alternatives --set ip6tables /usr/sbin/ip6tables-legacy
sudo service docker restart
```

### Docker требует sudo для каждой команды

**Решение:**

```bash
# Добавить пользователя в группу docker
sudo usermod -aG docker $USER

# Выйти и зайти заново
exit
# Откройте WSL снова

# Проверка
docker ps
# Должно работать без sudo
```

### Docker контейнеры не имеют доступ в интернет

**Решение:**

```bash
# Проверить DNS в контейнере
docker run --rm busybox nslookup google.com

# Если не работает, настроить DNS в daemon.json
sudo mkdir -p /etc/docker
sudo tee /etc/docker/daemon.json << EOF
{
  "dns": ["8.8.8.8", "8.8.4.4"]
}
EOF

# Перезапустить Docker
sudo service docker restart
```

---

## Проблемы с Tailscale

### Tailscale не подключается после перезагрузки

**Проблема:** После перезагрузки Windows статус Tailscale: "-"

**Решение:**

```bash
# Проверить статус daemon
sudo systemctl status tailscaled

# Перезапустить daemon
sudo systemctl restart tailscaled

# Подключиться заново
sudo tailscale up

# Проверить статус
tailscale status

# Добавить автозапуск в .zshrc (уже должно быть)
# if ! sudo systemctl is-active --quiet tailscaled; then
#     sudo systemctl start tailscaled
# fi
```

### Tailscale cert выдает ошибку

**Симптомы:**
- "Certificate request failed"
- "Machine not found"

**Решение:**

```bash
# Проверить что машина подключена
tailscale status

# Проверить имя машины
tailscale status | grep "$(hostname)"

# Попробовать с полным доменом
tailscale cert <machine-name>.tail<ID>.ts.net

# Если не работает - проверить в Tailscale Admin Console:
# https://login.tailscale.com/admin/machines
# Убедиться что машина активна и имя правильное
```

### SSL сертификаты истекли

**Проблема:** Браузер показывает "Certificate expired"

**Решение:**

```bash
# Сертификаты Tailscale действуют 90 дней
# Обновить сертификаты
cd ~/tailscale-certs
tailscale cert <ваша-машина>.ts.net

# Скопировать в Overleaf
cp <машина>.ts.net.crt ~/overleaf-deployment/config/nginx/certs/overleaf_certificate.pem
cp <машина>.ts.net.key ~/overleaf-deployment/config/nginx/certs/overleaf_key.pem
chmod 644 ~/overleaf-deployment/config/nginx/certs/overleaf_certificate.pem
chmod 600 ~/overleaf-deployment/config/nginx/certs/overleaf_key.pem

# Перезапустить Nginx
overleaf-restart
```

---

## Проблемы с Overleaf

### Контейнеры не запускаются

**Проверка:**

```bash
# Статус контейнеров
overleaf-status

# Логи
overleaf-logs

# Диагностика
overleaf-doctor
```

**Решение:**

```bash
# Проверить Docker
docker ps

# Полностью пересоздать контейнеры
overleaf-down
overleaf-up

# Проверить порты (443 и 80 должны быть свободны)
sudo netstat -tulpn | grep -E ':(80|443)'
```

### Nginx ошибка "host not found in upstream"

**Проблема:** Nginx не может найти контейнер sharelatex.

**Решение:**

Убедитесь что в `config/nginx/nginx.conf` используется переменная:

```nginx
location / {
    set $upstream_app sharelatex;  # ← КРИТИЧНО!
    proxy_pass http://$upstream_app:80;
}
```

Также проверьте resolver:

```nginx
http {
    resolver 127.0.0.11 ipv6=off valid=10s;
}
```

Перезапустите:

```bash
overleaf-restart
```

### Не работает доступ с мобильного устройства

**Проблема:** С планшета/телефона сайт не открывается.

**Диагностика:**

**1. Проверка Tailscale на устройстве:**
- Приложение установлено и статус "Connected"
- Вход в тот же аккаунт

**2. Ping с устройства:**
- В приложении Tailscale найти компьютер → Ping
- Если пинг не идет → проблема в сети/firewall

**3. Доступ по IP (обход DNS):**

```bash
# В WSL узнать Tailscale IP
tailscale ip -4
# Например: 100.101.102.103
```

На устройстве открыть: `https://100.101.102.103`

Если открылось → проблема в MagicDNS.
Если нет → проверьте Windows Firewall.

**4. Windows Firewall:**

```powershell
# От Администратора
netsh advfirewall firewall add rule name="Tailscale WSL" dir=in action=allow protocol=TCP localport=443
```

### LaTeX компиляция не работает

**Симптомы:**
- PDF не генерируется
- Ошибка "Compilation timeout"

**Решение:**

```bash
# Проверить логи CLSI (компилятор)
overleaf-logs-service clsi

# Перезапустить CLSI
docker compose restart clsi

# Проверить TeX Live
overleaf-shell
pdflatex --version
tlmgr --version
exit

# Проверить свободное место
df -h

# Проверить память
free -h
```

---

## Проблемы с производительностью

### WSL работает медленно

**Оптимизация .wslconfig:**

```ini
# C:\Users\USERNAME\.wslconfig

[wsl2]
# Выделить больше памяти
memory=8GB

# Больше процессоров
processors=4

# Оптимизировать swap
swap=2GB
swapFile=C:\\temp\\wsl-swap.vhdx

# Отключить ненужные функции
nestedVirtualization=false
pageReporting=false

# Сеть
networkingMode=mirrored
```

### Медленная работа файловой системы

**Проблема:** Операции с файлами в `/mnt/c/` очень медленные.

**Решение:**

```bash
# НЕ работайте с файлами в /mnt/c/!
# Используйте домашнюю директорию WSL:

# Плохо (медленно):
cd /mnt/c/Users/Username/Projects
git clone ...

# Хорошо (быстро):
cd ~/projects
git clone ...

# Копирование из Windows в WSL:
cp -r /mnt/c/path/to/project ~/projects/
```

### Неотзывчивый терминал

**Решение:**

```bash
# Отключить логирование истории (если очень большая)
# Добавить в .zshrc:
HISTSIZE=1000
SAVEHIST=1000

# Отключить медленные плагины
# В .zshrc закомментировать:
# plugins=(git docker nvm ...)
# Оставить только необходимые

# Очистить кеш zsh
rm -rf ~/.zcompdump*
rm -rf ~/.zsh_sessions
```

---

## Проблемы с сетью

### Не работает интернет в WSL

**Решение:**

```bash
# Проверить DNS
cat /etc/resolv.conf

# Если неправильный nameserver, настроить вручную
echo "nameserver 8.8.8.8" | sudo tee /etc/resolv.conf
echo "nameserver 8.8.4.4" | sudo tee -a /etc/resolv.conf

# Отключить автогенерацию resolv.conf
sudo tee /etc/wsl.conf << EOF
[network]
generateResolvConf = false
EOF

# Перезапустить WSL
exit
# PowerShell:
wsl --shutdown
wsl
```

### Порты WSL недоступны из Windows

**Проблема:** Сервис на порту 8000 в WSL недоступен из браузера Windows.

**Решение:**

```bash
# Проверить что сервис слушает 0.0.0.0, а не 127.0.0.1
# Плохо:
python -m http.server 8000 --bind 127.0.0.1

# Хорошо:
python -m http.server 8000 --bind 0.0.0.0
```

Или используйте port forwarding:

```powershell
# В Windows PowerShell от Администратора
$wslIP = (wsl -- ip addr show eth0 | Select-String '^\s*inet\s+(\d+\.\d+\.\d+\.\d+)').Matches.Groups[1].Value

netsh interface portproxy add v4tov4 listenport=8000 listenaddress=0.0.0.0 connectport=8000 connectaddress=$wslIP
```

---

## Дополнительные ресурсы

### Логи для диагностики

```bash
# Системные логи WSL
dmesg | tail -50

# Логи сервисов
sudo journalctl -n 50

# Docker логи
docker logs <container-id>

# Overleaf логи
overleaf-logs
```

### Сброс к начальному состоянию

**WSL полный сброс:**

```powershell
# ВНИМАНИЕ: Удалит ВСЕ данные WSL!

# Экспорт для резервной копии
wsl --export Ubuntu D:\backup\ubuntu.tar

# Удаление дистрибутива
wsl --unregister Ubuntu

# Переустановка
wsl --install -d Ubuntu
```

**Сброс конфигурации Zsh:**

```bash
# Удалить конфигурацию
rm ~/.zshrc
rm -rf ~/.oh-my-zsh
rm ~/.p10k.zsh

# Переустановить Oh-My-Zsh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"

# Восстановить из бэкапа
cd ~/wsl-dotfiles-backup
./scripts/restore.sh
```

### Полезные команды диагностики

```bash
# Использование диска
df -h

# Использование памяти
free -h

# Процессы
htop

# Сетевые подключения
sudo netstat -tulpn

# Проверка открытых портов
ss -tulpn

# Версии установленного ПО
python3.13 --version
go version
node --version
docker --version
```

---

## Получение помощи

Если проблема не решается:

1. **Проверьте документацию:**
   - `docs/INSTALL.md` - руководство по установке
   - `docs/OVERLEAF_SETUP.md` - настройка Overleaf
   - `README.md` - обзор проекта

2. **Соберите диагностическую информацию:**
   ```bash
   # Запустить скрипт инвентаризации
   cd ~/wsl-dotfiles-backup
   ./scripts/collect-info.sh

   # Для Overleaf
   overleaf-doctor
   ```

3. **Создайте issue на GitHub** с:
   - Описанием проблемы
   - Шагами для воспроизведения
   - Выводом команд диагностики
   - Версиями ПО (WSL, Ubuntu, etc.)

4. **Официальные ресурсы:**
   - WSL Issues: https://github.com/microsoft/WSL/issues
   - Overleaf Forum: https://github.com/overleaf/toolkit/issues
   - Tailscale Support: https://tailscale.com/contact/support

---

Удачи в решении проблем! 🔧
