#!/bin/bash
# setup-tailscale.sh - Автоматическая настройка Tailscale в WSL
# Устанавливает Tailscale, выполняет авторизацию и генерирует SSL сертификаты

set -e

echo ""
echo "=== Tailscale Setup для WSL ==="
echo ""

# Проверка WSL
if ! grep -qi microsoft /proc/version; then
    echo "⚠️  Внимание: Скрипт предназначен для WSL"
    echo "   Вы уверены что хотите продолжить?"
    read -p "   Продолжить? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 0
    fi
fi

# Функция для проверки статуса Tailscale
check_tailscale_status() {
    if tailscale status &> /dev/null; then
        echo "  ✓ Tailscale работает"
        return 0
    else
        echo "  ⚠️  Tailscale не подключен"
        return 1
    fi
}

# [1/5] Проверка существующей установки
echo "[1/5] Проверка Tailscale..."
if command -v tailscale &> /dev/null; then
    echo "  ✓ Tailscale уже установлен"
    TAILSCALE_VERSION=$(tailscale version | head -1)
    echo "    Версия: $TAILSCALE_VERSION"

    if check_tailscale_status; then
        ALREADY_AUTHENTICATED=true
    else
        ALREADY_AUTHENTICATED=false
    fi

    read -p "  Переустановить Tailscale? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        SKIP_INSTALL=false
    else
        SKIP_INSTALL=true
    fi
else
    echo "  ⓘ Tailscale не установлен"
    SKIP_INSTALL=false
    ALREADY_AUTHENTICATED=false
fi

# [2/5] Установка Tailscale
if [ "$SKIP_INSTALL" = "false" ]; then
    echo ""
    echo "[2/5] Установка Tailscale..."

    # Добавление репозитория Tailscale
    echo "  📦 Добавление репозитория Tailscale..."

    # Определение версии Ubuntu
    UBUNTU_VERSION=$(lsb_release -rs)
    if [ "$UBUNTU_VERSION" = "20.04" ]; then
        CODENAME="focal"
    elif [ "$UBUNTU_VERSION" = "22.04" ]; then
        CODENAME="jammy"
    else
        # Fallback на focal для других версий
        CODENAME="focal"
        echo "  ⚠️  Неизвестная версия Ubuntu, используем focal репозиторий"
    fi

    # Добавление GPG ключа
    curl -fsSL https://pkgs.tailscale.com/stable/ubuntu/$CODENAME.noarmor.gpg | \
        sudo tee /usr/share/keyrings/tailscale-archive-keyring.gpg >/dev/null

    # Добавление репозитория
    curl -fsSL https://pkgs.tailscale.com/stable/ubuntu/$CODENAME.tailscale-keyring.list | \
        sudo tee /etc/apt/sources.list.d/tailscale.list

    # Установка
    echo "  📦 Установка пакета Tailscale..."
    sudo apt update -qq
    sudo apt install -y tailscale

    echo "  ✓ Tailscale установлен"
else
    echo ""
    echo "[2/5] Пропуск установки (используем существующую)..."
fi

# [3/5] Запуск Tailscale daemon
echo ""
echo "[3/5] Запуск Tailscale daemon..."

# Проверка systemd
if command -v systemctl &> /dev/null; then
    # Включение автозапуска
    sudo systemctl enable tailscaled &> /dev/null || true

    # Запуск daemon
    if ! sudo systemctl is-active --quiet tailscaled; then
        sudo systemctl start tailscaled
        echo "  ✓ Tailscale daemon запущен"
    else
        echo "  ✓ Tailscale daemon уже запущен"
    fi

    # Проверка статуса
    sleep 2
    if sudo systemctl is-active --quiet tailscaled; then
        echo "  ✓ Daemon работает корректно"
    else
        echo "  ❌ Ошибка запуска daemon"
        echo "     Проверьте: sudo systemctl status tailscaled"
        exit 1
    fi
else
    echo "  ⚠️  systemd не найден, пытаемся запустить вручную..."
    sudo tailscaled &
    sleep 2
fi

