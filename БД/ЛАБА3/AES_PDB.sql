-- 1. Получение список всех существующих PDB в рамках экземпляра ORA12W. 
-- Определение текущего состояния

-- Работа идет от лица MyServer

SELECT PDB_NAME FROM CDB_PDBS;

-- 2. Создание собственного экземпляра PDB с именем AES_PDB

ALTER SESSION SET CONTAINER=CDB$ROOT;

CREATE PLUGGABLE DATABASE AES0_PDB
ADMIN USER aesadmin IDENTIFIED BY 12345
ROLES=(CONNECT, RESOURCE)
FILE_NAME_CONVERT = ('/opt/oracle/oradata/FREE/pdbseed/', 
'/opt/oracle/oradata/FREE/AES0_PDB/');

--3. Получение списков всех существующих PDB в рамках экземпляра ORA12W

SELECT PDB_NAME, STATUS FROM CDB_PDBS;

-- 4. Подключение к AES_PDB с помощью SQL Developer, создание инфраструктурных 
-- объектов(табличные пространства, роль, профиль безопасности, пользователя с 
-- именем U1_AES_PDB)

-- Работа идет от лица AES_PDB

Select * from v$pdbs;


ALTER DATABASE OPEN;
ALTER PLUGGABLE DATABASE AES0_PDB OPEN;

alter system DISABLE RESTRICTED SESSION;

select * from PDB_PLUG_IN_VIOLATIONS;

exec dbms_pdb.clear_plugin_violations( pdb_name =>'AES0_PDB');

CREATE TABLESPACE TS_AES0_DATA
DATAFILE 'ts_aes0_pdb.dbf'
SIZE 10M AUTOEXTEND ON
NEXT 1M
MAXSIZE 20M;

CREATE TEMPORARY TABLESPACE TS_AES0_PDB_TEMP
TEMPFILE 'ts_aes0_pdb_temp'
SIZE 2M AUTOEXTEND ON
NEXT 1M
MAXSIZE 5M;

CREATE ROLE RL_AES0_PDB;

GRANT CREATE SESSION,
      CREATE TABLE,
      CREATE VIEW,
      CREATE PROCEDURE
      TO RL_AES0_PDB;
      
CREATE PROFILE PF_AES0_PDB LIMIT
PASSWORD_LIFE_TIME 180
SESSIONS_PER_USER 3
FAILED_LOGIN_ATTEMPTS 7
PASSWORD_LOCK_TIME 1
PASSWORD_REUSE_TIME 10
PASSWORD_GRACE_TIME DEFAULT
CONNECT_TIME 180
IDLE_TIME 30;

CREATE USER U0_AES_PDB IDENTIFIED BY 123456
DEFAULT TABLESPACE TS_AES0_DATA QUOTA UNLIMITED ON TS_AES0_DATA
TEMPORARY TABLESPACE TS_AES0_PDB_TEMP
PROFILE PF_AES0_PDB
PASSWORD EXPIRE

GRANT RL_AES0_PDB TO u0_aes_pdb;

-- Разблокировка (если необходимо):
ALTER USER U0_AES_PDB ACCOUNT UNLOCK;

-- Смена пароля (обязательно в кавычках для цифрового пароля):
ALTER USER U0_AES_PDB IDENTIFIED BY "1234567";

-- Убедитесь, что находитесь в нужном PDB:
SHOW CON_NAME

-- Если нужно переключиться:
ALTER SESSION SET CONTAINER = AES0_PDB;

-- 5. Подклюсение к пользователю U1_AES_PDB, с помощью SQL Developer, создание
-- таблицы AES table, добавление в нее строки, выполнение SELECT-запроса к
-- таблице.

-- Работа идет от лица U1_AES_PDB

CREATE TABLE AES_table (
    id NUMBER PRIMARY KEY,
    name VARCHAR2(59)
);

INSERT INTO AES_table (id, name) VALUES (1, 'Alice');
INSERT INTO AES_table (id, name) VALUES (2, 'Bob');
INSERT INTO AES_table (id, name) VALUES (3, 'Charlie');
COMMIT;
SELECT * FROM AES_table;

-- 6. C помощью представлений словоря базы данных определеить, всетабличные 
-- пространства, все файлы (перманентные и временные), все роли (и выданные им
-- привилегии), профили безопастности, всех пользователей базы данных AES_PDB и 
-- назначенные им роли

