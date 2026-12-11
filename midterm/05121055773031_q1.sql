use shop_exam;

select c.customer_id,CONCAT(c.first_name, ' ' ,c.last_name),c.mobile,COALESCE(c.city ,'نامشخص') AS city
from customers as c left join orders as o 
on o.customer_id=c.customer_id WHERE c.is_active=1 and o.order_id is null
order by c.customer_id ASC