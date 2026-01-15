#!/bin/bash
# clean_system.sh — интерактивная очистка с предварительным просмотром критических пунктов

echo "=== Интерактивная очистка системы ==="
df -h /

# Функция для вопроса yes/no (по умолчанию — да)
ask() {
    read -p "$1 (Y/n): " answer
    case $answer in
        [nN][oO]|[nN]) return 1 ;;
        *) return 0 ;;
    esac
}

# 1. Удаление осиротевших пакетов — ОБЯЗАТЕЛЬНО ПОКАЗАТЬ СПИСОК
echo "=== Проверка осиротевших пакетов (orphans) ==="
orphans=$(pacman -Qdtq)
if [ -z "$orphans" ]; then
    echo "Осиротевших пакетов не найдено."
else
    echo "Найдены следующие осиротевшие пакеты:"
    echo "$orphans"
    echo
    if ask "Удалить эти пакеты?"; then
        echo "Удаление orphans..."
        sudo pacman -Rns $orphans
    else
        echo "Очистка orphans пропущена."
    fi
fi

# 2. Очистка кэша pacman
if ask "Очистить кэш pacman (оставить 3 последние версии каждого пакета)?"; then
    echo "Очистка кэша pacman..."
    paccache -rk3
    paccache -ruk0
fi

# 3. Очистка кэша yay
if ask "Очистить кэш yay (AUR)?"; then
    echo "Очистка кэша yay..."
    yay -Scc
fi

# 4. Очистка пользовательского кэша — ПОКАЗАТЬ СОДЕРЖИМОЕ КОРЗИНЫ
echo "=== Проверка корзины ==="
if [ -d ~/.local/share/Trash/files ] && [ "$(ls -A ~/.local/share/Trash/files 2>/dev/null)" ]; then
    echo "В корзине есть файлы:"
    ls -lh ~/.local/share/Trash/files | head -n 10
    [ "$(ls ~/.local/share/Trash/files | wc -l)" -gt 10 ] && echo "... и ещё файлы"
    echo
fi

if ask "Очистить пользовательский кэш (~/.cache, thumbnails) и корзину?"; then
    echo "Очистка ~/.cache..."
    rm -rf ~/.cache/*
    echo "Очистка thumbnails..."
    rm -rf ~/.thumbnails/*
    echo "Очистка корзины..."
    rm -rf ~/.local/share/Trash/*
else
    echo "Очистка пользовательского кэша и корзины пропущена."
fi

# 5. Очистка /tmp — ПОКАЗАТЬ СОДЕРЖИМОЕ
echo "=== Проверка /tmp ==="
if [ "$(ls -A /tmp 2>/dev/null)" ]; then
    echo "В /tmp есть файлы/папки:"
    ls -lh /tmp | head -n 10
    [ "$(ls /tmp | wc -l)" -gt 10 ] && echo "... и ещё"
    echo
else
    echo "/tmp пуст."
fi

if ask "Очистить /tmp?"; then
    echo "Очистка /tmp..."
    sudo rm -rf /tmp/*
fi

# 6. Очистка Docker
if command -v docker >/dev/null 2>&1; then
    if ask "Очистить неиспользуемые Docker-образы, контейнеры и сети?"; then
        echo "Очистка Docker..."
        docker system prune -f
    fi
else
    echo "Docker не установлен — пропуск"
fi

# 7. Очистка старых логов
if ask "Очистить старые системные логи (старше 1 месяца)?"; then
    echo "Очистка логов journalctl..."
    sudo journalctl --vacuum-time=1month
fi

# Финал
echo "=== Очистка завершена ==="
df -h /
notify-send "Очистка системы" "Готово! Выполнены выбранные действия." -i system-cleanup 2>/dev/null || true

echo "$(date): Интерактивная очистка завершена" >> ~/clean_log.txt
