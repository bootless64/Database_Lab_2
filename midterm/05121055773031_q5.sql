use shop_exam;
select p.product_id,p.product_name,c.name as category_name, p.unit_price,ROUND(AVG(p.unit_price) over (partition by p.category_id)) as category_avg
from products as p inner join categories as c on c.category_id=p.category_id where p.unit_price>(select AVG(p2.unit_price)from products as p2 where p2.category_id=p.category_id) 
order by category_name ASC, p.unit_price DESC