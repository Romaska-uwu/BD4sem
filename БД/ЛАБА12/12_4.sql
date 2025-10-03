/*Вариант 4.
Разработать хранимые процедуры: 
1. Выборки данных клиента по коду клиента, причем если у клиента быи заказы, то они должныотоброжаться.
Локальная процедура: красиво вывести сведения о заказах клиента.*/

CREATE OR REPLACE PROCEDURE get_customer_details(
    p_cust_num IN NUMBER
    )
IS
    v_count NUMBER;
    
    -- Локальная процедура для вывода заказов
    PROCEDURE print_orders IS
    BEGIN
        FOR o IN (SELECT order_num, order_date, amount FROM orders WHERE cust = p_cust_num) LOOP
            DBMS_OUTPUT.PUT_LINE('Заказ ' || o.order_num || ' от ' ||  TO_CHAR(o.order_date, 'DD.MM.YYYY') || ': ' ||  o.amount || ' руб.');
        END LOOP;
    END print_orders;
    
BEGIN
    SELECT COUNT(*) INTO v_count FROM customers WHERE cust_num = p_cust_num;
    IF v_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Клиент не найден');
        RETURN;
    END IF;
    
    FOR c IN (SELECT company FROM customers WHERE cust_num = p_cust_num) LOOP
        DBMS_OUTPUT.PUT_LINE('Клиент: ' || c.company);
    END LOOP;
    
    -- Вызов локальной процедуры
    print_orders;
    
END;

-- вызовы
BEGIN
    get_customer_details(2103);  -- Клиент с заказами
END;

BEGIN
    get_customer_details(2119);  -- Клиент без заказов  
END;

BEGIN
    get_customer_details(0000);  -- Несуществующий клиент
END;



/* Разработать пользовательские функции:
2. Подсчитать количество товаров различных производителей ценой выше указанной.
Вызвать разработанные процедуры и цункции различными способами с различными параметрами для демонстрации.*/

CREATE OR REPLACE FUNCTION count_products_above_price(
    p_price NUMBER
    ) 
RETURN NUMBER
IS
    v_count NUMBER;
BEGIN
    
    SELECT COUNT(mfr_id) INTO v_count FROM products WHERE price > p_price;
    
    RETURN v_count;
    
EXCEPTION
    WHEN OTHERS THEN
        RETURN -1;
END;

SELECT * FROM products;

SELECT 
count_products_above_price(500) as result500, 
count_products_above_price(1000) as result1000, 
count_products_above_price('null') as resultNull 
FROM DUAL;
