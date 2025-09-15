#!/bin/bash

MONITORING_URL="https://test.com/monitoring/test/api"
LOG_FILE="/var/log/monitoring.log"
STATE_FILE="/var/run/test_monitoring.state"

log_message() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> "$LOG_FILE"
}

# СНАЧАЛА: ФИКСАЦИЯ СОСТОЯНИЯ И ПЕРЕЗАПУСКОВ
CURRENT_RUN=$(date +%s)

# 1. ЕСЛИ ФАЙЛА СОСТОЯНИЯ НЕТ → ПЕРЕЗАГРУЗКА ХОСТА
if [[ ! -f "$STATE_FILE" ]]; then
    log_message "СИСТЕМА ЗАГРУЖЕНА: Мониторинг запущен после перезагрузки хоста"
    echo "$CURRENT_RUN" > "$STATE_FILE"
    
    # ПОТОМ: проверка сервера после фиксации перезагрузки
    if ! curl -s -f --max-time 10 "$MONITORING_URL" > /dev/null; then
        log_message "АХТУНГ! Сервер мониторинга $MONITORING_URL недоступен"
    fi
    exit 0
fi

# 2. ЧИТАЕМ ПРЕДЫДУЩЕЕ ВРЕМЯ ЗАПУСКА
PREVIOUS_RUN=$(cat "$STATE_FILE")
TIME_DIFF=$((CURRENT_RUN - PREVIOUS_RUN))

# 3. ЕСЛИ ПРОШЛО >70 СЕКУНД → РУЧНАЯ ОСТАНОВКА ТАЙМЕРА
if [[ "$TIME_DIFF" -gt 70 ]]; then
    log_message "АХТУНГ! Мониторинг был остановлен вручную на ${TIME_DIFF} секунд"
fi

# 4. ОБНОВЛЯЕМ ФАЙЛ СОСТОЯНИЯ (ПОСЛЕ всех проверок)
echo "$CURRENT_RUN" > "$STATE_FILE"

# 5. ПОТОМ: ПРОВЕРКА ДОСТУПНОСТИ СЕРВЕРА
if ! curl -s -f --max-time 10 "$MONITORING_URL" > /dev/null; then
    log_message "АХТУНГ! Сервер мониторинга $MONITORING_URL недоступен"
fi
