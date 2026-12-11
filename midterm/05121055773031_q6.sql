use shop_exam;

-- A:
create or replace view vw_customer_orders as select c.customer_id,CONCAT(c.first_name, ' ' ,c.last_name) as full_name,c.city,count(o.order_id)as delivered_orders,
Max(o.order_date) as last_order_date from customers as c inner join orders as o on o.customer_id= c.customer_id where o.status='DELIVERED'
group by c.customer_id,c.first_name,c.last_name,c.city;

-- B:
select customer_id,full_name,city,delivered_orders,last_order_date from vw_customer_orders order by delivered_orders DESC, customer_id ASC limit 5;

-- C:
CREATE USER IF NOT EXISTS 'bi_analyst'@'localhost'
IDENTIFIED BY 'Exam#2026';
GRANT SELECT ON shop_exam.vw_customer_orders
TO 'bi_analyst'@'localhost';
-- C.2
SHOW GRANTS FOR 'bi_analyst'@'localhost';
-- C.3
REVOKE SELECT ON shop_exam.vw_customer_orders
FROM 'bi_analyst'@'localhost';
-- C.4
SHOW GRANTS FOR 'bi_analyst'@'localhost';