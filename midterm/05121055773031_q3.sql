use shop_exam;

select c.name as category_name, sum(oi.quantity) as total_qty,sum(oi.quantity * oi.unit_price) as revenue from orders as o inner join order_items as oi 
on oi.order_id=o.order_id inner join products as p on p.product_id=oi.product_id inner join categories as c on c.category_id=p.category_id 
where o.status = 'DELIVERED' and o.order_date>='2025-01-01' and o.order_date< '2026-01-01' group by c.category_id,c.name
having sum(oi.quantity * oi.unit_price)>=150000000 order by revenue DESC