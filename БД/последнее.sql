-- как найти контрольные файлы
SELECT name FROM v$controlfile;

-- как посмотреть контрольные файлы
SELECT * FROM v$controlfile_record_section;

-- как изменить контрольные файлы

-- Добавить новый контрольный файл
ALTER DATABASE ADD CONTROLFILE '/path/to/new/controlfile.ctl';

-- Переименовать (при перемещении файлов)
ALTER DATABASE RENAME FILE '/old/path/control.ctl' TO '/new/path/control.ctl';




-- как найты файлы поролей
-- Через словарь данных
SELECT * FROM v$pwfile_users;

-- Через параметры
SHOW PARAMETER remote_login_passwordfile;

-- как записи оказываются 

-- Предоставлении SYSDBA привилегий
GRANT SYSDBA TO username;

-- Создании пользователя с административными привилегиями
CREATE USER sysadmin IDENTIFIED BY password;
GRANT SYSDBA TO sysadmin;

-- как изменить/управлять

-- Предоставить SYSDBA привилегии
GRANT SYSDBA TO scott;

-- Отозвать SYSDBA привилегии
REVOKE SYSDBA FROM scott;

-- Просмотреть пользователей с привилегиями
SELECT * FROM v$pwfile_users;

-- Изменить пароль
ALTER USER sys IDENTIFIED BY new_password;

-- Типы файлов паролей:
-- NONE    - не использовать
-- EXCLUSIVE - один экземпляр (по умолчанию)
-- SHARED   - несколько экземпляров

ALTER SYSTEM SET remote_login_passwordfile='EXCLUSIVE' SCOPE=SPFILE;