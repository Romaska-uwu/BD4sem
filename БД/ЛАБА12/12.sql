CREATE OR REPLACE PROCEDURE add_new_customer(
    p_cust_num IN INTEGER,
    p_company IN VARCHAR2,
    p_cust_rep IN INTEGER DEFAULT NULL,
    p_credit_limit IN NUMBER DEFAULT NULL
)
IS
    v_count INTEGER;
    
    -- Локальная процедура для красивого вывода информации о клиенте
    PROCEDURE print_customer_info IS
        v_cust_data CUSTOMERS%ROWTYPE;
    BEGIN
        SELECT * INTO v_cust_data 
        FROM CUSTOMERS 
        WHERE CUST_NUM = p_cust_num;
        
        DBMS_OUTPUT.PUT_LINE('╔══════════════════════════════════════╗');
        DBMS_OUTPUT.PUT_LINE('║       ИНФОРМАЦИЯ О КЛИЕНТЕ      ║');
        DBMS_OUTPUT.PUT_LINE('╠══════════════════════════════════════╣');
        DBMS_OUTPUT.PUT_LINE('║ Номер клиента: ' || RPAD(v_cust_data.CUST_NUM, 23) || ' ║');
        DBMS_OUTPUT.PUT_LINE('║ Компания: ' || RPAD(v_cust_data.COMPANY, 28) || ' ║');
        DBMS_OUTPUT.PUT_LINE('║ Представитель: ' || RPAD(NVL(TO_CHAR(v_cust_data.CUST_REP), 'Не назначен'), 23) || ' ║');
        DBMS_OUTPUT.PUT_LINE('║ Кредитный лимит: ' || RPAD(NVL(TO_CHAR(v_cust_data.CREDIT_LIMIT), 'Не установлен'), 20) || ' ║');
        DBMS_OUTPUT.PUT_LINE('╚══════════════════════════════════════╝');
    END print_customer_info;

BEGIN
    -- Проверка на дубликат
    SELECT COUNT(*) INTO v_count 
    FROM CUSTOMERS 
    WHERE CUST_NUM = p_cust_num;
    
    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Ошибка: Клиент с номером ' || p_cust_num || ' уже существует!');
    END IF;
    
    -- Вставка нового клиента
    INSERT INTO CUSTOMERS (CUST_NUM, COMPANY, CUST_REP, CREDIT_LIMIT)
    VALUES (p_cust_num, p_company, p_cust_rep, p_credit_limit);
    
    COMMIT;
    
    -- Вывод информации о добавленном клиенте
    print_customer_info;
    
    DBMS_OUTPUT.PUT_LINE('Клиент успешно добавлен!');
    
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        RAISE_APPLICATION_ERROR(-20001, 'Ошибка: Клиент с номером ' || p_cust_num || ' уже существует!');
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END add_new_customer;




BEGIN
    add_new_customer(
        p_cust_num => 9987,
        p_company => 'New Company LLC',
        p_cust_rep => 107,
        p_credit_limit => 7000
    );
END;

BEGIN
    add_new_customer(
        p_cust_num => 2101, -- уже существует
        p_company => 'Duplicate Company',
        p_cust_rep => 106,
        p_credit_limit => 10000
    );
END;

/-----------------------------------------------------------------------------------------------------------------------------------------------------









CREATE OR REPLACE FUNCTION count_products_above_price(
    p_min_price IN NUMBER DEFAULT 0
) 
RETURN NUMBER
IS
    v_count NUMBER;
BEGIN
    SELECT COUNT(DISTINCT PRODUCT_ID)
    INTO v_count
    FROM PRODUCTS
    WHERE PRICE > p_min_price;
    
    RETURN v_count;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 0;
    WHEN OTHERS THEN
        RAISE;
END count_products_above_price;


select * from  PRODUCTS;

-- Все производители
SELECT count_products_above_price(0) as all_manufacturers FROM DUAL;

-- Выше 1000
SELECT count_products_above_price(1000) as above_1000 FROM DUAL;

SELECT 
    count_products_above_price(0) as all_manufacturers,
    count_products_above_price(500) as above_500,
    count_products_above_price(1000) as above_1000,
    count_products_above_price(2000) as above_2000
FROM DUAL;