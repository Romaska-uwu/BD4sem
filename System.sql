--лр2


ALTER SESSION SET "_oracle_script" = TRUE


-- Создаем табличное пространство для постонных данных
CREATE TABLESPACE TS_AKP
DATAFILE 'TS_AKP.dbf'
SIZE 7M
AUTOEXTEND ON
NEXT 5M
MAXSIZE 30M;

-- Создаем табличное пространство для временных данных
CREATE TEMPORARY TABLESPACE TS_AKP_TEMP
TEMPFILE 'TS_AKP_TEMP.dbf'
SIZE 5M
AUTOEXTEND ON
NEXT 3M
MAXSIZE 20M;

-- Список всех табличных пространств
SELECT TABLESPACE_NAME
FROM DBA_TABLESPACES;

-- Список всех файлов табличных пространств 
SELECT TABLESPACE_NAME, FILE_NAME
FROM DBA_DATA_FILES;


-- Создание роли
CREATE ROLE RL_AKPCORE;

-- Разрешение на соединение с сервером
GRANT CREATE SESSION TO RL_AKPCORE;

-- Разрешения
GRANT CREATE SESSION TO RL_AKPCORE; --разрешаем соединение с сервером
GRANT CREATE TABLE TO RL_AKPCORE; --разрешаем создание таблиц
GRANT CREATE VIEW TO RL_AKPCORE; --разрешаем создание представлений
GRANT CREATE ANY PROCEDURE TO RL_AKPCORE; --разрешаем создания функций и процедур
GRANT ALTER ANY TABLE TO AKPCORE;

-- Поиск роли в словаре
SELECT ROLE
FROM DBA_ROLES
WHERE ROLE = 'RL_AKPCORE';

-- Поиск всех системных привелегий, назначенные роли
SELECT PRIVILEGE
FROM DBA_SYS_PRIVS
WHERE GRANTEE = 'RL_AKPCORE';

-- Создание проиля безопасности
CREATE PROFILE PF_AKPCORE LIMIT
FAILED_LOGIN_ATTEMPTS 5
PASSWORD_LIFE_TIME 30
PASSWORD_REUSE_TIME 365
PASSWORD_REUSE_MAX 10
PASSWORD_LOCK_TIME 1
PASSWORD_GRACE_TIME 7;

-- Список всех профилей БД
SELECT PROFILE
FROM DBA_PROFILES;

-- Получяем значение всех параметров профиля PF_ AKPCORE
SELECT RESOURCE_NAME, LIMIT
FROM DBA_PROFILES
WHERE PROFILE = 'PF_AKPCORE';

-- Получяем значение всех параметров профиля DEFAULT
SELECT RESOURCE_NAME, LIMIT
FROM DBA_PROFILES
WHERE PROFILE = 'DEFAULT';

-- Создание пользователя AKPCORE
CREATE USER AKPCORE
IDENTIFIED BY QWE123XC
DEFAULT TABLESPACE TS_AKP
TEMPORARY TABLESPACE TS_AKP_TEMP
PROFILE PF_AKPCORE
ACCOUNT UNLOCK;

DROP USER AKPCORE
GRANT RL_AKPCORE TO AKPCORE

ALTER USER AKPCORE QUOTA 2M ON TS_AKP;

ALTER TABLESPACE TS_AKP offline;
ALTER TABLESPACE TS_AKP online;