# [4/5] Авторизация в Tailscale
echo ""
echo "[4/5] Авторизация в Tailscale..."

if [ "$ALREADY_AUTHENTICATED" = "true" ]; then
    echo "  ✓ Уже авторизован в Tailscale"

    # Показ текущего статуса
    echo ""
    echo "  📊 Текущий статус:"
    tailscale status | head -5

    read -p "  Повторно авторизоваться (смена аккаунта)? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        SKIP_AUTH=true
    else
        SKIP_AUTH=false
        echo "  🔄 Выход из текущего аккаунта..."
        sudo tailscale logout
        sleep 1
    fi
else
    SKIP_AUTH=false
fi

if [ "$SKIP_AUTH" = "false" ]; then
    echo ""
    echo "  🔐 Запуск авторизации..."
    echo ""
    echo "  ╔════════════════════════════════════════════════════════════╗"
    echo "  ║  Tailscale откроет ссылку для авторизации в браузере      ║"
    echo "  ║                                                            ║"
    echo "  ║  📋 Инструкции:                                           ║"
    echo "  ║  1. Скопируйте ссылку из вывода ниже                      ║"
    echo "  ║  2. Откройте её в браузере                                ║"
    echo "  ║  3. Войдите в аккаунт Tailscale (или создайте новый)      ║"
    echo "  ║  4. Разрешите доступ для этой машины                      ║"
    echo "  ║                                                            ║"
    echo "  ║  ⏱️  Ожидайте завершения авторизации...                   ║"
    echo "  ╚════════════════════════════════════════════════════════════╝"
    echo ""

    # Запуск авторизации
    sudo tailscale up

    echo ""
    echo "  ✓ Авторизация завершена"

    # Небольшая пауза для стабилизации подключения
    sleep 2
fi

# Проверка подключения
echo ""
echo "  📊 Проверка подключения..."
if check_tailscale_status; then
    echo ""
    echo "  ✅ Tailscale успешно подключен!"
    echo ""
    echo "  📋 Информация о подключении:"

    # Получение IP адреса
    TAILSCALE_IP=$(tailscale ip -4 2>/dev/null || echo "Недоступен")
    echo "     IPv4: $TAILSCALE_IP"

    # Получение имени машины
    MACHINE_NAME=$(tailscale status --json 2>/dev/null | grep -o '"HostName":"[^"]*"' | head -1 | cut -d'"' -f4 || hostname)

    # Получение полного FQDN
    if [ -n "$MACHINE_NAME" ]; then
        # Попытка получить полный домен из status
        FULL_DOMAIN=$(tailscale status 2>/dev/null | grep "$(hostname)" | awk '{print $2}' || echo "${MACHINE_NAME}.ts.net")
        echo "     Имя машины: $MACHINE_NAME"
        echo "     Домен: $FULL_DOMAIN"
    fi
else
    echo ""
    echo "  ❌ Ошибка: Tailscale не подключен"
    echo "     Попробуйте вручную: sudo tailscale up"
    exit 1
fi

# [5/5] Генерация SSL сертификатов
echo ""
echo "[5/5] Генерация SSL сертификатов..."
echo ""

if [ -z "$FULL_DOMAIN" ]; then
    echo "  ⚠️  Не удалось определить домен машины автоматически"
    echo ""
    read -p "  Введите полное имя машины (например, cryptobear.tail056151.ts.net): " FULL_DOMAIN
fi

echo "  🔐 Генерация сертификатов для: $FULL_DOMAIN"
echo ""

# Создание временной директории для сертификатов
CERT_DIR="$HOME/tailscale-certs"
mkdir -p "$CERT_DIR"
cd "$CERT_DIR"

