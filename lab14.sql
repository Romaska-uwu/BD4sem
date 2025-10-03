CREATE TABLE employees (
    employee_id NUMBER PRIMARY KEY,
    name VARCHAR2(100),
    salary NUMBER
);

drop TABLE employees;

--Тригер таблицы
CREATE OR REPLACE TRIGGER trg_auto_fill_dates
AFTER INSERT ON employees
BEGIN
    DBMS_OUTPUT.put_line('Тригер таблицы : employees_after_insert');    
END;

--Тригер компаунд
CREATE OR REPLACE TRIGGER trg_simple_employee_operations
FOR INSERT OR UPDATE OR DELETE ON employees
COMPOUND TRIGGER
    BEFORE STATEMENT IS
    BEGIN
        DBMS_OUTPUT.PUT_LINE('Тригер компаунд : Начало операции с сотрудниками');
    END BEFORE STATEMENT;
    
    AFTER EACH ROW IS
    BEGIN
        IF INSERTING THEN
            DBMS_OUTPUT.PUT_LINE('Добавлен новый сотрудник: ' || :NEW.name);
        ELSIF UPDATING THEN
            DBMS_OUTPUT.PUT_LINE('Обновлен сотрудник: ' || :OLD.name);
        ELSIF DELETING THEN
            DBMS_OUTPUT.PUT_LINE('Удален сотрудник: ' || :OLD.name);
        END IF;
    END AFTER EACH ROW;

END;

--Тригер представлени
CREATE OR REPLACE VIEW simple_emp_view AS
SELECT employee_id, name, salary FROM employees;

CREATE OR REPLACE TRIGGER trg_simple_view_insert
INSTEAD OF INSERT ON simple_emp_view
FOR EACH ROW
BEGIN
    INSERT INTO employees (employee_id, name, salary)
    VALUES (:NEW.employee_id, :NEW.name, :NEW.salary);
    DBMS_OUTPUT.PUT_LINE('Тригер представления : Добавлен новый сотрудник через представление: ' || :NEW.name);
END;

--Тестирование
INSERT INTO employees (employee_id, name, salary) VALUES (13, 'Вика', 130000);
INSERT INTO simple_emp_view (employee_id, name, salary) VALUES (17, 'Леша', 170000);
SELECT * FROM employees WHERE employee_id = 14;