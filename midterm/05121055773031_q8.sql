use shop_exam;
-- A:
drop trigger if exists trg_items_ai;

DELIMITER $$

create trigger trg_items_ai after insert on order_items for each row begin
    declare v_stock int default null;
    select stock_qty into v_stock from products where product_id = NEW.product_id FOR UPDATE;
    if v_stock is null or v_stock< NEW.quantity then signal sqlstate '45000' set message_text = 'Insufficent stock';
    else update products set stock_qty=stock_qty- NEW.quantity where product_id = new.product_id;
    end if;
End$$
DELIMITER ;

-- B:
start transaction;
insert into orders(customer_id, employee_id, order_date, status, channel,shipping_city, shipping_cost, discount_amount, delivered_date) values
(3, 5, '2026-11-01 10:00:00', 'PENDING', 'وب‌سایت','تهران', 0, 0, NULL);
SET @successful_order_id = LAST_INSERT_ID();
insert into order_items (order_id, product_id, quantity, unit_price, discount_percent)values(@successful_order_id, 4, 2, 3810000, 0),
(@successful_order_id, 5, 1, 2520000, 0);
commit;

SELECT @successful_order_id AS successful_order_id,'COMMIT انجام شد' AS transaction_result;

-- C:
drop procedure if exists sp_test_failed_order;
delimiter $$
create procedure sp_test_failed_order()
begin
    declare v_error_message varchar(255) default '';
    declare exit handler for sqlexception
    begin
        get diagnostics condition 1
            v_error_message = message_text;
        rollback;
        set @failed_order_id=null;
        set @failed_order_id =concat('rollback انجام شد: ', v_error_message);
    end ;

    start transaction;
    insert into orders(customer_id, employee_id, order_date, status, channel,shipping_city, shipping_cost, discount_amount, delivered_date) values
    (3, 5, '2026-11-02 11:00:00', 'PENDING', 'وب‌سایت','تهران', 0, 0, NULL);
    set @failed_order_id=LAST_INSERT_ID();
    insert into order_items (order_id, product_id, quantity, unit_price, discount_percent)values(@failed_order_id, 4, 1, 3810000, 0);
    commit;
    set @failed_transaction_resut='تراکنش COMMIT شد؛ خطایی رخ نداد.';
end$$
delimiter ;

call sp_test_failed_order();

select @failed_transaction_result as failed_transaction_result;

-- D:
select (select count(*)from orders) as total_orders,(select stock_qty from products where product_id=4) as product_4_stock_after_transactions;
