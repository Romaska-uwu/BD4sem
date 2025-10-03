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













