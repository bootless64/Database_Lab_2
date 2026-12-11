-- =========================================================
-- shop_exam | MySQL 8.0 + MariaDB 10.4
-- 10 tables | 5,148 records | Persian sample data
-- Run the whole script in MySQL Workbench / mysql client.
-- =========================================================

SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;

DROP DATABASE IF EXISTS shop_exam;
CREATE DATABASE shop_exam CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE shop_exam;

-- ---------------------------------------------------------
-- 1) Table definitions
-- ---------------------------------------------------------

CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    parent_id INT NULL,
    description VARCHAR(500),
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_categories_name UNIQUE (name),
    CONSTRAINT fk_categories_parent FOREIGN KEY (parent_id)
        REFERENCES categories(category_id) ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE suppliers (
    supplier_id INT AUTO_INCREMENT PRIMARY KEY,
    company_name VARCHAR(150) NOT NULL,
    contact_name VARCHAR(120) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    city VARCHAR(80) NOT NULL,
    email VARCHAR(150) NOT NULL,
    rating DECIMAL(3,2) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT uq_suppliers_company UNIQUE (company_name),
    CONSTRAINT uq_suppliers_phone UNIQUE (phone),
    CONSTRAINT uq_suppliers_email UNIQUE (email),
    CONSTRAINT chk_suppliers_rating CHECK (rating BETWEEN 0 AND 5)
) ENGINE=InnoDB;

CREATE TABLE employees (
    employee_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(80) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    national_code CHAR(10) NOT NULL,
    job_title VARCHAR(100) NOT NULL,
    manager_id INT NULL,
    hire_date DATE NOT NULL,
    salary DECIMAL(14,2) NOT NULL,
    email VARCHAR(150) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT uq_employees_national_code UNIQUE (national_code),
    CONSTRAINT uq_employees_email UNIQUE (email),
    CONSTRAINT fk_employees_manager FOREIGN KEY (manager_id)
        REFERENCES employees(employee_id) ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT chk_employees_salary CHECK (salary > 0)
) ENGINE=InnoDB;

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(80) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    mobile VARCHAR(20) NOT NULL,
    email VARCHAR(150) NOT NULL,
    gender ENUM('زن','مرد','نامشخص') NOT NULL DEFAULT 'نامشخص',
    birth_date DATE NULL,
    city VARCHAR(80) NULL,
    register_date DATE NOT NULL,
    customer_type ENUM('عادی','طلایی','ویژه') NOT NULL DEFAULT 'عادی',
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT uq_customers_mobile UNIQUE (mobile),
    CONSTRAINT uq_customers_email UNIQUE (email)
) ENGINE=InnoDB;

CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    sku VARCHAR(30) NOT NULL,
    product_name VARCHAR(180) NOT NULL,
    category_id INT NOT NULL,
    supplier_id INT NOT NULL,
    brand VARCHAR(100) NOT NULL,
    unit_price DECIMAL(14,2) NOT NULL,
    cost_price DECIMAL(14,2) NOT NULL,
    discount_percent DECIMAL(5,2) NOT NULL DEFAULT 0,
    stock_qty INT NOT NULL DEFAULT 0,
    reorder_level INT NOT NULL DEFAULT 5,
    weight_grams INT NOT NULL DEFAULT 100,
    color VARCHAR(60),
    warranty_months INT NOT NULL DEFAULT 0,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    launch_date DATE NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uq_products_sku UNIQUE (sku),
    CONSTRAINT fk_products_category FOREIGN KEY (category_id)
        REFERENCES categories(category_id),
    CONSTRAINT fk_products_supplier FOREIGN KEY (supplier_id)
        REFERENCES suppliers(supplier_id),
    CONSTRAINT chk_products_price CHECK (unit_price > 0 AND cost_price > 0),
    CONSTRAINT chk_products_discount CHECK (discount_percent BETWEEN 0 AND 100),
    CONSTRAINT chk_products_stock CHECK (stock_qty >= 0 AND reorder_level >= 0),
    CONSTRAINT chk_products_weight CHECK (weight_grams > 0),
    CONSTRAINT chk_products_warranty CHECK (warranty_months >= 0)
) ENGINE=InnoDB;

CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    employee_id INT NOT NULL,
    order_date DATETIME NOT NULL,
    status ENUM('PENDING','PAID','SHIPPED','DELIVERED','CANCELLED','RETURNED') NOT NULL,
    channel ENUM('وب‌سایت','اپلیکیشن','تلفنی','حضوری') NOT NULL,
    shipping_city VARCHAR(80) NOT NULL,
    shipping_cost DECIMAL(12,2) NOT NULL DEFAULT 0,
    discount_amount DECIMAL(14,2) NOT NULL DEFAULT 0,
    delivered_date DATETIME NULL,
    CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    CONSTRAINT fk_orders_employee FOREIGN KEY (employee_id) REFERENCES employees(employee_id),
    CONSTRAINT chk_orders_shipping CHECK (shipping_cost >= 0),
    CONSTRAINT chk_orders_discount CHECK (discount_amount >= 0),
    CONSTRAINT chk_orders_delivery CHECK (
        (status = 'DELIVERED' AND delivered_date IS NOT NULL)
        OR (status <> 'DELIVERED' AND delivered_date IS NULL)
    )
) ENGINE=InnoDB;

CREATE TABLE order_items (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(14,2) NOT NULL,
    discount_percent DECIMAL(5,2) NOT NULL DEFAULT 0,
    CONSTRAINT fk_order_items_order FOREIGN KEY (order_id)
        REFERENCES orders(order_id) ON DELETE CASCADE,
    CONSTRAINT fk_order_items_product FOREIGN KEY (product_id)
        REFERENCES products(product_id),
    CONSTRAINT uq_order_product UNIQUE (order_id, product_id),
    CONSTRAINT chk_order_items_quantity CHECK (quantity > 0),
    CONSTRAINT chk_order_items_price CHECK (unit_price > 0),
    CONSTRAINT chk_order_items_discount CHECK (discount_percent BETWEEN 0 AND 100)
) ENGINE=InnoDB;

CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    amount DECIMAL(14,2) NOT NULL,
    payment_date DATETIME NOT NULL,
    method ENUM('درگاه بانکی','کارت‌خوان','کارت‌به‌کارت','نقدی') NOT NULL,
    status ENUM('SUCCESS','FAILED','REFUNDED') NOT NULL,
    tracking_code VARCHAR(40) NOT NULL,
    CONSTRAINT uq_payments_tracking UNIQUE (tracking_code),
    CONSTRAINT fk_payments_order FOREIGN KEY (order_id)
        REFERENCES orders(order_id) ON DELETE CASCADE,
    CONSTRAINT chk_payments_amount CHECK (amount > 0)
) ENGINE=InnoDB;

CREATE TABLE reviews (
    review_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    customer_id INT NOT NULL,
    rating TINYINT NOT NULL,
    comment_text VARCHAR(1000) NOT NULL,
    review_date DATETIME NOT NULL,
    is_approved BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT uq_reviews_product_customer UNIQUE (product_id, customer_id),
    CONSTRAINT fk_reviews_product FOREIGN KEY (product_id) REFERENCES products(product_id),
    CONSTRAINT fk_reviews_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    CONSTRAINT chk_reviews_rating CHECK (rating BETWEEN 1 AND 5)
) ENGINE=InnoDB;

CREATE TABLE inventory_logs (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    change_qty INT NOT NULL,
    reason ENUM('PURCHASE','ADJUST') NOT NULL,
    log_date DATETIME NOT NULL,
    employee_id INT NOT NULL,
    note VARCHAR(500),
    CONSTRAINT fk_inventory_product FOREIGN KEY (product_id) REFERENCES products(product_id),
    CONSTRAINT fk_inventory_employee FOREIGN KEY (employee_id) REFERENCES employees(employee_id),
    CONSTRAINT chk_inventory_change CHECK (change_qty <> 0)
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- Recursive CTEs are kept at <= 1000 levels for both MySQL 8 and MariaDB 10.4.
-- Larger sequences (1,044 and 1,491) are built by CROSS JOINing two 1..1000 sequences.
-- 2) Data generation procedure
-- ---------------------------------------------------------
DELIMITER $$