SELECT TABLESPACE_NAME, STATUS, CONTENTS LOGIN FROM SYS.DBA_TABLESPACES;
SELECT FILE_NAME, TABLESPACE_NAME, BYTES/1024/1024 AS SIZE_MB, AUTOXTENSIBLE FROM DBA_DATA_FILES;
SELECT FILE_NAME, TABLESPACE_NAME, BYTES/1024/1024 AS SIZE_MB, AUTOXTENSIBLE FROM DBA_TEMP_FILES;
SELECT ROLE, AUTHENTICATION_TYPE FROM DBA_ROLES;
SELECT * FROM DBA_ROLES WHERE ROLE LIKE 'RL%';
SELECT USERNAME, ACCOUNT_STATUS, DEFAULT_TABLESPACE, PROFILE FROM DBA_USERS;
SELECT GRANTEE AS USERNAME, GRANTED_ROLE FROM DBA_ROLE_PRIVS;

-- 7. Подключение к CDB-базе данных, создание общего пользователя с именем 
-- C##AES, назначьте ему привилегию, позволяющую подключится к базе данных 
-- AES_PDB.

CREATE USER C##AES0 IDENTIFIED BY 12345 CONTAINER=ALL;
GRANT CREATE SESSION TO C##AES0 CONTAINER=ALL;

-- 8. Выдайте пользователю C##AES привилегию на создание таблицы 

GRANT CREATE TABLE TO C##AES0 CONTAINER=ALL;
-- Права на вставку данных в любые таблицы
GRANT INSERT ANY TABLE TO C##AES0;
-- Права на выбор данных из любых таблиц  
GRANT SELECT ANY TABLE TO C##AES0;
-- Права на обновление любых таблиц
GRANT UPDATE ANY TABLE TO C##AES0;
-- Права на удаление из любых таблиц
GRANT DELETE ANY TABLE TO C##AES0;

-- Предоставить неограниченную квоту
ALTER USER C##AES0 QUOTA UNLIMITED ON USERS;

-- 9. Создайте 2 подключения пользователя C##AES в SQL Developer к CDB-базе 
-- данных и  AES_PDB – базе данных. Проверьте их работоспособность.

-- 10. Подключитесь пользователем C##AES, создайте таблицу и добавьте в нее 
-- данные.

CREATE TABLE test_table (
    id NUMBER PRIMARY KEY,
    name VARCHAR(50)
);
INSERT INTO test_table (id, name) VALUES (1, 'First');
INSERT INTO test_table (id, name) VALUES (2, 'Second');
COMMIT;

-- 11. Просмотрите все объекты, доступные пользователям C##AES и U1_AES_PD.

SELECT * FROM USER_OBJECTS;

-- 12. Назначьте привилегию, разрешающему подключение к XXX_PDB 
-- общему пользователю C##YYY, созданному другим студентом. Убедитесь в 
-- работоспособности  этого пользователя в базе данных XXX_PDB. 

CREATE USER C##SAA IDENTIFIED BY 123123 CONTAINER=ALL;
GRANT CREATE SESSION TO C##SAA CONTAINER=ALL;

-- 13. Подключитесь к пользователю U1_XXX_PDB со своего компьютера, а к 
-- пользователям C##XXX и C##YYY с другого (к XXX_PDB-базе данных). На своем 
-- компьютере получите список всех текущих подключений к XXX_PDB (найдите в 
-- списке созданные вами подключения). На своем компьютере получите список всех 
-- текущих подключений к СDB (найдите в списке созданные вами подключений).

-- 14. Продемонстрируйте преподавателю, работоспособную PDB-базу данных и 
-- созданную инфраструктуру (результаты всех запросов). Покажите файлы PDB-базы 
-- данных (на серверном компьютере).

-- 15. Удалите созданную базу данных AES_PDB. Убедитесь, что все файлы PDB-базы 
-- данных удалены. Удалите пользователя C##AES. Удалите в SQL Developer все 
-- подключения к AES_PDB.

ALTER PLUGGABLE DATABASE AES0_PDB CLOSE IMMEDIATE;
DROP PLUGGABLE DATABASE AES0_PDB INCLUDING DATAFILES;

DROP USER C##AES0 CASCADE;