# Генерация сертификатов
if tailscale cert "$FULL_DOMAIN"; then
    echo ""
    echo "  ✅ SSL сертификаты успешно созданы!"
    echo ""
    echo "  📁 Расположение файлов:"

    CERT_FILE="${FULL_DOMAIN}.crt"
    KEY_FILE="${FULL_DOMAIN}.key"

    if [ -f "$CERT_FILE" ] && [ -f "$KEY_FILE" ]; then
        echo "     Сертификат: $CERT_DIR/$CERT_FILE"
        echo "     Ключ:       $CERT_DIR/$KEY_FILE"

        # Проверка срока действия
        echo ""
        echo "  📅 Информация о сертификате:"
        EXPIRY=$(openssl x509 -in "$CERT_FILE" -noout -enddate 2>/dev/null | cut -d= -f2 || echo "Неизвестно")
        echo "     Действителен до: $EXPIRY"

        # Информация о размере
        CERT_SIZE=$(du -h "$CERT_FILE" | cut -f1)
        KEY_SIZE=$(du -h "$KEY_FILE" | cut -f1)
        echo "     Размер сертификата: $CERT_SIZE"
        echo "     Размер ключа: $KEY_SIZE"
    else
        echo "  ⚠️  Файлы сертификатов не найдены в ожидаемом месте"
        echo "     Проверьте текущую директорию: $(pwd)"
    fi
else
    echo ""
    echo "  ❌ Ошибка генерации сертификатов"
    echo ""
    echo "  Возможные причины:"
    echo "  - Неправильное имя домена"
    echo "  - Машина не активирована в Tailscale Admin Console"
    echo "  - Проблемы с сетью"
    echo ""
    echo "  Попробуйте вручную:"
    echo "  tailscale cert $FULL_DOMAIN"
    exit 1
fi

# Финальные инструкции
echo ""
echo "=== ✅ Настройка Tailscale завершена! ==="
echo ""
echo "📋 Что было сделано:"
echo "   ✓ Tailscale установлен и настроен"
echo "   ✓ Авторизация в аккаунте Tailscale выполнена"
echo "   ✓ SSL сертификаты сгенерированы"
echo ""
echo "🌐 Информация о подключении:"
echo "   IP адрес: $TAILSCALE_IP"
echo "   Домен:    $FULL_DOMAIN"
echo ""
echo "🔐 SSL сертификаты:"
echo "   Директория: $CERT_DIR"
echo "   Сертификат: $CERT_FILE"
echo "   Ключ:       $KEY_FILE"
echo ""
echo "📝 Следующие шаги для Overleaf:"
echo ""
echo "1. Если Overleaf уже установлен, скопируйте сертификаты:"
echo "   cp $CERT_DIR/$CERT_FILE ~/overleaf-deployment/config/nginx/certs/overleaf_certificate.pem"
echo "   cp $CERT_DIR/$KEY_FILE ~/overleaf-deployment/config/nginx/certs/overleaf_key.pem"
echo "   chmod 644 ~/overleaf-deployment/config/nginx/certs/overleaf_certificate.pem"
echo "   chmod 600 ~/overleaf-deployment/config/nginx/certs/overleaf_key.pem"
echo ""
echo "2. Или используйте путь к сертификатам при установке Overleaf:"
echo "   ./scripts/install-overleaf.sh"
echo "   (скрипт спросит о расположении сертификатов)"
echo ""
echo "💡 Полезные команды:"
echo "   tailscale status              # Статус подключения"
echo "   tailscale ip -4               # Ваш Tailscale IPv4"
echo "   tailscale up                  # Подключиться"
echo "   tailscale down                # Отключиться"
echo "   tailscale logout              # Выйти из аккаунта"
echo "   tailscale cert <domain>       # Обновить сертификаты"
echo ""
echo "📚 Документация:"
echo "   Tailscale: https://tailscale.com/kb/"
echo "   SSL Certs: https://tailscale.com/kb/1153/enabling-https/"
echo ""
echo "🔄 Обновление сертификатов:"
echo "   Сертификаты Tailscale действуют 90 дней."
echo "   Для обновления повторно запустите этот скрипт или:"
echo "   cd $CERT_DIR && tailscale cert $FULL_DOMAIN"
echo ""
echo "🎉 Tailscale готов к использованию!"
echo ""
echo "Для использования с Overleaf см. docs/OVERLEAF_SETUP.md"
