use shop_exam;
-- A:
with monthly_sales as (select date_format(o.order_date, '%Y-%m')as ym,count(distinct o.order_id) as order_count,
sum(oi.quantity * oi.unit_price*(100-oi.discount_percent)/100) as revenue from orders as o inner join order_items as oi 
on oi.order_id=o.order_id where o.status='DELIVERED'     and o.order_date>='2025-01-01' and o.order_date<'2026-01-01' group by 
year(o.order_date),month(o.order_date),date_format(o.order_date, '%Y-%m'))
select ym,order_count,revenue,sum(revenue)over (order by ym rows between unbounded preceding and current row)as ruuning_total,
rank()over(order by revenue DESC)as month_rank from monthly_sales order by ym asc;

-- B:
with customer_year_spending as (select year(o.order_date) as sales_year,c.customer_id,concat(c.first_name, ' ', c.last_name)as 
full_name,sum(oi.quantity*oi.unit_price*(100-oi.discount_percent)/100)as spent from orders as o inner join order_items as oi
on oi.order_id=o.order_id inner join customers as c on c.customer_id=o.customer_id where o.status='DELIVERED' group by year(o.order_date),
c.customer_id,c.first_name,c.last_name),ranked_customers as (select sales_year,customer_id,full_name,spent,row_number()over 
(partition by sales_year order by spent DESC,customer_id ASC)as rn from customer_year_spending)
select sales_year,customer_id,full_name,spent from ranked_customers where rn=1 order by sales_year ASC;