-- 04_verify.sql : kiểm tra một database chi nhánh (store_dong|tay|nam|bac). In PASS/FAIL từng mục;
-- thoát lỗi (psql exit code != 0) nếu có mục FAIL. Chạy sau 01 -> 02 -> 05 -> 03.

\set ON_ERROR_STOP on

SELECT upper(replace(current_database(), 'store_', '')) AS region \gset

CREATE TEMP TABLE _chk (id serial, name text, ok boolean);

-- 1. Đủ 14 bảng nghiệp vụ, không có bảng nào khác
INSERT INTO _chk (name, ok)
SELECT 'Đủ 14 bảng nghiệp vụ', count(*) = 14
FROM information_schema.tables
WHERE table_schema = 'public' AND table_type = 'BASE TABLE'
  AND table_name IN ('region','store','employee','category','supplier','product','promotion',
                     'promotion_product','customer','sales_order','order_item','inventory',
                     'purchase_order','stock_transfer');

INSERT INTO _chk (name, ok)
SELECT 'Không có bảng nào ngoài 14 bảng', count(*) = 14
FROM information_schema.tables
WHERE table_schema = 'public' AND table_type = 'BASE TABLE';

-- 2. Danh mục đầy đủ
INSERT INTO _chk (name, ok)
SELECT 'Danh mục có 30 sản phẩm, 7 category, 5 supplier, 4 region, 4 store',
       (SELECT count(*) FROM product) = 30 AND (SELECT count(*) FROM category) = 7
       AND (SELECT count(*) FROM supplier) = 5 AND (SELECT count(*) FROM region) = 4
       AND (SELECT count(*) FROM store) = 4;

-- 3. Số vàng SP001
INSERT INTO _chk (name, ok)
SELECT 'Số vàng SP001 đúng mốc của miền ' || :'region',
       (SELECT coalesce(sum(quantity), 0) FROM order_item WHERE product_id = 'SP001')
       = (CASE :'region' WHEN 'DONG' THEN 20 WHEN 'TAY' THEN 15 WHEN 'NAM' THEN 10 WHEN 'BAC' THEN 5 END);

-- 4. Dữ liệu giao dịch chỉ thuộc cửa hàng của miền này
INSERT INTO _chk (name, ok)
SELECT 'Dữ liệu giao dịch chỉ thuộc store_id = ' || :'region',
       (SELECT count(*) FROM sales_order    WHERE store_id      <> :'region')
     + (SELECT count(*) FROM employee       WHERE store_id      <> :'region')
     + (SELECT count(*) FROM customer       WHERE home_store_id <> :'region')
     + (SELECT count(*) FROM inventory      WHERE store_id      <> :'region')
     + (SELECT count(*) FROM purchase_order WHERE store_id      <> :'region') = 0;

-- 5. total_amount khớp tổng dòng chi tiết (mọi đơn, mọi đơn đều có dòng)
INSERT INTO _chk (name, ok)
SELECT 'total_amount khớp tổng các dòng order_item (mọi đơn)',
       NOT EXISTS (SELECT 1
                   FROM sales_order o
                   JOIN (SELECT order_id, SUM(quantity * unit_price - discount) AS t
                         FROM order_item GROUP BY order_id) s ON s.order_id = o.order_id
                   WHERE o.total_amount <> s.t)
       AND NOT EXISTS (SELECT 1 FROM sales_order o
                       WHERE NOT EXISTS (SELECT 1 FROM order_item i WHERE i.order_id = o.order_id));

-- 6. Hàng sắp hết và đơn pending để màn hình/ETL có dữ liệu
INSERT INTO _chk (name, ok)
SELECT 'Có ít nhất 3 mặt hàng sắp hết (quantity <= reorder_level)',
       (SELECT count(*) FROM inventory WHERE store_id = :'region' AND quantity <= reorder_level) >= 3;

