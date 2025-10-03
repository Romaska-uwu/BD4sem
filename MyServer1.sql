
--TASK 1
SELECT name, open_mode, restricted
FROM v$pdbs;
--TASK 2
CREATE TABLESPACE TS_KMN_PDB
    DATAFILE 'TS_KMN_PDB.DBF'
        SIZE 7M
        AUTOEXTEND ON 
        NEXT 5M 
        MAXSIZE 30M;
        
CREATE PLUGGABLE DATABASE KMN_PDB
ADMIN USER U1_KMN_PDB IDENTIFIED BY 123456
ROLES = (CONNECT, RESOURCE)
DEFAULT TABLESPACE TS_KMN_PDB
DATAFILE '/opt/oracle/oradata/FREE/kmn_pdb_users01.dbf' SIZE 500M AUTOEXTEND ON
FILE_NAME_CONVERT = ('/opt/oracle/oradata/FREE/pdbseed/', 
                     '/opt/oracle/oradata/FREE/kmn_pdb/');
--TASK 3        
SHOW PDBS;


SELECT * FROM DBA_TABLESPACES;

ALTER PLUGGABLE DATABASE KMN_PDB OPEN;
ALTER PLUGGABLE DATABASE KMN_PDB SAVE STATE; --AUTOOPEN

ALTER PLUGGABLE DATABASE KMN_PDB CLOSE; -- CLOSE FIRST
DROP PLUGGABLE DATABASE KMN_PDB INCLUDING DATAFILES;
DROP USER C##KMN;

create user C##ABC identified by 12345;

CREATE USER C##KMN IDENTIFIED BY 12345;
GRANT CREATE SESSION TO C##KMN;
SELECT name, cdb 
FROM v$database;

grant create session to U2_KMN_PDB1;
grant create table to U2_KMN_PDB1;


SELECT object_name, object_type
FROM dba_objects
WHERE owner = 'U1_KMN_PDB';

SELECT SID, SERIAL#, USERNAME, STATUS, OSUSER, MACHINE, PROGRAM
FROM V$SESSION
WHERE CON_ID = (SELECT CON_ID FROM V$CONTAINERS WHERE NAME = 'KMN_PDB');

SELECT SID, SERIAL#, USERNAME, STATUS, OSUSER, MACHINE, PROGRAM
FROM V$SESSION
WHERE CON_ID = 1;  -- 1 соответствует CDB

CREATE USER U2_KMN_PDB1 IDENTIFIED BY 12345 










-- Создание табличного пространства для данных
CREATE TABLESPACE DATA_TS 
DATAFILE 'C:\Users\User\Desktop\oracle2\FREE\kmn_pdb/DATA_TS.dbf' 
SIZE 100M AUTOEXTEND ON;

CREATE ROLE APP_ROLE;

CREATE PROFILE SECURE_PROFILE 
LIMIT 
   PASSWORD_LIFE_TIME 30 
   FAILED_LOGIN_ATTEMPTS 5 
   PASSWORD_REUSE_TIME 60 
   PASSWORD_REUSE_MAX 5;
   
CREATE USER U1_KMN_PDB1 IDENTIFIED BY 12345 
DEFAULT TABLESPACE DATA_TS 
TEMPORARY TABLESPACE TEMP 
PROFILE SECURE_PROFILE;

-- Назначьте роль пользователю
GRANT APP_ROLE TO U1_KMN_PDB1;

-- Назначьте необходимые привилегии
GRANT CREATE SESSION TO U1_KMN_PDB1;
GRANT CREATE TABLE TO U1_KMN_PDB1;

ALTER USER U1_KMN_PDB1 QUOTA UNLIMITED ON DATA_TS;

grant create session to U2_KMN_PDB1;
grant create procedure to U2_KMN_PDB1;


--Все табличные пространства
SELECT tablespace_name, status, contents 
FROM dba_tablespaces;

-- Все файлы: перманентные и временные
SELECT file_name, tablespace_name, bytes / 1024 / 1024 AS size_mb 
FROM dba_data_files;
SELECT file_name, tablespace_name, bytes / 1024 / 1024 AS size_mb 
FROM dba_temp_files;

--Все роли и выданные им привилегии
SELECT grantee, granted_role 
FROM dba_role_privs;

--Профили безопасности
SELECT profile, resource_name, limit 
FROM dba_profiles;

-- Все пользователи базы данных и назначенные им роли
SELECT u.username, r.granted_role 
FROM dba_users u
LEFT JOIN dba_role_privs r ON u.username = r.grantee
ORDER BY u.username;


GRANT CREATE SESSION TO C##KMN;
grant create table to C##KMN;
ALTER USER C##KMN QUOTA UNLIMITED ON TS_KMN_PDB;



grant create session to C##ABC;


-- Просмотр объектов пользователя C##KMN
SELECT object_name, object_type
FROM dba_objects
WHERE owner = 'C##KMN';

-- Просмотр объектов пользователя U1_KMN_PDB
SELECT object_name, object_type
FROM dba_objects
WHERE owner = 'U1_KMN_PDB';













