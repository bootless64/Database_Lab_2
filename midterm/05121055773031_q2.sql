use shop_exam;
select p.sku,p.product_name,c.name as category_name,p.stock_qty,p.reorder_level,(p.reorder_level-p.stock_qty)as shortage
from products as p inner join categories as c on c.category_id=p.category_id WHERE p.is_active=1 and
p.stock_qty<=p.reorder_level order by shortage ASC,p.sku ASC