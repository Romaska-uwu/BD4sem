-- Задание 1: Все табличные пространства (включая TEMP и UNDO)
SELECT tablespace_name, status, contents, logging 
FROM dba_tablespaces 
ORDER BY tablespace_name;

-- Задание 2: Все файлы табличных пространств (постоянные, временные и UNDO)
SELECT tablespace_name, file_name, bytes/1024/1024 "Size_MB", status, autoextensible, DECODE(file_id, NULL, 'TEMP', 'PERMANENT') AS file_type
FROM dba_data_files
UNION ALL
SELECT tablespace_name, file_name, bytes/1024/1024 "Size_MB", status, autoextensible, 'TEMP' AS file_type FROM dba_temp_files;

-- Задание 3: Группы журналов повтора и текущая группа
SELECT group#, thread#, sequence#, bytes/1024/1024 "Size_MB", members, status, archived, first_change#, next_change#
FROM v$log
ORDER BY group#;

- Текущая активная группа
SELECT group#, status FROM v$log WHERE status = 'CURRENT';

-- Задание 4: Файлы журналов повтора
SELECT group#, member, type, is_recovery_dest_file, status
FROM v$logfile
ORDER BY group#, member;

ALTER DATABASE DROP LOGFILE GROUP 2;

-- Задание 5: Переключение журналов и анализ SCN
-- Первое переключение
ALTER SYSTEM SWITCH LOGFILE;
SELECT group#, sequence#, status, first_change#, next_change# FROM v$log;
ALTER SYSTEM CHECKPOINT;

-- Задание 6: Создание новой группы журналов
-- Проверяем следующий доступный номер группы
SELECT MAX(group#)+1 AS new_group FROM v$log;

-- Создаем группу (используем номер, полученный выше)
ALTER DATABASE ADD LOGFILE GROUP 2 (
    '/opt/oracle/oradata/FREE/redo2_1.log',
    '/opt/oracle/oradata/FREE/redo2_2.log',
    '/opt/oracle/oradata/FREE/redo2_3.log'
) SIZE 50M;

-- Проверяем создание
SELECT group#, status, member FROM v$logfile WHERE group# = 2;

-- Тестируем новую группу
ALTER SYSTEM SWITCH LOGFILE;
SELECT group#, sequence#, status FROM v$log WHERE group# = 2;

-- Задание 7: Удаление созданной группы
-- Проверяем статус группы 4
SELECT group#, status FROM v$log WHERE group# = 2;

-- Если статус INACTIVE, удаляем
ALTER DATABASE DROP LOGFILE GROUP 2;

-- Удаляем файлы (если Oracle не удалил автоматически)
HOST rm -f /opt/oracle/oradata/FREE/redo05_*.log

-- Проверяем удаление
SELECT group# FROM v$log WHERE group# = 2;
SELECT member FROM v$logfile WHERE group# = 2;

-- Задание 8: Проверка режима архивирования
SELECT name, log_mode, open_mode, database_role
FROM v$database;

-- Задание 9: Номер последнего архива (если архивирование включено)
SELECT 
    MAX(sequence#) AS last_archive,
    COUNT(*) AS archive_count,
    MIN(completion_time) AS oldest_archive,
    MAX(completion_time) AS newest_archive
FROM v$archived_log;

-- Задание 10: Включение архивирования (выполнять по необходимости)

SHUTDOWN IMMEDIATE;
STARTUP MOUNT;
ALTER DATABASE ARCHIVELOG;
ALTER DATABASE OPEN;

SELECT name, value FROM v$parameter 
WHERE name IN ('db_recovery_file_dest', 'db_recovery_file_dest_size');


-- Проверка после включения
SELECT name, log_mode FROM v$database;
SHOW PARAMETER db_recovery_file_dest;

-- Задание 11: Создание и проверка архива
-- Принудительное создание архива

ALTER SYSTEM SET db_recovery_file_dest='/opt/oracle/fra' SCOPE=BOTH;
ALTER SYSTEM SET db_recovery_file_dest_size=10G SCOPE=BOTH;

SELECT log_mode FROM v$database;
ALTER SYSTEM ARCHIVE LOG CURRENT;

-- Информация о созданном архиве
SELECT 
    sequence#,
    name,
    first_change#,
    next_change#,
    completion_time,
    blocks,
    block_size
FROM v$archived_log
ORDER BY sequence# DESC
FETCH FIRST 1 ROWS ONLY;

-- Местоположение архивов
SHOW PARAMETER db_recovery_file_dest;

-- Сравнение SCN
SELECT 
    l.group#,
    l.sequence# AS log_sequence,
    l.first_change# AS log_first_scn,
    a.sequence# AS archive_sequence,
    a.first_change# AS archive_first_scn
FROM v$log l
JOIN v$archived_log a ON l.sequence# = a.sequence#
ORDER BY l.sequence# DESC
FETCH FIRST 5 ROWS ONLY;

-- Задание 12: Отключение архивирования (выполнять по необходимости)

SHUTDOWN IMMEDIATE;
STARTUP MOUNT;
ALTER DATABASE NOARCHIVELOG;
ALTER DATABASE OPEN;


-- Проверка после отключения
SELECT name, log_mode FROM v$database;

-- Задание 13: Управляющие файлы
SELECT 
    name,
    status,
    is_recovery_dest_file,
    block_size,
    file_size_blks
FROM v$controlfile;

-- Задание 14: Анализ управляющего файла
-- Создаем трассировочную копию
ALTER DATABASE BACKUP CONTROLFILE TO TRACE 
AS '/opt/oracle/admin/FREE/trace/controlfile_$(date +%Y%m%d).trc' REUSE;

-- Путь к trace-файлу
SELECT value FROM v$diag_info WHERE name = 'Diag Trace';

-- Основные параметры для анализа:
/*
1. Имя базы данных (DB_NAME)
2. Дата создания контрольного файла
3. Список файлов данных (DATAFILE)
4. Список журналов повтора (LOGFILE)
5. Текущий номер SCN
6. Информация о резервных копиях
7. Параметры символических ссылок (если есть)
*/