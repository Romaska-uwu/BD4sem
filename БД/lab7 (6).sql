-- Размеры областей памяти
SELECT * FROM V$SGA;                    -- SGA
SELECT * FROM V$PGASTAT;                -- PGA статистика
SELECT * FROM V$MEMORY_DYNAMIC_COMPONENTS; -- Динамические компоненты
SELECT * FROM v$sga_dynamic_free_memory; -- объем доступной свободной памяти в SGA.

-- Общая информация о памяти
SELECT * FROM V$MEMORY_RESIZE_OPS;

-- Детальная информация
SELECT COMPONENT, CURRENT_SIZE, MIN_SIZE, MAX_SIZE 
FROM V$MEMORY_DYNAMIC_COMPONENTS 
WHERE CURRENT_SIZE > 0;

-- текущие размеры основных пулов SGA.
SELECT COMPONENT, CURRENT_SIZE 
FROM v$sga_dynamic_components
WHERE CURRENT_SIZE > 0;

-- размеры гранулы для каждого пула.
SELECT COMPONENT, GRANULE_SIZE
FROM v$sga_dynamic_components
WHERE CURRENT_SIZE > 0;

-- максимальный и целевой размер области SGA.
SHOW PARAMETER SGA;
-- Настройки PGA
SHOW PARAMETER PGA_AGGREGATE_TARGET;
SHOW PARAMETER WORKAREA_SIZE_POLICY;

-- размеры пулов КЕЕP, DEFAULT и RECYCLE буферного кэша.
SELECT * FROM v$sga_dynamic_components
WHERE COMPONENT in ('DEFAULT buffer cache', 'KEEP buffer cache', 'RECYCLE buffer cache');

-- таблицу, которая будет помещаться в пул КЕЕP. Продемонстрируйте сегмент таблицы.
CREATE TABLE VDI_T_KEEP (ID INT)
STORAGE (buffer_pool keep);

SELECT SEGMENT_NAME, SEGMENT_TYPE, TABLESPACE_NAME, BUFFER_POOL
FROM USER_SEGMENTS
WHERE SEGMENT_NAME = 'VDI_T_KEEP';

-- таблицу, которая будет кэшироваться в пуле DEFAULT. Продемонстрируйте сегмент таблицы. 
CREATE TABLE VDI_T_DEFAULT (ID INT)
STORAGE (buffer_pool default);

SELECT SEGMENT_NAME, SEGMENT_TYPE, TABLESPACE_NAME, BUFFER_POOL
FROM USER_SEGMENTS
WHERE SEGMENT_NAME = 'VDI_T_DEFAULT';

-- размер буфера журналов повтора.
SHOW PARAMETER log_buffer;

-- размер свободной памяти в большом пуле.
SHOW PARAMETER large_pool_size;

-- режимы текущих соединений с инстансом (dedicated, shared).
SELECT USERNAME, SERVICE_NAME, SERVER
FROM v$session
WHERE USERNAME IS NOT NULL;




-- список работающих в настоящее время серверных процессов.
SELECT * FROM v$process;

-- полный список работающих в настоящее время фоновых процессов.
SELECT *
FROM v$bgprocess
WHERE PADDR != HEXTORAW('00')
ORDER BY NAME;

-- сколько процессов DBWn работает в настоящий момент.
SELECT * FROM v$process WHERE PNAME LIKE 'DBW%';

-- Серверные процессы
SELECT * FROM V$PROCESS WHERE PROGRAM LIKE '%oracle%@%';

-- Информация о сессиях и процессах
SELECT S.SID, S.USERNAME, P.SPID, P.PROGRAM 
FROM V$SESSION S JOIN V$PROCESS P ON S.PADDR = P.ADDR;

-- Активные фоновые процессы
SELECT NAME, DESCRIPTION FROM V$BGPROCESS 
WHERE PADDR != HEXTORAW('00');

-- Просмотр SQL-запросов и их планов выполнения
SELECT SQL_ID, SQL_TEXT, EXECUTIONS 
FROM V$SQL 
WHERE SQL_TEXT LIKE '%SELECT%' 
AND ROWNUM <= 10;

-- Детальный план выполнения
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR('9'));

-- Статистика по SQL
SELECT * FROM V$SQLSTATS;

-- Определите сервисы (точки подключения экземпляра).
SELECT * FROM v$services;

-- Получите известные вам параметры диспетчеров.
SHOW PARAMETER dispatcher;
SHOW PARAMETER shared_server;

-- Задание №17
-- Диспетчер задач -> службы

-- Задание №18
--в cmd винды забиваем "where /R C:\ listener.ora"
--и получаем C:\app\vshma\product\21c\dbhomeXE\network\admin\sample\listener.ora
--           C:\app\vshma\product\21c\homes\OraDB21Home1\network\admin\listener.ora

-- Задание №19
-- в cmd винды пишем lsnrctl, теперь мы можем работать с этой утилитой
--команды в избранных тг

-- Задание №20
-- в утилите пишем команду "SERVICES LISTENER"
-- результат в избранных
--с помощью команды "status" мы можем узнать некоторые сведения

-- Удаление таблиц
DROP TABLE VDI_T_KEEP;
DROP TABLE VDI_T_DEFAULT;
