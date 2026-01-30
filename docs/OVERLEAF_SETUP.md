# Установка Overleaf Community Edition с Tailscale SSL

Комплексное руководство по установке и настройке Overleaf Community Edition в WSL с SSL сертификатами от Tailscale для безопасного доступа из любой точки мира.

## Оглавление

1. [Введение](#введение)
2. [Предварительные требования](#предварительные-требования)
3. [Установка Docker в WSL](#установка-docker-в-wsl)
4. [Установка Overleaf Toolkit](#установка-overleaf-toolkit)
5. [Настройка Tailscale](#настройка-tailscale)
6. [Конфигурация Overleaf](#конфигурация-overleaf)
7. [Установка SSL сертификатов](#установка-ssl-сертификатов)
8. [Первый запуск](#первый-запуск)
9. [ZSH алиасы для управления](#zsh-алиасы-для-управления)
10. [Повседневное использование](#повседневное-использование)
11. [Локальный доступ (Windows)](#локальный-доступ-windows)
12. [Управление TeX Live пакетами](#управление-tex-live-пакетами)
13. [Резервное копирование](#резервное-копирование)
14. [Диагностика проблем](#диагностика-проблем)
15. [Ссылки на ресурсы](#ссылки-на-ресурсы)

---

## Введение

### Что такое Overleaf Community Edition

Overleaf Community Edition — это бесплатная версия популярного онлайн LaTeX редактора, которую можно развернуть на собственном сервере. Основные возможности:

- Real-time совместное редактирование
- Синхронизация PDF превью
- История изменений документов
- Управление проектами и шаблонами
- Полный набор TeX Live пакетов

### Архитектура решения

```
┌─────────────────────────────────────────────────────────┐
│                     Tailscale VPN                       │
│              (безопасный доступ из интернета)           │
└─────────────────────────────────────────────────────────┘
                           ↓ HTTPS (SSL)
┌─────────────────────────────────────────────────────────┐
│                    WSL Ubuntu                           │
│  ┌───────────────────────────────────────────────────┐  │
│  │  Nginx Proxy (Docker)                             │  │
│  │  - TLS termination (Tailscale сертификаты)        │  │
│  │  - HTTP → HTTPS редирект                          │  │
│  │  - WebSocket proxy для real-time                  │  │
│  └───────────────────────────────────────────────────┘  │
│                           ↓ HTTP                        │
│  ┌───────────────────────────────────────────────────┐  │
│  │  ShareLaTeX Container (Docker)                    │  │
│  │  - Web интерфейс Overleaf                         │  │
│  │  - API сервер                                     │  │
│  │  - TeX Live компиляция                            │  │
│  └───────────────────────────────────────────────────┘  │
│                                                          │
│  ┌─────────────┐  ┌──────────────┐  ┌────────────────┐  │
│  │   MongoDB   │  │    Redis     │  │  Filestore     │  │
│  │  (Database) │  │   (Cache)    │  │  (Projects)    │  │
│  └─────────────┘  └──────────────┘  └────────────────┘  │
└─────────────────────────────────────────────────────────┘
```

### Требования к системе

- **ОС:** WSL2 с Ubuntu 20.04/22.04
- **RAM:** Минимум 4GB (рекомендуется 8GB)
- **Диск:** Минимум 5GB свободного места
- **CPU:** 2+ ядра (рекомендуется 4)
- **Сеть:** Доступ в интернет для установки

---

## Предварительные требования

### Checklist

- [ ] WSL2 с Ubuntu установлен
- [ ] Docker и Docker Compose установлены в WSL
- [ ] Tailscale аккаунт создан (бесплатный план)
- [ ] Tailscale установлен и авторизован в WSL
- [ ] Минимум 5GB свободного места на диске

### Проверка версий

Выполните в WSL:

```bash
# Проверка WSL версии (из Windows PowerShell)
wsl --version

# Проверка Ubuntu
lsb_release -a

# Проверка Docker (после установки)
docker --version
docker compose version
```

---

## Установка Docker в WSL

### Важно: НЕ используйте Docker Desktop

Для WSL рекомендуется установка Docker Engine напрямую в WSL, а не через Docker Desktop. Это обеспечивает:
- Лучшую производительность
- Меньшее потребление ресурсов
- Прямой доступ к сети WSL

### Установка Docker Engine

```bash
# Удаление старых версий (если были)
sudo apt remove docker docker-engine docker.io containerd runc

# Обновление пакетов
sudo apt update

# Установка зависимостей
sudo apt install -y \
    ca-certificates \
    curl \
    gnupg \
    lsb-release

# Добавление GPG ключа Docker
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg

# Добавление репозитория Docker
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# Установка Docker Engine
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# Запуск Docker сервиса
sudo service docker start
```

### Настройка прав пользователя

Добавьте вашего пользователя в группу `docker`, чтобы не использовать `sudo`:

```bash
# Добавление в группу docker
sudo usermod -aG docker $USER

# Применение изменений (выйдите и зайдите в WSL заново)
exit
# Затем откройте WSL снова
```

### Проверка установки

```bash
# Проверка версии
docker --version
# Вывод: Docker version 24.0.x, build ...

docker compose version
# Вывод: Docker Compose version v2.x.x

# Тестовый запуск
docker run hello-world
# Должно вывести "Hello from Docker!"
```

### Автозапуск Docker при старте WSL

Создайте скрипт автозапуска:

```bash
# Добавьте в ~/.zshrc или ~/.bashrc
echo 'if ! service docker status > /dev/null 2>&1; then
    sudo service docker start > /dev/null 2>&1
fi' >> ~/.zshrc

# Настройте sudo без пароля для docker (опционально)
echo "$USER ALL=(ALL) NOPASSWD: /usr/sbin/service docker start" | sudo tee /etc/sudoers.d/docker-service
```

---

## Установка Overleaf Toolkit

### Клонирование репозитория

```bash
# Переход в домашнюю директорию
cd ~

# Клонирование Overleaf Toolkit
git clone https://github.com/overleaf/toolkit.git ./overleaf-deployment

# Переход в директорию
cd overleaf-deployment
```

### Инициализация конфигурации

```bash
# Инициализация с TLS поддержкой
bin/init --tls
```

Эта команда создаст в директории `config/`:
- `overleaf.rc` - основной конфигурационный файл
- `variables.env` - переменные окружения для контейнеров
- `version` - версия Docker образов Overleaf
- `nginx/nginx.conf` - конфигурация Nginx прокси
- `nginx/certs/` - директория для SSL сертификатов (с примерами)

### Структура директорий

```
overleaf-deployment/
├── bin/                    # Скрипты управления
│   ├── init               # Инициализация конфига
│   ├── up                 # Запуск (с логами)
│   ├── start              # Запуск (в фоне)
│   ├── down               # Остановка
│   ├── docker-compose     # Прямой доступ к docker compose
│   ├── logs               # Просмотр логов
│   └── doctor             # Диагностика проблем
├── config/                # Конфигурационные файлы
│   ├── overleaf.rc
│   ├── variables.env
│   ├── version
│   └── nginx/
│       ├── nginx.conf
│       └── certs/
├── data/                  # Данные контейнеров (создается автоматически)
└── doc/                   # Документация
```

---

## Настройка Tailscale

### Установка Tailscale в WSL

```bash
# Добавление репозитория Tailscale
curl -fsSL https://pkgs.tailscale.com/stable/ubuntu/focal.noarmor.gpg | sudo tee /usr/share/keyrings/tailscale-archive-keyring.gpg >/dev/null
curl -fsSL https://pkgs.tailscale.com/stable/ubuntu/focal.tailscale-keyring.list | sudo tee /etc/apt/sources.list.d/tailscale.list

# Установка
sudo apt update
sudo apt install -y tailscale

# Запуск Tailscale daemon
sudo systemctl enable --now tailscaled
```

### Авторизация в Tailscale

```bash
# Запуск авторизации
sudo tailscale up

# Tailscale выведет ссылку для авторизации:
# To authenticate, visit: https://login.tailscale.com/a/...

# Откройте ссылку в браузере и войдите в аккаунт Tailscale
```

### Проверка статуса

```bash
# Проверка подключения
tailscale status

# Вывод должен показать список устройств в вашей Tailscale сети:
# 100.x.y.z   your-machine    user@   linux   -
# 100.a.b.c   other-device    user@   android -
```

### Получение имени машины

```bash
# Узнать полное имя машины в Tailscale
tailscale status | grep "$(hostname)"

# Например: cryptobear.tail056151.ts.net
# Сохраните это имя - оно понадобится для сертификата!
```

### Генерация SSL сертификатов

```bash
# Генерация сертификатов для вашей машины
# Замените на ваше имя машины из предыдущего шага
tailscale cert cryptobear.tail056151.ts.net

# Tailscale создаст два файла в текущей директории:
# - cryptobear.tail056151.ts.net.crt (сертификат)
# - cryptobear.tail056151.ts.net.key (приватный ключ)
```

### Проверка сертификатов

```bash
# Проверка наличия файлов
ls -l *.crt *.key

# Проверка содержимого сертификата
openssl x509 -in cryptobear.tail056151.ts.net.crt -text -noout | head -20

# Убедитесь, что:
# - Subject содержит ваше имя машины
# - Validity показывает срок действия (обычно 90 дней)
# - Issuer: CN=Tailscale
```

**Важно:** Сертификаты Tailscale действуют 90 дней и автоматически обновляются. Вам нужно будет периодически обновлять их командой `tailscale cert`.

---

## Конфигурация Overleaf

### A. Файл `config/overleaf.rc`

Откройте файл для редактирования:

```bash
cd ~/overleaf-deployment
nano config/overleaf.rc
```

Найдите и измените следующие параметры:

```bash
# ===== ВАЖНЫЕ ИЗМЕНЕНИЯ =====

# Sibling Containers - ОТКЛЮЧИТЬ для Community Edition
# (это платная функция Server Pro, вызывает ошибки в CE)
SIBLING_CONTAINERS_ENABLED=false

# TLS proxy configuration - ВКЛЮЧИТЬ
NGINX_ENABLED=true
NGINX_CONFIG_PATH=config/nginx/nginx.conf

# HTTP порт (для редиректа на HTTPS)
NGINX_HTTP_PORT=80

# БЕЗОПАСНОСТЬ: HTTP слушает только localhost
# (пользователи должны использовать HTTPS через Tailscale)
NGINX_HTTP_LISTEN_IP=127.0.0.1

# TLS порт и IP - слушаем все интерфейсы для доступа через Tailscale
NGINX_TLS_LISTEN_IP=0.0.0.0
TLS_PORT=443

# Пути к SSL сертификатам (будут замапены в контейнер как /certs/)
TLS_PRIVATE_KEY_PATH=config/nginx/certs/overleaf_key.pem
TLS_CERTIFICATE_PATH=config/nginx/certs/overleaf_certificate.pem

# ===== ОПЦИОНАЛЬНЫЕ НАСТРОЙКИ =====

# Размер загружаемых файлов (по умолчанию 50MB)
# OVERLEAF_MAX_UPLOAD_SIZE=100MB

# Email настройки (если нужна отправка писем)
# OVERLEAF_EMAIL_FROM_ADDRESS=overleaf@example.com
# OVERLEAF_EMAIL_SMTP_HOST=smtp.gmail.com
# OVERLEAF_EMAIL_SMTP_PORT=587
```

Сохраните файл: `Ctrl+O`, `Enter`, `Ctrl+X`.

### B. Файл `config/nginx/nginx.conf`

Это критически важный конфиг! Откройте для редактирования:

```bash
nano config/nginx/nginx.conf
```

Замените содержимое на следующее:

```nginx
events {
    worker_connections 1024;
}

http {
    # Увеличиваем лимит загрузки файлов (важно для больших проектов)
    client_max_body_size 100M;

    # Настройки хешей заголовков (убирает warnings)
    proxy_headers_hash_max_size 512;
    proxy_headers_hash_bucket_size 128;

    # DNS resolver для Docker
    # 127.0.0.11 - встроенный DNS сервер Docker
    resolver 127.0.0.11 ipv6=off valid=10s;

    # HTTP сервер - редирект на HTTPS
    server {
        listen 80 default_server;
        server_name _;
        return 301 https://$host$request_uri;
    }

    # HTTPS сервер - основной
    server {
        listen 443 ssl;
        http2 on;
        server_name _;

        # === SSL КОНФИГУРАЦИЯ ===
        # ВАЖНО: пути ВНУТРИ Docker контейнера!
        # Файлы из config/nginx/certs/ мапятся в /certs/
        ssl_certificate     /certs/nginx_certificate.pem;
        ssl_certificate_key /certs/nginx_key.pem;

        # Mozilla Intermediate Configuration (совместимость + безопасность)
        ssl_protocols TLSv1.2 TLSv1.3;
        ssl_ciphers ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256:ECDHE-ECDSA-AES256-GCM-SHA384:ECDHE-RSA-AES256-GCM-SHA384:ECDHE-ECDSA-CHACHA20-POLY1305:ECDHE-RSA-CHACHA20-POLY1305:DHE-RSA-AES128-GCM-SHA256:DHE-RSA-AES256-GCM-SHA384:DHE-RSA-CHACHA20-POLY1305;
        ssl_prefer_server_ciphers on;

        # === ЛОГИРОВАНИЕ ===
        access_log /var/log/nginx/access.log;
        error_log /var/log/nginx/error.log;

        # === PROXY К SHARELATEX ===
        location / {
            # КРИТИЧЕСКОЕ ИСПРАВЛЕНИЕ!
            # Используем переменную, чтобы Nginx не падал при старте,
            # если контейнер ShareLaTeX еще не готов.
            # Без этого получите ошибку "host not found in upstream"
            set $upstream_app sharelatex;
            proxy_pass http://$upstream_app:80;

            # HTTP/1.1 для WebSocket
            proxy_http_version 1.1;

            # WebSocket headers для real-time редактирования
            proxy_set_header Upgrade $http_upgrade;
            proxy_set_header Connection "upgrade";

            # Стандартные proxy headers
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;

            # Увеличенные timeouts для WebSocket и долгих запросов
            proxy_connect_timeout 1d;
            proxy_send_timeout 1d;
            proxy_read_timeout 1d;

            # Отключение буферизации для real-time обновлений
            proxy_buffering off;
        }
    }
}
```

Сохраните файл: `Ctrl+O`, `Enter`, `Ctrl+X`.

### Ключевые моменты конфигурации Nginx

1. **Resolver 127.0.0.11** - DNS сервер Docker для резолва имен контейнеров
2. **HTTP → HTTPS редирект** - принудительное использование SSL
3. **`set $upstream_app sharelatex`** - КРИТИЧНО! Без этого Nginx не запустится, если ShareLaTeX контейнер не готов
4. **WebSocket headers** - для real-time совместного редактирования
5. **Большие timeouts** - для долгих операций компиляции LaTeX
6. **`proxy_buffering off`** - для мгновенного отображения изменений

---

## Установка SSL сертификатов

### Подготовка директории

```bash
cd ~/overleaf-deployment

# Создание директории для сертификатов (если отсутствует)
mkdir -p config/nginx/certs
```

### Удаление примеров сертификатов

```bash
# Удаление самоподписанных сертификатов от Overleaf (если есть)
rm -f config/nginx/certs/overleaf_certificate.pem
rm -f config/nginx/certs/overleaf_key.pem
```

### Копирование Tailscale сертификатов

Предположим, что вы сгенерировали сертификаты командой `tailscale cert` в директории `~/overleaf-deployment`:

```bash
# Копирование и переименование сертификата (.crt → .pem)
cp cryptobear.tail056151.ts.net.crt config/nginx/certs/overleaf_certificate.pem

# Копирование и переименование ключа (.key → .pem)
cp cryptobear.tail056151.ts.net.key config/nginx/certs/overleaf_key.pem
```

**Важно:** Замените `cryptobear.tail056151.ts.net` на ваше реальное имя машины!

### Настройка прав доступа

```bash
# Сертификат - читаемый всеми (публичный)
chmod 644 config/nginx/certs/overleaf_certificate.pem

# Приватный ключ - только владелец (безопасность!)
chmod 600 config/nginx/certs/overleaf_key.pem

# Проверка прав
ls -l config/nginx/certs/
# -rw-r--r-- overleaf_certificate.pem
# -rw------- overleaf_key.pem
```

### Проверка содержимого

```bash
# Проверка сертификата
openssl x509 -in config/nginx/certs/overleaf_certificate.pem -text -noout | grep -A2 "Subject:"

# Проверка соответствия ключа и сертификата
openssl x509 -noout -modulus -in config/nginx/certs/overleaf_certificate.pem | openssl md5
openssl rsa -noout -modulus -in config/nginx/certs/overleaf_key.pem | openssl md5

# MD5 хеши должны совпадать!
```

---

## Первый запуск

### Проверка Tailscale (критично!)

Перед запуском Overleaf убедитесь, что Tailscale работает:

```bash
# Проверка статуса
tailscale status

# Если пусто или прочерк "-":
sudo systemctl restart tailscaled
sudo tailscale up --reset

# Пройдите авторизацию по ссылке, если появится
```

### Запуск контейнеров

```bash
cd ~/overleaf-deployment

# Вариант 1: Запуск с логами (для первого раза)
bin/up

# Вы увидите логи всех контейнеров в реальном времени
# Дождитесь сообщения "Listening on port 80" от ShareLaTeX
# Для остановки: Ctrl+C

# Вариант 2: Запуск в фоне
bin/start
```

### Мониторинг логов

```bash
# Все логи
bin/logs -f

# Логи конкретного сервиса
bin/logs -f sharelatex

# Логи нескольких сервисов
bin/logs -f sharelatex nginx mongo redis
```

### Диагностика с помощью bin/doctor

```bash
# Запуск диагностики
bin/doctor

# Вывод покажет:
# - Информацию о хосте (OS, Docker версии)
# - Статус зависимостей (bash, docker, docker compose)
# - Текущую конфигурацию
# - Предупреждения о проблемах
```

Пример вывода:

```
====== Overleaf Doctor ======
- Host Information
    - OS: Linux
    - Docker version: 24.0.5
    - Docker Compose version: v2.20.2

- Dependencies
    ✓ bash
    ✓ docker
    ✓ docker compose

- Configuration
    - OVERLEAF_DATA_PATH: ./data
    - NGINX_ENABLED: true
    - TLS configured: yes

====== No warnings ======
```

### Создание первого администратора

#### Через веб-интерфейс Launchpad

1. Откройте в браузере: `https://cryptobear.tail056151.ts.net/launchpad`
   (Замените на ваше имя машины!)

2. Введите:
   - Email: ваш email
   - Password: надежный пароль

3. Нажмите "Register"

4. После создания перейдите на: `https://cryptobear.tail056151.ts.net/login`

5. Войдите с созданными данными

#### Через командную строку (альтернатива)

```bash
# Создание админа через grunt (для Overleaf 6.x)
docker exec sharelatex /bin/bash -c "cd /overleaf && grunt user:create-admin --email=admin@example.com"

# Скрипт запросит пароль
```

### Создание первого проекта

1. После входа перейдите на страницу проектов: `https://cryptobear.tail056151.ts.net/project`

2. Нажмите "New Project" → "Blank Project"

3. Введите имя проекта, например "Test Document"

4. Откроется редактор с пустым LaTeX документом

5. Введите простой текст:

```latex
\documentclass{article}
\begin{document}
Hello, Overleaf!
\end{document}
```

6. Нажмите "Recompile" - справа появится PDF превью

**Если PDF сгенерировался - поздравляем, Overleaf работает!** 🎉

---

## ZSH алиасы для управления

Добавьте удобные алиасы для управления Overleaf в `~/.zshrc`:

```bash
# Открыть файл для редактирования
nano ~/.zshrc
```

Добавьте в конец файла:

```bash
# ============================================
# Overleaf Configuration
# ============================================

export OVERLEAF_DIR="$HOME/overleaf-deployment"

# Добавить плагины для Docker (если еще не добавлены)
plugins=(git docker docker-compose)

# --- Управление контейнерами ---

# Запуск контейнеров в фоне
overleaf-up() {
    cd $OVERLEAF_DIR && bin/up -d
}

# Остановка и удаление контейнеров
overleaf-down() {
    cd $OVERLEAF_DIR && bin/docker-compose down
}

# Статус контейнеров
overleaf-status() {
    cd $OVERLEAF_DIR && docker compose ps
}

# Полный перезапуск (применяет изменения в конфигах)
overleaf-restart() {
    cd $OVERLEAF_DIR && bin/docker-compose down && bin/up -d
}

# --- Логи и отладка ---

# Просмотр логов всех контейнеров
overleaf-logs() {
    cd $OVERLEAF_DIR && bin/logs -f
}

# Просмотр логов конкретного сервиса
# Использование: overleaf-logs-service sharelatex
overleaf-logs-service() {
    if [ -z "$1" ]; then
        echo "Usage: overleaf-logs-service <service-name>"
        echo "Available: sharelatex, nginx, mongo, redis, filestore, docstore"
    else
        cd $OVERLEAF_DIR && bin/logs -f $1
    fi
}

# Диагностика
overleaf-doctor() {
    cd $OVERLEAF_DIR && bin/doctor
}

# --- Доступ к контейнерам ---

# Bash в контейнере ShareLaTeX
overleaf-shell() {
    docker exec -it sharelatex /bin/bash
}

# Mongo shell для базы данных
overleaf-mongo() {
    docker exec -it mongo mongosh sharelatex
}

# --- Управление пользователями ---

# Создание администратора
# Использование: overleaf-admin user@example.com
overleaf-admin() {
    if [ -z "$1" ]; then
        echo "Usage: overleaf-admin <email>"
        echo "Example: overleaf-admin admin@example.com"
    else
        docker exec sharelatex /bin/bash -c "cd /overleaf && grunt user:create-admin --email=$1"
    fi
}

# --- Обслуживание ---

# Обновление сертификатов Tailscale
overleaf-update-certs() {
    echo "Fetching new Tailscale certificates..."
    cd $OVERLEAF_DIR

    # Получение имени машины
    local machine_name=$(tailscale status --json | grep -o '"HostName":"[^"]*"' | cut -d'"' -f4)

    if [ -z "$machine_name" ]; then
        echo "Error: Cannot detect Tailscale machine name"
        return 1
    fi

    # Генерация новых сертификатов
    tailscale cert $machine_name

    # Копирование в конфиг
    cp ${machine_name}.crt config/nginx/certs/overleaf_certificate.pem
    cp ${machine_name}.key config/nginx/certs/overleaf_key.pem
    chmod 644 config/nginx/certs/overleaf_certificate.pem
    chmod 600 config/nginx/certs/overleaf_key.pem

    echo "Certificates updated. Restarting Nginx..."
    docker compose restart nginx

    echo "Done! New certificates installed."
}

# Просмотр версии Overleaf
overleaf-version() {
    docker exec sharelatex cat /var/www/sharelatex/package.json | grep '"version"'
}
```

Сохраните файл: `Ctrl+O`, `Enter`, `Ctrl+X`.

Примените изменения:

```bash
source ~/.zshrc
```

### Использование алиасов

```bash
# Запуск
overleaf-up

# Проверка статуса
overleaf-status

# Логи
overleaf-logs

# Перезапуск
overleaf-restart

# Остановка
overleaf-down

# Создание админа
overleaf-admin admin@example.com

# Обновление SSL сертификатов
overleaf-update-certs

# Диагностика
overleaf-doctor
```

---

## Повседневное использование

### Запуск после перезагрузки Windows

После перезагрузки компьютера WSL и Docker останавливаются. Вот как быстро запустить Overleaf:

1. **Откройте терминал WSL** (Windows Terminal или Alacritty)

2. **Проверьте статус Tailscale:**

```bash
tailscale status
```

Если пусто или `-`, перезапустите:

```bash
sudo systemctl restart tailscaled
sudo tailscale up
```

3. **Проверьте статус Overleaf:**

```bash
overleaf-status
```

Если контейнеры `Up` - всё работает.

Если пусто - запустите:

```bash
overleaf-up
```

4. **Откройте Overleaf в браузере:**

```
https://cryptobear.tail056151.ts.net/login
```

**Рекомендация:** Добавьте эту ссылку в закладки браузера!

### Доступ с других устройств

#### С планшета/телефона

1. Установите приложение Tailscale на устройство (iOS/Android)

2. Войдите в тот же аккаунт Tailscale

3. Убедитесь, что статус "Connected"

4. Откройте браузер и перейдите:

```
https://cryptobear.tail056151.ts.net
```

(Замените на ваше имя машины!)

#### С другого компьютера

1. Установите Tailscale на компьютер

2. Авторизуйтесь в том же аккаунте

3. Откройте браузер:

```
https://cryptobear.tail056151.ts.net
```

### Проверка работоспособности

```bash
# 1. Tailscale подключен?
tailscale status

# 2. Docker работает?
docker ps

# 3. Контейнеры Overleaf запущены?
overleaf-status

# 4. Логи без ошибок?
overleaf-logs | tail -50

# 5. Сертификаты валидны?
openssl x509 -in ~/overleaf-deployment/config/nginx/certs/overleaf_certificate.pem -noout -dates
```

---

## Локальный доступ (Windows)

Если вы хотите открывать Overleaf напрямую из Windows (не через Tailscale VPN), используйте PowerShell скрипт-мост.

### Скрипт wsl-bridge.ps1

Создайте файл `wsl-bridge.ps1` на рабочем столе Windows:

```powershell
# WSL Bridge для Overleaf
# Перенаправляет порты WSL на localhost Windows

# Получить IP адрес WSL
$wslIP = (wsl -- ip addr show eth0 | Select-String '^\s*inet\s+(\d+\.\d+\.\d+\.\d+)' | ForEach-Object { $_.Matches.Groups[1].Value })

if (-not $wslIP) {
    Write-Host "❌ Не удалось получить IP WSL" -ForegroundColor Red
    exit 1
}

Write-Host "✓ WSL IP: $wslIP" -ForegroundColor Green

# Удаление старых правил (если есть)
netsh interface portproxy delete v4tov4 listenport=443 listenaddress=127.0.0.1 2>$null

# Создание проброса портов
netsh interface portproxy add v4tov4 `
    listenport=443 `
    listenaddress=127.0.0.1 `
    connectport=443 `
    connectaddress=$wslIP

Write-Host "✓ Проброс портов настроен: 127.0.0.1:443 → $wslIP:443" -ForegroundColor Green
Write-Host ""
Write-Host "Overleaf доступен на: https://localhost" -ForegroundColor Cyan
Write-Host ""
Write-Host "⚠️  Вы увидите предупреждение о сертификате (т.к. сертификат для Tailscale домена)" -ForegroundColor Yellow
Write-Host "    Нажмите 'Advanced' → 'Proceed to localhost' для доступа" -ForegroundColor Yellow

pause
```

### Использование скрипта

1. Сохраните скрипт на рабочем столе

2. **Запустите PowerShell от имени Администратора**

3. Выполните скрипт:

```powershell
.\Desktop\wsl-bridge.ps1
```

4. Откройте браузер: `https://localhost`

5. Браузер покажет предупреждение (сертификат выдан для Tailscale домена, а не localhost). Нажмите "Advanced" → "Proceed".

### Автозапуск при старте Windows

1. Нажмите `Win+R`, введите `shell:startup`

2. Создайте ярлык на `wsl-bridge.ps1`

3. ПКМ на ярлыке → Свойства → Дополнительно → Запуск от имени администратора

---

## Управление TeX Live пакетами

### Установка дополнительных пакетов

Overleaf включает полный TeX Live, но иногда нужны дополнительные пакеты:

```bash
# Войти в контейнер
overleaf-shell

# Поиск пакета
tlmgr search --global <package-name>

# Установка пакета
tlmgr install <package-name>

# Пример: установка пакета "algorithms"
tlmgr install algorithms

# Выход из контейнера
exit
```

### Сохранение списка установленных пакетов

Создайте снимок установленных пакетов для бэкапа:

```bash
# Войти в контейнер
overleaf-shell

# Экспорт списка установленных пакетов
tlmgr list --only-installed > /tmp/texlive-packages.txt

# Выход
exit

# Копирование списка из контейнера в WSL
docker cp sharelatex:/tmp/texlive-packages.txt ~/overleaf-deployment/config/texlive-packages.txt
```

### Восстановление пакетов

После переустановки Overleaf или на новой системе:

```bash
# Копирование списка в контейнер
docker cp ~/overleaf-deployment/config/texlive-packages.txt sharelatex:/tmp/texlive-packages.txt

# Войти в контейнер
overleaf-shell

# Установка пакетов из списка (может занять время!)
cat /tmp/texlive-packages.txt | grep -v "^i" | awk '{print $2}' | xargs tlmgr install

# Выход
exit
```

---

## Резервное копирование

### Что необходимо бэкапить

1. **Конфигурационные файлы:**
   - `config/overleaf.rc`
   - `config/variables.env`
   - `config/nginx/nginx.conf`
   - `config/nginx/certs/` (SSL сертификаты)

2. **Docker volumes (данные пользователей):**
   - Проекты и документы
   - База данных MongoDB
   - История изменений

3. **TeX Live пакеты:**
   - Список установленных пакетов

### Бэкап конфигурационных файлов

Уже выполняется скриптом `scripts/backup.sh`:

```bash
cd ~/wsl-dotfiles-backup
./scripts/backup.sh
```

Конфиги будут сохранены в `configs/overleaf/`.

### Бэкап Docker volumes

```bash
cd ~/overleaf-deployment

# Остановка контейнеров
overleaf-down

# Создание директории для бэкапов
mkdir -p ~/overleaf-backups

# Бэкап всех volumes
docker run --rm \
  -v overleaf-deployment_sharelatex:/source \
  -v ~/overleaf-backups:/backup \
  ubuntu tar czf /backup/overleaf-sharelatex-$(date +%Y%m%d).tar.gz -C /source .

docker run --rm \
  -v overleaf-deployment_mongo_data:/source \
  -v ~/overleaf-backups:/backup \
  ubuntu tar czf /backup/overleaf-mongo-$(date +%Y%m%d).tar.gz -C /source .

docker run --rm \
  -v overleaf-deployment_redis_data:/source \
  -v ~/overleaf-backups:/backup \
  ubuntu tar czf /backup/overleaf-redis-$(date +%Y%m%d).tar.gz -C /source .

# Запуск контейнеров
overleaf-up

echo "Бэкап завершен: ~/overleaf-backups/"
ls -lh ~/overleaf-backups/
```

### Восстановление из бэкапа

```bash
cd ~/overleaf-deployment

# Остановка и удаление контейнеров
overleaf-down
docker volume rm overleaf-deployment_sharelatex overleaf-deployment_mongo_data overleaf-deployment_redis_data

# Создание volumes
docker volume create overleaf-deployment_sharelatex
docker volume create overleaf-deployment_mongo_data
docker volume create overleaf-deployment_redis_data

# Восстановление данных
docker run --rm \
  -v overleaf-deployment_sharelatex:/target \
  -v ~/overleaf-backups:/backup \
  ubuntu tar xzf /backup/overleaf-sharelatex-YYYYMMDD.tar.gz -C /target

docker run --rm \
  -v overleaf-deployment_mongo_data:/target \
  -v ~/overleaf-backups:/backup \
  ubuntu tar xzf /backup/overleaf-mongo-YYYYMMDD.tar.gz -C /target

docker run --rm \
  -v overleaf-deployment_redis_data:/target \
  -v ~/overleaf-backups:/backup \
  ubuntu tar xzf /backup/overleaf-redis-YYYYMMDD.tar.gz -C /target

# Запуск контейнеров
overleaf-up
```

### Автоматический бэкап (cron)

Создайте скрипт автоматического бэкапа:

```bash
nano ~/overleaf-deployment/backup-auto.sh
```

Содержимое:

```bash
#!/bin/bash
# Автоматический бэкап Overleaf

BACKUP_DIR="$HOME/overleaf-backups"
DATE=$(date +%Y%m%d-%H%M)
RETENTION_DAYS=30

mkdir -p "$BACKUP_DIR"

# Бэкап volumes
docker run --rm \
  -v overleaf-deployment_sharelatex:/source \
  -v $BACKUP_DIR:/backup \
  ubuntu tar czf /backup/sharelatex-$DATE.tar.gz -C /source .

docker run --rm \
  -v overleaf-deployment_mongo_data:/source \
  -v $BACKUP_DIR:/backup \
  ubuntu tar czf /backup/mongo-$DATE.tar.gz -C /source .

# Удаление старых бэкапов (старше 30 дней)
find $BACKUP_DIR -name "*.tar.gz" -mtime +$RETENTION_DAYS -delete

echo "Backup completed: $DATE"
```

Сделайте исполняемым:

```bash
chmod +x ~/overleaf-deployment/backup-auto.sh
```

Добавьте в crontab (ежедневно в 3 AM):

```bash
crontab -e

# Добавьте строку:
0 3 * * * /home/youruser/overleaf-deployment/backup-auto.sh >> /home/youruser/overleaf-backups/backup.log 2>&1
```

---

## Диагностика проблем

### 1. Tailscale не подключается

**Симптомы:**
- `tailscale status` выводит `-` или пусто
- Сайт недоступен по Tailscale URL

**Решение:**

```bash
# Перезапуск Tailscale daemon
sudo systemctl restart tailscaled

# Повторная авторизация
sudo tailscale up --reset

# Пройдите по ссылке авторизации в браузере

# Проверка
tailscale status
```

**Если не помогает:**

```bash
# Проверка логов
sudo journalctl -u tailscaled -n 50

# Переустановка Tailscale
sudo apt remove tailscale
sudo apt install tailscale
sudo tailscale up
```

### 2. Контейнеры не стартуют

**Симптомы:**
- `overleaf-status` показывает `Exited` или пусто
- `bin/up` завершается с ошибкой

**Решение:**

```bash
# Диагностика
overleaf-doctor

# Проверка логов
overleaf-logs | grep -i error

# Проверка Docker
docker ps -a
docker info

# Полная пересборка
overleaf-down
docker system prune -f
overleaf-up
```

**Проверка портов:**

```bash
# Убедитесь, что порты 80 и 443 свободны
sudo netstat -tulpn | grep -E ':(80|443)'

# Если заняты - остановите процесс или измените порты в overleaf.rc
```

### 3. Nginx ошибка "Host not found"

**Симптомы:**
- Nginx контейнер падает с ошибкой `host not found in upstream "sharelatex"`
- Логи: `nginx: [emerg] host not found in upstream "sharelatex"`

**Причина:**
Nginx пытается резолвить имя `sharelatex` при старте, но контейнер еще не готов.

**Решение:**

Убедитесь, что в `config/nginx/nginx.conf` используется переменная:

```nginx
location / {
    set $upstream_app sharelatex;  # ← ЭТО КРИТИЧНО!
    proxy_pass http://$upstream_app:80;
    # ...
}
```

Также проверьте resolver:

```nginx
http {
    resolver 127.0.0.11 ipv6=off valid=10s;
    # ...
}
```

После изменений:

```bash
overleaf-restart
```

### 4. SSL сертификаты истекли

**Симптомы:**
- Браузер показывает "Certificate expired"
- Дата окончания сертификата прошла

**Решение:**

Tailscale сертификаты действуют 90 дней. Обновите их:

```bash
# Использование алиаса
overleaf-update-certs

# Или вручную:
cd ~/overleaf-deployment
tailscale cert cryptobear.tail056151.ts.net
cp cryptobear.tail056151.ts.net.crt config/nginx/certs/overleaf_certificate.pem
cp cryptobear.tail056151.ts.net.key config/nginx/certs/overleaf_key.pem
chmod 644 config/nginx/certs/overleaf_certificate.pem
chmod 600 config/nginx/certs/overleaf_key.pem

# Перезапуск Nginx
docker compose restart nginx
```

**Автоматизация:** Добавьте в crontab обновление раз в месяц:

```bash
crontab -e

# Каждое 1-е число месяца в 2 AM
0 2 1 * * /home/youruser/overleaf-deployment/update-certs.sh
```

### 5. Доступ с мобильных устройств не работает

**Симптомы:**
- С планшета/телефона сайт не открывается
- Ошибка "Can't reach this page"

**Диагностика:**

1. **Проверка Tailscale на устройстве:**

```
Откройте приложение Tailscale
Убедитесь: статус "Connected"
Проверьте: виден ли компьютер с Overleaf в списке
```

2. **Ping с устройства:**

```
В приложении Tailscale → найдите компьютер → Ping
Если пинг не идет → проблема в сети
```

3. **Проверка по IP (обход DNS):**

На компьютере узнайте Tailscale IP:

```bash
tailscale ip -4
# Например: 100.101.102.103
```

На планшете откройте в браузере:

```
https://100.101.102.103
```

Если открылось → проблема в MagicDNS, используйте IP.

Если не открылось → проверьте Firewall Windows:

```powershell
# В Windows PowerShell от Администратора
netsh advfirewall firewall add rule name="Tailscale WSL" dir=in action=allow protocol=TCP localport=443
```

### 6. Компиляция LaTeX не работает

**Симптомы:**
- PDF не генерируется
- Ошибка "Compilation timeout" или "Failed to compile"

**Решение:**

```bash
# Проверка логов компилятора
overleaf-logs-service clsi

# Проверка свободного места
df -h

# Проверка памяти
free -h

# Перезапуск CLSI (компилятор LaTeX)
docker compose restart clsi

# Проверка TeX Live
overleaf-shell
pdflatex --version
exit
```

### 7. Медленная работа или зависания

**Возможные причины:**
- Недостаточно RAM (Overleaf требует минимум 4GB)
- Медленный диск
- Много проектов/файлов

**Решение:**

```bash
# Проверка использования ресурсов
docker stats

# Очистка неиспользуемых данных Docker
docker system prune -a --volumes

# Перезапуск Redis (кеш)
docker compose restart redis

# Увеличение памяти для WSL (в Windows создайте файл .wslconfig):
# C:\Users\YourUser\.wslconfig
[wsl2]
memory=8GB
processors=4
```

---

## Ссылки на ресурсы

### Официальная документация

- **Overleaf Toolkit:** https://github.com/overleaf/toolkit
- **Quick Start Guide:** https://github.com/overleaf/toolkit/blob/master/doc/quick-start-guide.md
- **Configuration:** https://github.com/overleaf/toolkit/blob/master/doc/configuration.md
- **Overleaf Wiki:** https://github.com/overleaf/overleaf/wiki

### Tailscale

- **Официальный сайт:** https://tailscale.com
- **Документация по сертификатам:** https://tailscale.com/kb/1153/enabling-https/
- **Установка в Linux:** https://tailscale.com/download/linux

### Docker

- **Установка Docker Engine в Ubuntu:** https://docs.docker.com/engine/install/ubuntu/
- **Docker Compose документация:** https://docs.docker.com/compose/
- **Docker в WSL best practices:** https://docs.docker.com/desktop/wsl/

### WSL

- **Официальная документация WSL:** https://learn.microsoft.com/en-us/windows/wsl/
- **WSL2 networking:** https://learn.microsoft.com/en-us/windows/wsl/networking

### LaTeX и TeX Live

- **CTAN (TeX Archive):** https://ctan.org
- **TeX Live Manager:** https://www.tug.org/texlive/tlmgr.html

---

## Заключение

Поздравляем! Вы настроили полнофункциональный Overleaf сервер с безопасным SSL доступом через Tailscale. Теперь вы можете:

✅ Работать с LaTeX документами из любой точки мира
✅ Получать доступ с любых устройств (компьютер, планшет, телефон)
✅ Безопасно хранить документы на собственном сервере
✅ Использовать полный набор TeX Live пакетов
✅ Управлять сервером через удобные ZSH алиасы

**Следующие шаги:**

1. Добавьте URL в закладки браузера
2. Настройте автоматический бэкап (раздел "Резервное копирование")
3. Установите Tailscale на мобильные устройства
4. Изучите документацию LaTeX для создания профессиональных документов

**Нужна помощь?**

- Проверьте раздел "Диагностика проблем"
- Запустите `overleaf-doctor` для автоматической диагностики
- Изучите логи: `overleaf-logs`
- Посетите официальный репозиторий: https://github.com/overleaf/toolkit/issues

Удачной работы с LaTeX! 📝✨
