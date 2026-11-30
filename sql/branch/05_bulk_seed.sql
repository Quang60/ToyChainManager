-- 05_bulk_seed.sql : sinh ~50.000 đơn (kèm chi tiết) cho MỘT chi nhánh, để chỉ mục có tác dụng.
-- Tự nhận miền từ tên database (store_dong -> DONG). Chạy lại được: đã đủ dữ liệu thì bỏ qua.
-- Ngày rải trong 12 tháng gần nhất. CHỈ dùng SP002..SP030 để không làm lệch "số vàng" SP001.
-- Thứ tự chạy trong init: 01 -> 02 -> 05 -> 03 -> 04 (nạp dữ liệu lớn trước khi tạo chỉ mục).

\set ON_ERROR_STOP on

SELECT upper(replace(current_database(), 'store_', '')) AS store_id,
       (SELECT count(*) FROM sales_order) >= 50000       AS skip \gset

\if :skip
    \echo '[bulk] Đã có >= 50000 đơn, bỏ qua.'
\else
    \echo '[bulk] Đang sinh 50.000 đơn cho' :store_id '...'
    BEGIN;
    SELECT setseed(0.42);

    CREATE TEMP TABLE _emp ON COMMIT DROP AS
    SELECT employee_id, row_number() OVER (ORDER BY employee_id) - 1 AS rn
    FROM employee WHERE store_id = :'store_id';

    CREATE TEMP TABLE _cus ON COMMIT DROP AS
    SELECT customer_id, row_number() OVER (ORDER BY customer_id) - 1 AS rn
    FROM customer WHERE home_store_id = :'store_id';

    CREATE TEMP TABLE _bo ON COMMIT DROP AS
    SELECT gen_random_uuid() AS order_id,
           g                 AS n,
           now() - make_interval(days => floor(random() * 365)::int)
                 - make_interval(secs => floor(random() * 86400))      AS order_date,
           1 + floor(random() * 4)::int                                AS items,
           random()                                                    AS r1,
           random()                                                    AS r2
    FROM generate_series(1, 50000) AS g;

    CREATE TEMP TABLE _bl ON COMMIT DROP AS
    SELECT o.order_id,
           l AS line_no,
           'SP' || lpad((2 + floor(random() * 29))::int::text, 3, '0') AS product_id,
           1 + floor(random() * 5)::int                                AS quantity
    FROM _bo o
    CROSS JOIN LATERAL generate_series(1, o.items) AS l;

    CREATE TEMP TABLE _bl2 ON COMMIT DROP AS
    SELECT b.order_id, b.line_no, b.product_id, b.quantity, p.unit_price
    FROM _bl b
    JOIN product p ON p.product_id = b.product_id;

    INSERT INTO sales_order (order_id, store_id, customer_id, employee_id, order_date, total_amount, status)
    SELECT o.order_id,
           :'store_id',
           CASE WHEN o.n % 5 = 0 THEN NULL ELSE c.customer_id END,
           e.employee_id,
           o.order_date,
           t.total,
           CASE WHEN o.order_date > now() - interval '2 days' AND o.r1 < 0.3 THEN 'pending'
                WHEN o.r2 < 0.04 THEN 'cancelled'
                ELSE 'completed' END
    FROM _bo o
    JOIN (SELECT order_id, SUM(quantity * unit_price) AS total
          FROM _bl2 GROUP BY order_id) t ON t.order_id = o.order_id
    JOIN _emp e ON e.rn = o.n % (SELECT count(*) FROM _emp)
    JOIN _cus c ON c.rn = o.n % (SELECT count(*) FROM _cus);

    INSERT INTO order_item (order_id, line_no, product_id, quantity, unit_price, discount)
    SELECT order_id, line_no, product_id, quantity, unit_price, 0
    FROM _bl2;

    COMMIT;
    ANALYZE sales_order;
    ANALYZE order_item;
    \echo '[bulk] Xong.'
\endif
