create or REPLACE PROCEDURE add_cust(
    p_cust_num in number,
    p_company in varchar,
    p_cust_rep in number,
    p_credit_limit in number
    )
is 
    v_coint number;
    
begin 
    
    if v_coint > 0 then 
    dbms_output.put_line('Данный клиент есть ');
    return;
    end if; 
    
    Select COUNT(*) INTO v_coint from customers where p_cust_num = cust_num;
   if v_coint = 0 then 
    insert into customers(cust_num, company, cust_rep, credit_limit) values( p_cust_num, p_company, p_cust_rep, p_credit_limit) ;
    dbms_output.put_line('Клиент добавлен ');
    return;
    end if;   
    
    EXCEPTION
    when OTHERS then
    dbms_output.put_line('Возможно некоретно введены данные. Пожалусто перепроверт');
    
end;

begin 
 add_cust(2111, 'Oleg' , 103, 50000);
end;

begin 
 add_cust(13113, 'Karianna_Test', 111, 999);
end;

select * from customers;




онтрольные файлы как найти как просмотреть как изменить
файл поролей для чего где лежит как записи оказываются и как изменить 