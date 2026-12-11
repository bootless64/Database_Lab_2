use shop_exam;

drop procedure if exists sp_customer_level;

DELIMITER $$

create procedure sp_customer_level(in p_customer_id int unsigned,out p_orders int,out p_level varchar(20))
begin
    declare v_customer_count int default 0;
    
    select count(*) into v_customer_count from customers where customer_id=p_customer_id;

    IF v_customer_count=0 THEN signal sqlstate '45000' set message_text = 'Customer not found'; end if;

    select count(*) into p_orders from orders where customer_id=p_customer_id and status='DELIVERED';

    set p_level=case when p_orders>=10 then'طلایی' when p_orders>=5 then 'نفره ای 'when p_orders>=1 then 'برنزی'else 'بدون خرید' end;
End$$

DELIMITER ;

CALL sp_customer_level(1, @n, @lvl);
SELECT 1 AS customer_id, @n AS delivered_orders, @lvl AS customer_level;

CALL sp_customer_level(4, @n, @lvl);
SELECT 4 AS customer_id, @n AS delivered_orders, @lvl AS customer_level;

CALL sp_customer_level(7, @n, @lvl);
SELECT 7 AS customer_id, @n AS delivered_orders, @lvl AS customer_level;

CALL sp_customer_level(9, @n, @lvl);
SELECT 9 AS customer_id, @n AS delivered_orders, @lvl AS customer_level;

-- warning running this section may cause error 
CALL sp_customer_level(9999, @n, @lvl);
SELECT 9999 AS customer_id, @n AS delivered_orders, @lvl AS customer_level;