#!/bin/bash
# install-overleaf.sh - Автоматическая установка Overleaf Community Edition
# с применением готовых конфигурационных файлов

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_ROOT="$(dirname "$SCRIPT_DIR")"

# Поиск последней папки с конфигами (timestamped или обычная)
if ls -d "$BACKUP_ROOT"/configs_* 1>/dev/null 2>&1; then
    # Есть timestamped бэкапы - берем последний
    CONFIG_SOURCE=$(ls -dt "$BACKUP_ROOT"/configs_* | head -1)
    echo "📁 Using timestamped backup: $(basename "$CONFIG_SOURCE")"
else
    # Используем стандартную папку configs
    CONFIG_SOURCE="$BACKUP_ROOT/configs"
    echo "📁 Using standard backup: configs/"
fi

OVERLEAF_CONFIG="$CONFIG_SOURCE/overleaf"
INSTALL_DIR="$HOME/overleaf-deployment"

echo ""
echo "=== Overleaf Community Edition - Автоматическая установка ==="
echo ""

# Проверка наличия готовых конфигов
if [ ! -d "$OVERLEAF_CONFIG" ]; then
    echo "❌ Ошибка: Папка с конфигами Overleaf не найдена: $OVERLEAF_CONFIG"
    echo "   Сначала запустите: ./scripts/backup.sh"
    exit 1
fi

if [ ! -f "$OVERLEAF_CONFIG/overleaf.rc" ] || [ ! -f "$OVERLEAF_CONFIG/nginx.conf" ]; then
    echo "❌ Ошибка: Отсутствуют необходимые конфиги (overleaf.rc или nginx.conf)"
    exit 1
fi

echo "✓ Готовые конфигурационные файлы найдены"
echo ""

# Проверка Docker
echo "[1/7] Проверка Docker..."
if ! command -v docker &> /dev/null; then
    echo "❌ Docker не установлен!"
    echo "   Установите Docker Engine в WSL:"
    echo "   https://docs.docker.com/engine/install/ubuntu/"
    exit 1
fi

if ! docker ps &> /dev/null; then
    echo "❌ Docker daemon не запущен!"
    echo "   Запустите: sudo service docker start"
    exit 1
fi

echo "  ✓ Docker установлен и запущен"

# Проверка существующей установки
if [ -d "$INSTALL_DIR" ]; then
    echo ""
    echo "⚠️  Внимание: Директория $INSTALL_DIR уже существует!"
    read -p "   Удалить и переустановить Overleaf? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "  🗑️  Удаление старой установки..."
        rm -rf "$INSTALL_DIR"
    else
        echo "  ⏭️  Пропуск клонирования toolkit (используем существующую установку)"
        SKIP_CLONE=true
    fi
fi

# Клонирование Overleaf Toolkit
if [ "$SKIP_CLONE" != "true" ]; then
    echo ""
    echo "[2/7] Клонирование Overleaf Toolkit..."
    git clone https://github.com/overleaf/toolkit.git "$INSTALL_DIR"
    echo "  ✓ Toolkit клонирован в $INSTALL_DIR"
else
    echo ""
    echo "[2/7] Использование существующего Toolkit..."
fi

cd "$INSTALL_DIR"

# Инициализация конфигурации (только если конфигов еще нет)
echo ""
echo "[3/7] Инициализация конфигурации..."
if [ ! -f config/overleaf.rc ]; then
    bin/init --tls
    echo "  ✓ Базовая конфигурация создана"
else
    echo "  ⏭️  Конфигурация уже существует, пропуск инициализации"
fi

# Применение готовых конфигов
echo ""
echo "[4/7] Применение готовых конфигурационных файлов..."

# Копирование overleaf.rc
cp "$OVERLEAF_CONFIG/overleaf.rc" config/
echo "  ✓ overleaf.rc (основной конфиг с правильными настройками)"

# Копирование variables.env
if [ -f "$OVERLEAF_CONFIG/variables.env" ]; then
    cp "$OVERLEAF_CONFIG/variables.env" config/
    echo "  ✓ variables.env (переменные окружения контейнеров)"
fi

# Копирование nginx.conf
cp "$OVERLEAF_CONFIG/nginx.conf" config/nginx/
echo "  ✓ nginx.conf (проверенная конфигурация с исправлениями)"

# Копирование version
if [ -f "$OVERLEAF_CONFIG/version" ]; then
    cp "$OVERLEAF_CONFIG/version" config/
    echo "  ✓ version (версия Docker образов)"
fi

# Копирование docker-compose.override.yml (если есть)
if [ -f "$OVERLEAF_CONFIG/docker-compose.override.yml" ]; then
    cp "$OVERLEAF_CONFIG/docker-compose.override.yml" config/
    echo "  ✓ docker-compose.override.yml (кастомизация)"
fi

echo "  ✅ Все конфиги применены успешно!"

# Настройка SSL сертификатов
echo ""
echo "[5/7] Настройка SSL сертификатов..."
echo ""
echo "  Для работы Overleaf через HTTPS необходимы SSL сертификаты от Tailscale."
echo ""
echo "  📋 Инструкция по получению сертификатов:"
echo "     1. Установите и авторизуйтесь в Tailscale (если еще не сделали)"
echo "     2. Узнайте имя вашей машины: tailscale status"
echo "     3. Получите сертификаты: tailscale cert <ваша-машина>.ts.net"
echo "     4. Сертификаты будут созданы в текущей директории"
echo ""

