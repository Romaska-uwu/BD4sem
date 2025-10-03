-- Процедура обновления клиента с локальной процедурой
CREATE OR REPLACE PROCEDURE update_customer(
    p_cust_num IN customers.cust_num%TYPE,
    p_company IN customers.company%TYPE DEFAULT NULL
) IS
    
    -- Локальная процедура для вывода информации о клиенте
    PROCEDURE show_customer IS
        v_company customers.company%TYPE;
    BEGIN
        SELECT company INTO v_company FROM customers WHERE cust_num = p_cust_num;
        DBMS_OUTPUT.PUT_LINE('Клиент ' || p_cust_num || ': ' || v_company);
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            DBMS_OUTPUT.PUT_LINE('Клиент ' || p_cust_num || ' не найден');
    END show_customer;

BEGIN
    -- Вызываем локальную процедуру для исходных данных
    DBMS_OUTPUT.PUT('Было: ');
    show_customer;
    
    -- Обновляем данные
    UPDATE customers 
    SET company = NVL(p_company, company)
    WHERE cust_num = p_cust_num;
    
    -- Вызываем локальную процедуру для обновленных данных
    DBMS_OUTPUT.PUT('Стало: ');
    show_customer;
    
    COMMIT;
END;


-- Демонстрация с короткими названиями
BEGIN
    update_customer(2101, 'NewCo');
    update_customer(2102); -- Без изменения названия
    update_customer(0); -- Несуществующий клиент
END;







-- Простая функция для подсчета заказов
CREATE OR REPLACE FUNCTION get_order_count(
    p_emp_id IN NUMBER,
    p_start_date IN DATE DEFAULT DATE '2000-01-01',
    p_end_date IN DATE DEFAULT SYSDATE
) RETURN NUMBER IS
    v_emp_exists NUMBER;
    v_order_count NUMBER;
BEGIN
    -- Проверка существования сотрудника
    SELECT COUNT(*) INTO v_emp_exists FROM salesreps WHERE empl_num = p_emp_id;
    IF v_emp_exists = 0 THEN
        RETURN -1;
    END IF;
    
    -- Подсчет заказов за период
    SELECT COUNT(*) INTO v_order_count 
    FROM orders 
    WHERE rep = p_emp_id 
    AND order_date BETWEEN p_start_date AND p_end_date;
    
    RETURN v_order_count;
END;

INSERT INTO SALESREPS VALUES (200,'Nancy Angelli',49,22,'Sales Rep','2006-11-14',108,300000.00,186042.00);

-- Демонстрация работы функции
BEGIN
    -- Различные способы вызова
    DBMS_OUTPUT.PUT_LINE('1. Все заказы сотрудника 101: ' || get_order_count(101));
    DBMS_OUTPUT.PUT_LINE('2. Несуществующий сотрудник: ' || get_order_count(999));
    DBMS_OUTPUT.PUT_LINE('3. Заказы за 2008 год: ' || get_order_count(105, DATE '2008-01-01', DATE '2008-12-31'));
    DBMS_OUTPUT.PUT_LINE('4. Без заказов: ' || get_order_count(110)); -- У Тома Снайдера мало заказов
END;


-- Вызов из SELECT
SELECT empl_num, name, get_order_count(empl_num) as orders_count
FROM salesreps;

-- Вызов с явным указанием дат
SELECT get_order_count(106, DATE '2007-01-01', DATE '2007-12-31') as orders_2007 FROM DUAL;
