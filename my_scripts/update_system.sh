#!/bin/bash
# Оптимизированный скрипт обновлений Arch Linux (версия 2.0 — проверенная и исправленная)
# Что делает:
# 1. Автоматически обновляет ВСЕ официальные пакеты (ядро, glibc, systemd и т.д.)
# 2. Показывает AUR-обновления и позволяет выбрать, что обновлять
# 3. Поддерживает обновление приложения + всех зависимостей по одному имени
# Запуск: ./update_system.sh или через alias: update

set -e  # Останавливает скрипт при любой ошибке

# Цвета для красоты (опционально)
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}Запуск оптимизированного обновления системы...${NC}"

# 1. Установка checkupdates, если нет (безопасный просмотр обновлений)
if ! command -v checkupdates >/dev/null 2>&1; then
    echo -e "${YELLOW}Установка pacman-contrib (checkupdates)...${NC}"
    sudo pacman -S --needed --noconfirm pacman-contrib
fi

# 2. Синхронизация баз
echo -e "${YELLOW}Синхронизация баз пакетов...${NC}"
sudo pacman -Sy --noconfirm > /dev/null 2>&1
yay -Sy > /dev/null 2>&1

# 3. Автоматическое обновление ВСЕХ официальных пакетов (это и есть "системные")
echo -e "${GREEN}Автоматическое обновление всех официальных пакетов (ядро, glibc, systemd и т.д.)...${NC}"
if checkupdates | grep -q .; then
    checkupdates
    echo -e "${YELLOW}Установка обновлений...${NC}"
    sudo pacman -Su --noconfirm
else
    echo "Официальные пакеты уже актуальны."
fi

# 4. Проверка AUR-обновлений
echo -e "${YELLOW}Проверка обновлений AUR-пакетов...${NC}"
aur_updates=$(yay -Qu --aur 2>/dev/null || echo "")
if [ -z "$aur_updates" ]; then
    echo "Нет обновлений для AUR-пакетов."
else
    echo "Доступные AUR-обновления:"
    echo "$aur_updates"
    echo
    read -p "Введите имена AUR-пакетов для обновления (через пробел, или Enter — пропустить): " aur_choice
    if [ -n "$aur_choice" ]; then
        echo -e "${YELLOW}Обновление выбранных AUR-пакетов: $aur_choice${NC}"
        yay -S --noconfirm --needed $aur_choice
    else
        echo "AUR-пакеты пропущены."
    fi
fi

# 5. Финальная проверка зависимостей
echo -e "${YELLOW}Проверка целостности зависимостей...${NC}"
if sudo pacman -Dk 2>&1 | grep -q "missing"; then
    echo -e "${RED}Обнаружены проблемы с зависимостями! Запустите: sudo pacman -Dk${NC}"
else
    echo -e "${GREEN}Зависимости в порядке.${NC}"
fi

echo -e "${GREEN}Обновление завершено успешно!${NC}"