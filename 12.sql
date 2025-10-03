-- Функция с селектами из тбалиц
-- 1.  Первый селект должен вернуть дату найма и количество дней месяцев и лет которые прогшли до настоящего времени
SELECT 
    NAME,
    HIRE_DATE,
    TRUNC(MONTHS_BETWEEN(SYSDATE, HIRE_DATE)/12) AS YEARS_SINCE_HIRE,
    MOD(TRUNC(MONTHS_BETWEEN(SYSDATE, HIRE_DATE)), 12) AS MONTHS_SINCE_HIRE,
    TRUNC(SYSDATE - HIRE_DATE) AS DAYS_SINCE_HIRE
FROM 
    SALESREPS;
-- 2. Вернуть дату найма в разных форматах, например 01.01.1987 потом 01 января 2007 и третий вариант 
SELECT
    NAME,
    TO_CHAR (HIRE_DATE, 'DD.MM.YYYY') AS FORMAT1,
    TO_CHAR (HIRE_DATE, 'DD Month YYYY') AS FORMAT2,
    TO_CHAR (HIRE_DATE, 'DD Month Year') AS FORMAT3
FROM 
    SALESREPS;
-- 3. Заменить букву а большое на букву а маленькое , в фамилиях и именах сотрудников. Два столбца: первое фамилия и имя, во втором измененный вариат
SELECT
    NAME AS ORIGINAL_NAME,
    REPLACE(NAME, 'B', 'b') AS MODIFIED_NAME
FROM 
    SALESREPS;
-- 4. Дополнить список фамилий пробелами до длинны 20
SELECT
    NAME,
    RPAD (NAME, 20, ' ') AS RPAD_NAME
FROM 
    SALESREPS;
-- 5. Обрезать в полученом списки пробелы обратно
SELECT
    NAME,
    RPAD (NAME, 20, ' ') AS RPAD_NAME,
    TRIM(RPAD(NAME, 20, ' ')) AS TRIM_NAME
FROM 
    SALESREPS;
-- 6. Применить функции транк и раунд к датам, пояснить что получилось. Даты безруться из столбца хаэр дэйт
SELECT
    NAME,
    HIRE_DATE,
    TRUNC(HIRE_DATE, 'Year') AS TRUNC_YEAR,
    ROUND(HIRE_DATE, 'Year') AS ROUND_YEAR
FROM 
    SALESREPS;
-- 7. Сформировать эмейл адрес из фамилии и имени сотрудника
SELECT 
    NAME,
    LOWER(SUBSTR(NAME, 1, 1) || REPLACE(SUBSTR(NAME, INSTR(NAME, ' ') + 1), ' ',  '' ) || '@company.com') AS EMAIL
FROM 
    SALESREPS;