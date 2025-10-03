ALTER SESSION SET "_oracle_script"=TRUE;

-- Создание постоянного табличного пространства
CREATE TABLESPACE TS_PDB
DATAFILE 'TS_PDB.DBF' 
SIZE 10M;

-- Создание временного табличного пространства
CREATE TEMPORARY TABLESPACE TS_PDB_TEMP
TEMPFILE 'TS_PDB_TEMP.DBF' 
SIZE 10M;

-- Создание роли и назначение привилегий
CREATE ROLE RL_PDB;
GRANT CREATE SESSION TO RL_PDB;
GRANT CREATE TABLE TO RL_PDB;
GRANT ALTER ANY TABLE TO RL_PDB;

-- Создание профиля с ограничениями
CREATE PROFILE PF_PDB LIMIT 
  FAILED_LOGIN_ATTEMPTS 5 
  PASSWORD_LIFE_TIME 100;

-- Создание пользователя
CREATE USER U1_SHM_PDB 
IDENTIFIED BY password
DEFAULT TABLESPACE TS_PDB
TEMPORARY TABLESPACE TS_PDB_TEMP
PROFILE PF_PDB
ACCOUNT UNLOCK;

-- Назначение роли пользователю (исправлено GRANT вместо GRANT)
GRANT RL_PDB TO U1_SHM_PDB;

-- Выделение квоты пользователю
ALTER USER U1_SHM_PDB QUOTA 2M ON TS_PDB;