INSERT INTO _chk (name, ok)
SELECT 'Có đơn ở trạng thái pending', EXISTS (SELECT 1 FROM sales_order WHERE status = 'pending');

-- 7. Dữ liệu lớn
INSERT INTO _chk (name, ok)
SELECT 'Có từ 50.000 đơn trở lên', (SELECT count(*) FROM sales_order) >= 50000;

-- 8. Chỉ mục Bảng 5.1
INSERT INTO _chk (name, ok)
SELECT 'Đủ 6 chỉ mục theo Bảng 5.1', count(*) = 6
FROM pg_indexes
WHERE schemaname = 'public'
  AND indexname IN ('idx_sales_order_store_date', 'idx_sales_order_customer', 'idx_order_item_product',
                    'idx_inventory_low', 'idx_product_category_status', 'idx_customer_phone');

INSERT INTO _chk (name, ok)
SELECT 'product.sku có chỉ mục UNIQUE',
       EXISTS (SELECT 1 FROM pg_indexes
               WHERE schemaname = 'public' AND tablename = 'product'
                 AND indexdef ILIKE 'CREATE UNIQUE INDEX%(sku)%');

-- 9. Kế hoạch truy vấn dùng chỉ mục
--    (inventory chỉ có 30 dòng nên planner tự chọn Seq Scan; tắt seqscan để chứng minh partial index dùng được)
DO $$
DECLARE
    v_store text := upper(replace(current_database(), 'store_', ''));
    v_line  text;
    v_plan1 text := '';
    v_plan2 text := '';
BEGIN
    FOR v_line IN EXECUTE format(
        'EXPLAIN SELECT sum(total_amount) FROM sales_order WHERE store_id = %L AND order_date >= now() - interval ''7 days''',
        v_store)
    LOOP
        v_plan1 := v_plan1 || v_line || E'\n';
    END LOOP;

    PERFORM set_config('enable_seqscan', 'off', true);
    FOR v_line IN EXECUTE format(
        'EXPLAIN SELECT product_id, quantity FROM inventory WHERE store_id = %L AND quantity <= reorder_level',
        v_store)
    LOOP
        v_plan2 := v_plan2 || v_line || E'\n';
    END LOOP;
    PERFORM set_config('enable_seqscan', 'on', true);

    INSERT INTO _chk (name, ok) VALUES
        ('Doanh thu theo cửa hàng + 7 ngày dùng Index/Bitmap Index Scan (không Seq Scan trên sales_order)',
         v_plan1 ~ '(Bitmap )?Index (Only )?Scan' AND v_plan1 !~ 'Seq Scan on sales_order'),
        ('Truy vấn hàng sắp hết dùng partial index idx_inventory_low',
         v_plan2 ~ 'idx_inventory_low');
END
$$;

SELECT name AS "Kiểm tra", CASE WHEN ok THEN 'PASS' ELSE 'FAIL' END AS "Kết quả"
FROM _chk ORDER BY id;

\echo
\echo '--- EXPLAIN (ANALYZE, BUFFERS): doanh thu cửa hàng trong 7 ngày gần nhất ---'
EXPLAIN (ANALYZE, BUFFERS)
SELECT sum(total_amount) FROM sales_order
WHERE store_id = :'region' AND order_date >= now() - interval '7 days';

\echo
\echo '--- EXPLAIN (ANALYZE, BUFFERS): hàng sắp hết (tắt seqscan để thấy partial index) ---'
SET enable_seqscan = off;
EXPLAIN (ANALYZE, BUFFERS)
SELECT product_id, quantity FROM inventory
WHERE store_id = :'region' AND quantity <= reorder_level;
RESET enable_seqscan;

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM _chk WHERE ok IS NOT TRUE) THEN
        RAISE EXCEPTION 'VERIFY FAIL: có mục không đạt (xem bảng kết quả phía trên)';
    END IF;
END
$$;

\echo 'VERIFY PASS'