CREATE PROCEDURE generate_shop_exam_data()
BEGIN
    DECLARE v_done INT DEFAULT 0;

    -- Categories: 5 root categories + 10 subcategories.
    INSERT INTO categories (name, parent_id, description, created_at)
    WITH RECURSIVE seq AS (
        SELECT 1 AS n
        UNION ALL SELECT n + 1 FROM seq WHERE n < 15
    )
    SELECT
        CASE n
          WHEN 1 THEN 'کالای دیجیتال' WHEN 2 THEN 'خانه و آشپزخانه'
          WHEN 3 THEN 'مد و پوشاک' WHEN 4 THEN 'زیبایی و سلامت'
          WHEN 5 THEN 'ورزش و سفر' WHEN 6 THEN 'موبایل'
          WHEN 7 THEN 'لوازم جانبی موبایل' WHEN 8 THEN 'لپ‌تاپ'
          WHEN 9 THEN 'صوتی و تصویری' WHEN 10 THEN 'لوازم آشپزخانه'
          WHEN 11 THEN 'دکوراسیون' WHEN 12 THEN 'پوشاک مردانه'
          WHEN 13 THEN 'پوشاک زنانه' WHEN 14 THEN 'مراقبت پوست'
          ELSE 'تجهیزات ورزشی' END,
        NULL,
        CONCAT('دسته‌بندی محصولات ', n, ' فروشگاه اینترنتی'),
        TIMESTAMP('2025-01-01 09:00:00') + INTERVAL n DAY
    FROM seq;

    UPDATE categories SET parent_id = CASE
        WHEN category_id BETWEEN 6 AND 7 THEN 1
        WHEN category_id BETWEEN 8 AND 9 THEN 1
        WHEN category_id BETWEEN 10 AND 11 THEN 2
        WHEN category_id BETWEEN 12 AND 13 THEN 3
        WHEN category_id = 14 THEN 4
        WHEN category_id = 15 THEN 5
        ELSE NULL END;

    -- Suppliers: 25 distinct Iranian suppliers.
    INSERT INTO suppliers
        (company_name, contact_name, phone, city, email, rating, is_active)
    WITH RECURSIVE seq AS (
        SELECT 1 AS n UNION ALL SELECT n + 1 FROM seq WHERE n < 25
    )
    SELECT
        CONCAT('شرکت ', ELT(((n-1) MOD 10)+1,'آریا','پارس','سپهر','نگین','فراز','پیشرو','توسعه','دانا','اندیشه','پویان'),
               ' ', n),
        CONCAT(ELT(((n-1) MOD 12)+1,'علی','محمد','رضا','مهدی','زهرا','سارا','نگار','مریم','امیر','حسین','نیما','الهام'),
               ' ', ELT(((n-1) MOD 8)+1,'محمدی','احمدی','رضایی','کریمی','حسینی','مرادی','جعفری','موسوی')),
        CONCAT('09', LPAD(100000000 + n * 7919, 9, '0')),
        ELT(((n-1) MOD 10)+1,'تهران','مشهد','اصفهان','شیراز','تبریز','کرج','رشت','قم','یزد','اهواز'),
        CONCAT('supplier',n,'@example.ir'),
        ROUND(3.2 + ((n * 17) MOD 18) / 10, 2),
        IF(n IN (7,19), FALSE, TRUE)
    FROM seq;

    -- Employees are inserted first without managers, then hierarchy is assigned.
    INSERT INTO employees
        (first_name,last_name,national_code,job_title,manager_id,hire_date,salary,email,is_active)
    WITH RECURSIVE seq AS (
        SELECT 1 AS n UNION ALL SELECT n + 1 FROM seq WHERE n < 20
    )
    SELECT
        ELT(((n-1) MOD 12)+1,'علی','محمد','رضا','مهدی','زهرا','سارا','نگار','مریم','امیر','حسین','نیما','الهام'),
        ELT(((n-1) MOD 10)+1,'محمدی','احمدی','رضایی','کریمی','حسینی','مرادی','جعفری','موسوی','قاسمی','اکبری'),
        LPAD(1000000000 + n * 137,10,'0'),
        CASE WHEN n <= 4 THEN ELT(n,'مدیرعامل','مدیر فروش','مدیر انبار','مدیر مالی')
             ELSE ELT(((n-5) MOD 7)+1,'کارشناس فروش','پشتیبان مشتریان','حسابدار','انباردار','کارشناس محتوا','مسئول ارسال','برنامه‌نویس') END,
        NULL,
        DATE('2020-01-01') + INTERVAL (n*37) DAY,
        CASE WHEN n <= 4 THEN 35000000 + n*1000000
             WHEN n IN (9,17,26) THEN 48000000 + n*100000
             ELSE 18000000 + ((n*13) MOD 15)*1000000 END,
        CONCAT('employee',n,'@shop-exam.ir'),
        IF(n IN (28,29),FALSE,TRUE)
    FROM seq;

    UPDATE employees
       SET manager_id = CASE
           WHEN employee_id <= 4 THEN NULL
           ELSE 1 + ((employee_id - 5) MOD 4)
       END;

    -- Customers: 450; some inactive and some with NULL city.
    INSERT INTO customers
        (first_name,last_name,mobile,email,gender,birth_date,city,register_date,customer_type,is_active)
    WITH RECURSIVE seq AS (
        SELECT 1 AS n UNION ALL SELECT n + 1 FROM seq WHERE n < 450
    )
    SELECT
        ELT(((n-1) MOD 15)+1,'علی','محمد','رضا','مهدی','امیر','حسین','زهرا','سارا','نگار','مریم','فاطمه','نیما','الهام','پارسا','آرزو'),
        ELT(((n-1) MOD 12)+1,'محمدی','احمدی','رضایی','کریمی','حسینی','مرادی','جعفری','موسوی','قاسمی','اکبری','صادقی','رحیمی'),
        CONCAT('09',LPAD(200000000 + n*3571,9,'0')),
        CONCAT('customer',n,'@example.ir'),
        ELT(((n-1) MOD 3)+1,'زن','مرد','نامشخص'),
        DATE('1970-01-01') + INTERVAL ((n*97) MOD 13000) DAY,
        IF(n MOD 13 = 0,NULL,ELT(((n-1) MOD 12)+1,'تهران','مشهد','اصفهان','شیراز','تبریز','کرج','رشت','قم','یزد','اهواز','قزوین','کرمان')),
        DATE('2023-01-01') + INTERVAL ((n*11) MOD 1400) DAY,
        CASE WHEN n MOD 25 = 0 THEN 'ویژه' WHEN n MOD 7 = 0 THEN 'طلایی' ELSE 'عادی' END,
        IF(n MOD 17 = 0,FALSE,TRUE)
    FROM seq;

    -- Products: 200; several per category, variable prices.
    INSERT INTO products
        (sku,product_name,category_id,supplier_id,brand,unit_price,cost_price,
         discount_percent,stock_qty,reorder_level,weight_grams,color,warranty_months,
         is_active,launch_date,created_at,updated_at)
    WITH RECURSIVE seq AS (
        SELECT 1 AS n UNION ALL SELECT n + 1 FROM seq WHERE n < 200
    )
    SELECT
        CONCAT('SKU-',LPAD(n,5,'0')),
        CONCAT(
          ELT(((n-1) MOD 20)+1,'گوشی هوشمند','هدفون بی‌سیم','شارژر سریع','قاب محافظ','لپ‌تاپ','ماوس بی‌سیم','کیبورد','اسپیکر','جاروبرقی','مخلوط‌کن','چراغ مطالعه','کوله‌پشتی','تی‌شرت','کفش ورزشی','مانتو','کرم مرطوب‌کننده','ضدآفتاب','دمبل','قمقمه','ساعت هوشمند'),
          ' مدل ',n),
        1 + ((n-1) MOD 15),
        1 + ((n-1) MOD 25),
        ELT(((n-1) MOD 8)+1,'دیجی‌تک','پارس‌الکتریک','سام‌کالا','آریا','نوآوران','سپهر','نیکان','پیشرو'),
        250000 + ((n*7919) MOD 180)*125000,
        180000 + ((n*7919) MOD 180)*85000,
        (n*3) MOD 31,
        CASE WHEN n=25 THEN 0 WHEN n IN (4,5) THEN 35
             WHEN n MOD 19 = 0 THEN 1 + (n MOD 4)
             ELSE 8 + ((n*7) MOD 75) END,
        5 + (n MOD 18),
        100 + ((n*113) MOD 5000),
        ELT(((n-1) MOD 6)+1,'مشکی','سفید','نقره‌ای','آبی','قرمز','طوسی'),
        (n MOD 25),
        IF(n MOD 23=0,FALSE,TRUE),
        DATE('2022-01-01') + INTERVAL (n*9) DAY,
        TIMESTAMP('2024-01-01 08:00:00') + INTERVAL n DAY,
        TIMESTAMP('2025-01-01 08:00:00') + INTERVAL n DAY
    FROM seq;

    -- Orders: 1,000. 700 delivered orders distributed through every month of 2025.
    -- Remaining orders are spread over 2026, including several PENDING orders.
    INSERT INTO orders
        (customer_id,employee_id,order_date,status,channel,shipping_city,shipping_cost,discount_amount,delivered_date)
    WITH RECURSIVE seq AS (
        SELECT 1 AS n UNION ALL SELECT n + 1 FROM seq WHERE n < 1000
    )
    SELECT
        CASE WHEN n <= 700 THEN 1 + ((n-1) MOD 60)
             ELSE 61 + ((n-701) MOD 369) END,
        5 + ((n-1) MOD 16),
        CASE WHEN n <= 700
             THEN TIMESTAMP('2025-01-01 08:00:00') + INTERVAL ((n-1) MOD 365) DAY
             ELSE TIMESTAMP('2026-01-01 08:00:00') + INTERVAL (n-701) DAY END,
        CASE WHEN n <= 700 THEN 'DELIVERED'
             WHEN n <= 830 THEN 'CANCELLED'
             WHEN n <= 910 THEN 'PENDING'
             WHEN n <= 950 THEN 'RETURNED'
             WHEN n <= 980 THEN 'SHIPPED'
             ELSE 'PAID' END,
        ELT(((n-1) MOD 4)+1,'وب‌سایت','اپلیکیشن','تلفنی','حضوری'),
        ELT(((n-1) MOD 12)+1,'تهران','مشهد','اصفهان','شیراز','تبریز','کرج','رشت','قم','یزد','اهواز','قزوین','کرمان'),
        25000 + (n MOD 8)*10000,
        (n MOD 10)*15000,
        CASE WHEN n <= 700
             THEN TIMESTAMP('2025-01-02 12:00:00') + INTERVAL ((n-1) MOD 365) DAY
             ELSE NULL END
    FROM seq;

    -- 1,941 order lines: first 941 orders have two items, remaining 59 have one.
    INSERT INTO order_items (order_id,product_id,quantity,unit_price,discount_percent)
    WITH RECURSIVE base AS (
        SELECT 1 AS n
        UNION ALL SELECT n + 1 FROM base WHERE n < 1000
    ),
    seq AS (
        SELECT a.n + (b.n - 1) * 1000 AS n
        FROM base AS a
        CROSS JOIN base AS b
        WHERE a.n + (b.n - 1) * 1000 <= 1941
    )
    SELECT
        CASE WHEN n <= 1882 THEN FLOOR((n-1)/2)+1 ELSE n-941 END,
        1 + ((n*37) MOD 200),
        1 + (n MOD 4),
        p.unit_price,
        (n*7) MOD 26
    FROM seq
    JOIN products p ON p.product_id = 1 + ((n*37) MOD 200);

    -- 1,044 payments: 44 orders have two payment attempts.
    INSERT INTO payments (order_id,amount,payment_date,method,status,tracking_code)
    WITH RECURSIVE base AS (
        SELECT 1 AS n
        UNION ALL SELECT n + 1 FROM base WHERE n < 1000
    ),
    seq AS (
        SELECT a.n + (b.n - 1) * 1000 AS n
        FROM base AS a
        CROSS JOIN base AS b
        WHERE a.n + (b.n - 1) * 1000 <= 1044
    )
    SELECT
        CASE WHEN n <= 88 THEN FLOOR((n-1)/2)+1 ELSE n-44 END,
        150000 + ((n*7919) MOD 8000000),
        TIMESTAMP('2025-01-01 10:00:00') + INTERVAL (n*2) HOUR,
        ELT(((n-1) MOD 4)+1,'درگاه بانکی','کارت‌خوان','کارت‌به‌کارت','نقدی'),
        CASE WHEN n <= 880 THEN 'SUCCESS'
             WHEN n <= 1000 THEN 'FAILED' ELSE 'REFUNDED' END,
        CONCAT('TRX-',LPAD(n,9,'0'))
    FROM seq;

    -- 243 reviews, at most one review per customer/product pair.
    INSERT INTO reviews (product_id,customer_id,rating,comment_text,review_date,is_approved)
    WITH RECURSIVE seq AS (
        SELECT 1 AS n UNION ALL SELECT n + 1 FROM seq WHERE n < 243
    )
    SELECT
        1 + ((n-1) MOD 200),
        1 + ((n*11) MOD 429),
        1 + (n MOD 5),
        ELT(((n-1) MOD 8)+1,
            'کیفیت محصول خوب است و از خریدم رضایت دارم.',
            'بسته‌بندی مناسب بود و کالا سالم به دستم رسید.',
            'نسبت به قیمت، ارزش خرید دارد.',
            'ارسال کمی زمان برد اما محصول قابل قبول است.',
            'کیفیت ساخت بهتر از انتظارم بود.',
            'مطابق توضیحات سایت است.',
            'رنگ محصول دقیقاً مطابق تصویر بود.',
            'در مجموع تجربه خرید خوبی داشتم.'),
        TIMESTAMP('2025-02-01 12:00:00') + INTERVAL (n*3) DAY,
        IF(n MOD 5=0,FALSE,TRUE)
    FROM seq;

    -- 210 inventory events: PURCHASE and ADJUST.
    INSERT INTO inventory_logs (product_id,change_qty,reason,log_date,employee_id,note)
    WITH RECURSIVE seq AS (
        SELECT 1 AS n UNION ALL SELECT n + 1 FROM seq WHERE n < 210
    )
    SELECT
        1 + ((n*17) MOD 200),
        CASE WHEN n MOD 4 = 0 THEN -(1 + (n MOD 7))
             ELSE 5 + (n MOD 40) END,
        CASE WHEN n MOD 4 = 0 THEN 'ADJUST' ELSE 'PURCHASE' END,
        TIMESTAMP('2024-01-01 09:00:00') + INTERVAL (n*2) DAY,
        5 + ((n-1) MOD 16),
        CASE WHEN n MOD 4 = 0 THEN 'اصلاح موجودی پس از شمارش انبار'
             ELSE 'ثبت ورود کالای خریداری‌شده از تأمین‌کننده' END
    FROM seq;

