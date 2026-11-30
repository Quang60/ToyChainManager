-- 04_verify_hq.sql : kiểm tra database hq (danh mục nguồn + schema analytics).
-- Thoát lỗi (exit code != 0) nếu có mục FAIL.

\set ON_ERROR_STOP on

CREATE TEMP TABLE _chk (id serial, name text, ok boolean);

INSERT INTO _chk (name, ok)
SELECT 'HQ có 7 bảng danh mục/tham chiếu (region, store, category, supplier, product, promotion, promotion_product)',
       count(*) = 7
FROM information_schema.tables
WHERE table_schema = 'public' AND table_type = 'BASE TABLE'
  AND table_name IN ('region','store','category','supplier','product','promotion','promotion_product');

INSERT INTO _chk (name, ok)
SELECT 'Dữ liệu danh mục: 30 sản phẩm, 7 category, 5 supplier, 4 region, 4 store, 3 promotion',
       (SELECT count(*) FROM product) = 30 AND (SELECT count(*) FROM category) = 7
       AND (SELECT count(*) FROM supplier) = 5 AND (SELECT count(*) FROM region) = 4
       AND (SELECT count(*) FROM store) = 4 AND (SELECT count(*) FROM promotion) = 3;

INSERT INTO _chk (name, ok)
SELECT 'Schema analytics có đủ 6 bảng', count(*) = 6
FROM information_schema.tables
WHERE table_schema = 'analytics' AND table_type = 'BASE TABLE'
  AND table_name IN ('fact_sales_order','fact_sales_item','inventory_snapshot',
                     'dim_product_enrichment','etl_run','etl_checkpoint');

INSERT INTO _chk (name, ok)
SELECT 'fact_sales_order có khóa chính (region_id, order_id)',
       (SELECT string_agg(k.column_name, ',' ORDER BY k.ordinal_position)
        FROM information_schema.table_constraints c
        JOIN information_schema.key_column_usage k
          ON k.constraint_name = c.constraint_name AND k.table_schema = c.table_schema
        WHERE c.table_schema = 'analytics' AND c.table_name = 'fact_sales_order'
          AND c.constraint_type = 'PRIMARY KEY') = 'region_id,order_id';

INSERT INTO _chk (name, ok)
SELECT 'inventory_snapshot có khóa chính (region_id, product_id, snapshot_at)',
       (SELECT string_agg(k.column_name, ',' ORDER BY k.ordinal_position)
        FROM information_schema.table_constraints c
        JOIN information_schema.key_column_usage k
          ON k.constraint_name = c.constraint_name AND k.table_schema = c.table_schema
        WHERE c.table_schema = 'analytics' AND c.table_name = 'inventory_snapshot'
          AND c.constraint_type = 'PRIMARY KEY') = 'region_id,product_id,snapshot_at';

INSERT INTO _chk (name, ok)
SELECT 'Có chỉ mục idx_fact_sales_order_region_date',
       EXISTS (SELECT 1 FROM pg_indexes
               WHERE schemaname = 'analytics' AND indexname = 'idx_fact_sales_order_region_date');

SELECT name AS "Kiểm tra", CASE WHEN ok THEN 'PASS' ELSE 'FAIL' END AS "Kết quả"
FROM _chk ORDER BY id;

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM _chk WHERE ok IS NOT TRUE) THEN
        RAISE EXCEPTION 'VERIFY HQ FAIL: có mục không đạt';
    END IF;
END
$$;

\echo 'VERIFY HQ PASS'
