# Мониторинг доступности сайта test.com

Скрипт для мониторинга доступности веб-сервиса test.com в среде Linux.

## Функциональность
- Запускается при загрузке системы
- Выполняется каждую минуту
- Отправляет HTTPS запросы на сервер мониторинга
- Логирует факт перезагрузки системы и недоступность сервера мониторинга
- Фиксирует ручные остановки мониторинга

## Установка
1. Скопируйте скрипт: `sudo cp test-monitoring.sh /usr/local/bin/`
2. Сделайте исполняемым: `sudo chmod +x /usr/local/bin/test-monitoring.sh`
3. Скопируйте systemd юниты: `sudo cp systemd/* /etc/systemd/system/`
4. Перезагрузите systemd: `sudo systemctl daemon-reload`
5. Включите таймер: `sudo systemctl enable test-monitoring.timer`
6. Запустите таймер: `sudo systemctl start test-monitoring.timer`

## Проверка статуса
- Проверить таймер: `systemctl status test-monitoring.timer`
- Проверить сервис: `systemctl status test-monitoring.service`
- Посмотреть логи: `tail -f /var/log/monitoring.log`

## Файлы
- Скрипт: `/usr/local/bin/test-monitoring.sh`
- Логи: `/var/log/monitoring.log`
- Состояние: `/var/run/test_monitoring.state`

## Особенности работы
- При первой загрузке системы фиксируется факт перезагрузки
- При каждом запуске проверяется доступность https://test.com/monitoring/test/api
- Если сервер недоступен - запись в лог
- Если мониторинг был остановлен более чем на 70 секунд - запись в лог о ручной остановке