END$$
DELIMITER ;

-- Generate all sample data.
CALL generate_shop_exam_data();

-- Optional: keep the generator for reuse, or remove it after successful execution.
-- DROP PROCEDURE generate_shop_exam_data;

-- ---------------------------------------------------------
-- 3) Validation: expected record counts
-- ---------------------------------------------------------
SELECT 'categories' AS table_name, COUNT(*) AS record_count FROM categories
UNION ALL SELECT 'suppliers', COUNT(*) FROM suppliers
UNION ALL SELECT 'employees', COUNT(*) FROM employees
UNION ALL SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'payments', COUNT(*) FROM payments
UNION ALL SELECT 'reviews', COUNT(*) FROM reviews
UNION ALL SELECT 'inventory_logs', COUNT(*) FROM inventory_logs;

-- ---------------------------------------------------------
-- 4) Additional checks for important requirements
-- ---------------------------------------------------------
SELECT COUNT(*) AS delivered_orders_in_2025
FROM orders
WHERE status='DELIVERED' AND order_date >= '2025-01-01' AND order_date < '2026-01-01';

SELECT COUNT(*) AS pending_orders_in_2026
FROM orders
WHERE status='PENDING' AND order_date >= '2026-01-01' AND order_date < '2027-01-01';

SELECT product_id, product_name, stock_qty, reorder_level
FROM products
WHERE is_active=TRUE AND stock_qty <= reorder_level
ORDER BY product_id;

SELECT employee_id, first_name, last_name, salary, manager_id
FROM employees
WHERE manager_id IS NULL
ORDER BY employee_id;

SELECT customer_id, first_name, last_name, city, is_active
FROM customers
WHERE city IS NULL OR is_active=FALSE
ORDER BY customer_id;
