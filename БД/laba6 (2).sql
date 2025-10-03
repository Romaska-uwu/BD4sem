-- 1. Определите местоположение файла параметров инстанса
SELECT value FROM v$parameter WHERE name = 'spfile';

-- 2. Убедитесь в наличии этого файла в операционной системе

-- 3. Сформируйте PFILE с именем SHM_PFILE.ORA. Исследуйте его содержимое.
CREATE PFILE='/opt/oracle/admin/FREE/pfile/SHM_PFILE.ora' FROM SPFILE;
/*
Основные параметры в PFILE:
- db_name: имя базы данных
- control_files: расположение управляющих файлов
- db_block_size: размер блока данных
- memory_target: общая память для SGA и PGA
- processes: максимальное число процессов
- open_cursors: максимальное число открытых курсоров
- undo_tablespace: табличное пространство для отката
*/
-- 4. Измените какой-либо параметр в файле PFILE
-- Откройте файл SHM_PFILE.ORA в текстовом редакторе и измените, например:
-- processes=300 (было 150)

-- 5. Создайте новый SPFILE
-- Создаем временный SPFILE с другим именем
SELECT name, value FROM v$parameter 
WHERE name IN ('spfile', 'pfile', 'memory_target', 'processes');

CREATE SPFILE='/opt/oracle/product/23ai/dbhomeFree/dbs/spfileFIXED.ora' 
FROM PFILE='/opt/oracle/admin/FREE/pfile/SHM_PFILE.ora';

-- 6. Запустите инстанс с новыми параметрами
SHUTDOWN IMMEDIATE;
STARTUP;

-- 7. Вернитесь к прежним значениям параметров другим способом
-- Создаем PFILE из старого SPFILE (если он сохранился)
-- Если использовался memory_target:
ALTER SYSTEM SET memory_target=0 SCOPE=spfile;

-- Укажем конкретные значения для SGA/PGA
ALTER SYSTEM SET sga_target=1G SCOPE=spfile;
ALTER SYSTEM SET pga_aggregate_target=300M SCOPE=spfile;

-- Перезагружаем инстанс
SHUTDOWN IMMEDIATE;
STARTUP;

-- Проверяем ключевые параметры
SHOW PARAMETER memory_target;
SHOW PARAMETER sga_target;
SHOW PARAMETER processes;
SHOW PARAMETER open_cursors;

-- 8. Получите список управляющих файлов
SELECT name FROM v$controlfile;

-- 9. Создайте скрипт для изменения управляющего файла
SELECT name, status FROM v$controlfile;
-- Проверка целостности
ALTER DATABASE VERIFY CONTROLFILE;
-- Проверка списка файлов
SELECT name, status FROM v$controlfile;
-- Если ошибка ORA-00205: "error in identifying control file"
-- Необходимо восстановить control file
-- Создаем SQL-скрипт для добавления нового управляющего файла
-- save_to_script.sql:
/*
ALTER SYSTEM SET control_files=
'/u01/app/oracle/oradata/ORCL/control01.ctl',
'/u01/app/oracle/oradata/ORCL/control02.ctl',
'/u01/app/oracle/oradata/ORCL/control03.ctl'
SCOPE=SPFILE;
*/

-- 10. Определите местоположение файла паролей инстанса
SELECT value FROM v$parameter WHERE name = 'remote_login_passwordfile';

-- 11. Убедитесь в наличии этого файла в операционной системе
-- (Выполняется в командной строке ОС, например:)
-- $ ls $ORACLE_HOME/dbs/orapwORCL

-- 12. Получите перечень директориев для файлов сообщений и диагностики
SELECT name, value FROM v$diag_info;
RECOVER DATABASE USING BACKUP CONTROLFILE;
ALTER DATABASE OPEN RESETLOGS;
ALTER DATABASE BACKUP CONTROLFILE TO TRACE;
-- Текущий статус БД
SELECT name, open_mode, log_mode FROM v$database;
-- Проверка control files
SELECT name, status FROM v$controlfile;
-- Проверка ошибок
SELECT message_text FROM v$diag_alert_ext 
WHERE message_text LIKE '%ORA-%' 
ORDER BY originating_timestamp DESC;
-- Восстановите control file
STARTUP NOMOUNT;
CREATE CONTROLFILE REUSE DATABASE "FREE" RESETLOGS
  MAXLOGFILES 16
  MAXLOGMEMBERS 3
  DATAFILE '/opt/oracle/oradata/FREE/system01.dbf',
           '/opt/oracle/oradata/FREE/sysaux01.dbf'
  LOGFILE GROUP 1 '/opt/oracle/oradata/FREE/redo01.log' SIZE 50M,
           GROUP 2 '/opt/oracle/oradata/FREE/redo02.log' SIZE 50M;
           
           
-- Используйте созданный трейс-файл для восстановления
-- 13. Найдите и исследуйте содержимое протокола работы инстанса (LOG.XML)
-- Путь к файлу:
SELECT value FROM v$parameter WHERE name = 'diagnostic_dest' || '/diag/rdbms/' || 
(SELECT value FROM v$parameter WHERE name = 'db_unique_name') || '/trace/alert_' || 
(SELECT value FROM v$parameter WHERE name = 'db_unique_name') || '.log';

-- Для поиска команд переключения журналов в логе:
-- grep "alter system switch logfile" alert_ORCL.log

-- 14. Найдите и исследуйте содержимое трейса, в который вы сбросили управляющий файл
-- Сброс управляющего файла в трейс:
ALTER SESSION SET EVENTS 'immediate trace name controlf level 12';

-- Путь к трейс-файлу:
SELECT value FROM v$parameter WHERE name = 'user_dump_dest' || '/ora_' || 
(SELECT spid FROM v$process WHERE addr = (SELECT paddr FROM v$session WHERE sid = (SELECT sid FROM v$mystat WHERE rownum = 1))) || '.trc';