read -p "  Установлены ли у вас SSL сертификаты Tailscale? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo ""
    read -p "  Введите путь к .crt файлу (или перетащите файл): " CERT_PATH
    read -p "  Введите путь к .key файлу (или перетащите файл): " KEY_PATH

    # Удаление кавычек если есть (при drag-and-drop)
    CERT_PATH=$(echo "$CERT_PATH" | tr -d "'\"")
    KEY_PATH=$(echo "$KEY_PATH" | tr -d "'\"")

    if [ -f "$CERT_PATH" ] && [ -f "$KEY_PATH" ]; then
        cp "$CERT_PATH" config/nginx/certs/overleaf_certificate.pem
        cp "$KEY_PATH" config/nginx/certs/overleaf_key.pem
        chmod 644 config/nginx/certs/overleaf_certificate.pem
        chmod 600 config/nginx/certs/overleaf_key.pem
        echo "  ✓ SSL сертификаты установлены"
        SSL_CONFIGURED=true
    else
        echo "  ❌ Файлы не найдены, пропуск установки сертификатов"
        echo "     Вы можете установить их позже вручную"
        SSL_CONFIGURED=false
    fi
else
    echo "  ⏭️  Пропуск установки сертификатов"
    echo "     Установите их позже следующими командами:"
    echo ""
    echo "     cd $INSTALL_DIR"
    echo "     tailscale cert <ваша-машина>.ts.net"
    echo "     cp <машина>.ts.net.crt config/nginx/certs/overleaf_certificate.pem"
    echo "     cp <машина>.ts.net.key config/nginx/certs/overleaf_key.pem"
    echo "     chmod 644 config/nginx/certs/overleaf_certificate.pem"
    echo "     chmod 600 config/nginx/certs/overleaf_key.pem"
    echo ""
    SSL_CONFIGURED=false
fi

# Добавление ZSH алиасов
echo ""
echo "[6/7] Настройка ZSH алиасов для управления..."

if [ -f ~/.zshrc ]; then
    # Проверка существующих алиасов
    if grep -q "OVERLEAF_DIR" ~/.zshrc; then
        echo "  ⏭️  ZSH алиасы уже настроены в ~/.zshrc"
    else
        cat >> ~/.zshrc << 'EOF'

# ============================================
# Overleaf Configuration
# ============================================

export OVERLEAF_DIR="$HOME/overleaf-deployment"

# Добавить плагины для Docker (если еще не добавлены)
# plugins=(git docker docker-compose)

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
    local machine_name=$(tailscale status --json 2>/dev/null | grep -o '"HostName":"[^"]*"' | cut -d'"' -f4)

    if [ -z "$machine_name" ]; then
        echo "Error: Cannot detect Tailscale machine name"
        echo "Run: tailscale status"
        return 1
    fi

    echo "Machine name: $machine_name"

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
    docker exec sharelatex cat /var/www/sharelatex/package.json 2>/dev/null | grep '"version"'
}
EOF
        echo "  ✓ ZSH алиасы добавлены в ~/.zshrc"
        echo "     Примените изменения: source ~/.zshrc"
    fi
else
    echo "  ⚠️  ~/.zshrc не найден (используете bash?)"
    echo "     Алиасы не добавлены автоматически"
fi

# Финальные инструкции
echo ""
echo "[7/7] Завершение установки..."
echo ""
echo "=== ✅ Установка Overleaf завершена! ==="
echo ""
echo "📋 Что было сделано:"
echo "   ✓ Overleaf Toolkit клонирован в $INSTALL_DIR"
echo "   ✓ Применены готовые конфигурационные файлы"
echo "   ✓ ZSH алиасы настроены для удобного управления"

if [ "$SSL_CONFIGURED" = "true" ]; then
    echo "   ✓ SSL сертификаты установлены"
else
    echo "   ⚠️  SSL сертификаты НЕ установлены (требуется ручная настройка)"
fi

echo ""
echo "🚀 Следующие шаги:"
echo ""

if [ "$SSL_CONFIGURED" != "true" ]; then
    echo "1. Установите SSL сертификаты Tailscale:"
    echo "   cd $INSTALL_DIR"
    echo "   tailscale cert <ваша-машина>.ts.net"
    echo "   cp <машина>.ts.net.crt config/nginx/certs/overleaf_certificate.pem"
    echo "   cp <машина>.ts.net.key config/nginx/certs/overleaf_key.pem"
    echo "   chmod 644 config/nginx/certs/overleaf_certificate.pem"
    echo "   chmod 600 config/nginx/certs/overleaf_key.pem"
    echo ""
fi

echo "2. Перезагрузите ZSH для применения алиасов:"
echo "   source ~/.zshrc"
echo ""
echo "3. Запустите Overleaf:"
echo "   overleaf-up"
echo "   (или: cd $INSTALL_DIR && bin/up)"
echo ""
echo "4. Проверьте логи:"
echo "   overleaf-logs"
echo ""
echo "5. Создайте первого администратора:"
echo "   Откройте: https://<ваша-машина>.ts.net/launchpad"
echo "   Или используйте: overleaf-admin admin@example.com"
echo ""
echo "📚 Документация:"
echo "   - Полное руководство: docs/OVERLEAF_SETUP.md"
echo "   - Решение проблем: docs/TROUBLESHOOTING.md (когда будет создан)"
echo ""
echo "💡 Полезные команды:"
echo "   overleaf-status    # Статус контейнеров"
echo "   overleaf-restart   # Перезапуск"
echo "   overleaf-logs      # Просмотр логов"
echo "   overleaf-doctor    # Диагностика проблем"
echo "   overleaf-shell     # Bash в контейнере"
echo ""
echo "Удачной работы с Overleaf! 🎉"
