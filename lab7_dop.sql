--Отлично! Утилита lsnrctl (Listener Control Utility) в Oracle используется для управления слушателем (Listener), который отвечает за подключение клиентов к серверу БД.  

-- 1. Запуск lsnrctl
--В командной строке (Linux/Windows) выполните:  
lsnrctl

--После этого откроется интерактивная консоль:  
LSNRCTL> 


---

-- 2. Основные команды lsnrctl  

-- 🔹 START – запуск слушателя
LSNRCTL> START [имя_слушателя]  -- если имя не указано, используется LISTENER (по умолчанию)

Пример:  
LSNRCTL> START LISTENER


--# 🔹 STOP – остановка слушателя
LSNRCTL> STOP [имя_слушателя]

Пример:  
LSNRCTL> STOP LISTENER


-- 🔹 STATUS – проверка состояния
--Показывает:
-- - Версию слушателя
-- - Время старта
-- - Параметры подключения (HOST, PORT)
-- - Список зарегистрированных служб (SID, SERVICE_NAMES)
LSNRCTL> STATUS [имя_слушателя]

Пример:  
LSNRCTL> STATUS LISTENER


-- 🔹 SERVICES – список доступных служб
--Показывает, какие БД и сервисы доступны через listener.  
LSNRCTL> SERVICES


-- 🔹 RELOAD – перезагрузка конфигурации без остановки
--Если вы изменили listener.ora, но не хотите останавливать listener:  
LSNRCTL> RELOAD


-- 🔹 SET / SHOW – настройка параметров
-- - Просмотр текущих параметров:  
  bash
  LSNRCTL> SHOW LOG_DIRECTORY  -- показывает путь к логам
  
-- - Изменение параметров:  
  bash
  LSNRCTL> SET LOG_DIRECTORY /new/path
  

-- 🔹 TRACE – включение трассировки
--Полезно для диагностики проблем с подключением.  
LSNRCTL> TRACE ON [LEVEL 16]  -- LEVEL 16 – максимальная детализация
LSNRCTL> TRACE OFF           -- отключение трассировки


-- 🔹 EXIT / QUIT – выход из утилиты
LSNRCTL> EXIT


---

-- 3. Примеры использования
-- Проверка работы listener’а
lsnrctl status

Вывод:  
Connecting to (DESCRIPTION=(ADDRESS=(PROTOCOL=TCP)(HOST=localhost)(PORT=1521)))
STATUS of the LISTENER
------------------------
Alias                     LISTENER
Version                   TNSLSNR for Linux: Version 19.0.0.0.0
Start Date                01-JAN-2024 10:00:00
Uptime                    10 days 2 hr. 30 min.
Trace Level               off
Security                  ON: Local OS Authentication
SNMP                      OFF
Listener Parameter File   /u01/app/oracle/network/admin/listener.ora
Listener Log File         /u01/app/oracle/diag/tnslsnr/hostname/listener/alert/log.xml
Listening Endpoints Summary...
  (DESCRIPTION=(ADDRESS=(PROTOCOL=tcp)(HOST=localhost)(PORT=1521)))
Services Summary...
Service "ORCL" has 1 instance(s).
  Instance "ORCL", status READY, has 1 handler(s) for this service...
The command completed successfully


---

-- 4. Частые проблемы и решения
-- ❌ Ошибка: TNS-12541: TNS:no listener
--Причина: Listener не запущен.  
--Решение:  
lsnrctl start


-- ❌ Ошибка: ORA-12514: TNS:listener does not currently know of service requested
--Причина: Служба БД не зарегистрирована в listener.  
--Решение:  
1. Проверить, запущена ли БД:  
   sql
   SQL> SELECT status FROM v$instance;
   
2. Если БД работает, но listener её "не видит", попробовать:  
   bash
   lsnrctl reload
   
   или перезапустить listener.  

---

-- 5. Дополнительные команды
- HELP – список всех доступных команд  
- VERSION – версия listener’а  
- CHANGE_PASSWORD – смена пароля (если настроена аутентификация)  
