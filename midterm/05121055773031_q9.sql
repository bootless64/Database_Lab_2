use shop_exam;
-- A:
explain select order_id,customer_id,order_date from orders where status = 'PENDING' and order_date>='2026-01-01' order by order_date;
SHOW INDEX FROM orders;

-- B:
create or replace index ix_orders_status_date on orders (status, order_date);
explain select order_id,customer_id,order_date from orders where status = 'PENDING' and order_date>='2026-01-01' order by order_date;
-- C:
SHOW INDEX FROM orders;

-- با ساخت ایندکس ترکیبی روی ستون‌های status و order_date،
-- دیتابیس می‌تواند سفارش‌های دارای وضعیت PENDING و تاریخ موردنظر را سریع‌تر پیدا کند.
-- در نتیجه تعداد ردیف‌های بررسی‌شده کاهش می‌یابد و عملیات جست‌وجو و مرتب‌سازی سریع‌تر انجام می‌شود.