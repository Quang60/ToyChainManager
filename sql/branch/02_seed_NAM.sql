-- 02_seed_NAM.sql : dữ liệu mẫu cho database store_nam (miền NAM)
-- Danh mục (region, store, category, supplier, product, promotion) lấy từ common/02_catalog_seed.sql.
-- Dữ liệu giao dịch chỉ thuộc store_id = NAM.
-- SỐ VÀNG: tổng số lượng SP001 bán ở miền này = 10
-- (DONG 20, TAY 15, NAM 10, BAC 5 -> tổng 50). Dữ liệu sinh thêm (05_bulk_seed.sql) KHÔNG dùng SP001.
-- Chạy lại được (ON CONFLICT DO NOTHING).

\set ON_ERROR_STOP on

\ir ../common/02_catalog_seed.sql

BEGIN;

INSERT INTO employee (employee_id, store_id, full_name, role, hire_date) VALUES
  ('NAM-E01', 'NAM', 'Phan Anh Trang', 'manager', '2024-01-11'),
  ('NAM-E02', 'NAM', 'Đặng Ngọc Dũng', 'cashier', '2023-02-12'),
  ('NAM-E03', 'NAM', 'Lê Anh Mai', 'cashier', '2024-03-13'),
  ('NAM-E04', 'NAM', 'Huỳnh Ngọc Tuấn', 'stock_keeper', '2023-04-14')
ON CONFLICT DO NOTHING;

INSERT INTO customer (customer_id, home_store_id, full_name, phone, email, loyalty_tier) VALUES
  ('NAM-C001', 'NAM', 'Phan Thị Mai', '0930000001', 'kh001.nam@example.com', 'standard'),
  ('NAM-C002', 'NAM', 'Đặng Hoài Tuấn', '0930000002', 'kh002.nam@example.com', 'silver'),
  ('NAM-C003', 'NAM', 'Lê Thị Giang', '0930000003', 'kh003.nam@example.com', 'standard'),
  ('NAM-C004', 'NAM', 'Huỳnh Hoài Nam', '0930000004', 'kh004.nam@example.com', 'gold'),
  ('NAM-C005', 'NAM', 'Võ Thị Uyên', '0930000005', 'kh005.nam@example.com', 'standard'),
  ('NAM-C006', 'NAM', 'Trần Hoài Hà', '0930000006', 'kh006.nam@example.com', 'standard'),
  ('NAM-C007', 'NAM', 'Hoàng Thị Phúc', '0930000007', 'kh007.nam@example.com', 'silver'),
  ('NAM-C008', 'NAM', 'Vũ Hoài Vy', '0930000008', 'kh008.nam@example.com', 'standard'),
  ('NAM-C009', 'NAM', 'Nguyễn Thị Hiếu', '0930000009', 'kh009.nam@example.com', 'gold'),
  ('NAM-C010', 'NAM', 'Phạm Hoài Quân', '0930000010', 'kh010.nam@example.com', 'standard'),
  ('NAM-C011', 'NAM', 'Phan Thị An', '0930000011', 'kh011.nam@example.com', 'standard'),
  ('NAM-C012', 'NAM', 'Đặng Hoài Khoa', '0930000012', 'kh012.nam@example.com', 'silver'),
  ('NAM-C013', 'NAM', 'Lê Thị Sơn', '0930000013', 'kh013.nam@example.com', 'standard'),
  ('NAM-C014', 'NAM', 'Huỳnh Hoài Bình', '0930000014', 'kh014.nam@example.com', 'gold'),
  ('NAM-C015', 'NAM', 'Võ Thị Lan', '0930000015', 'kh015.nam@example.com', 'standard'),
  ('NAM-C016', 'NAM', 'Trần Hoài Thảo', '0930000016', 'kh016.nam@example.com', 'standard'),
  ('NAM-C017', 'NAM', 'Hoàng Thị Châu', '0930000017', 'kh017.nam@example.com', 'silver'),
  ('NAM-C018', 'NAM', 'Vũ Hoài Linh', '0930000018', 'kh018.nam@example.com', 'standard'),
  ('NAM-C019', 'NAM', 'Nguyễn Thị Trang', '0930000019', 'kh019.nam@example.com', 'gold'),
  ('NAM-C020', 'NAM', 'Phạm Hoài Dũng', '0930000020', 'kh020.nam@example.com', 'standard'),
  ('NAM-C021', 'NAM', 'Phan Thị Mai', '0930000021', 'kh021.nam@example.com', 'standard'),
  ('NAM-C022', 'NAM', 'Đặng Hoài Tuấn', '0930000022', 'kh022.nam@example.com', 'silver'),
  ('NAM-C023', 'NAM', 'Lê Thị Giang', '0930000023', 'kh023.nam@example.com', 'standard'),
  ('NAM-C024', 'NAM', 'Huỳnh Hoài Nam', '0930000024', 'kh024.nam@example.com', 'gold'),
  ('NAM-C025', 'NAM', 'Võ Thị Uyên', '0930000025', 'kh025.nam@example.com', 'standard'),
  ('NAM-C026', 'NAM', 'Trần Hoài Hà', '0930000026', 'kh026.nam@example.com', 'standard'),
  ('NAM-C027', 'NAM', 'Hoàng Thị Phúc', '0930000027', 'kh027.nam@example.com', 'silver'),
  ('NAM-C028', 'NAM', 'Vũ Hoài Vy', '0930000028', 'kh028.nam@example.com', 'standard'),
  ('NAM-C029', 'NAM', 'Nguyễn Thị Hiếu', '0930000029', 'kh029.nam@example.com', 'gold'),
  ('NAM-C030', 'NAM', 'Phạm Hoài Quân', '0930000030', 'kh030.nam@example.com', 'standard')
ON CONFLICT DO NOTHING;

-- Tồn kho khởi tạo cho cả 30 sản phẩm (SP005, SP010, SP020 <= mức đặt lại để có hàng sắp hết)
INSERT INTO inventory (store_id, product_id, quantity, reorder_level) VALUES
  ('NAM', 'SP001', 150, 10),
  ('NAM', 'SP002', 103, 10),
  ('NAM', 'SP003', 30, 10),
  ('NAM', 'SP004', 47, 10),
  ('NAM', 'SP005', 5, 10),
  ('NAM', 'SP006', 81, 10),
  ('NAM', 'SP007', 98, 10),
  ('NAM', 'SP008', 115, 10),
  ('NAM', 'SP009', 42, 10),
  ('NAM', 'SP010', 8, 10),
  ('NAM', 'SP011', 76, 10),
  ('NAM', 'SP012', 93, 10),
  ('NAM', 'SP013', 110, 10),
  ('NAM', 'SP014', 37, 10),
  ('NAM', 'SP015', 54, 10),
  ('NAM', 'SP016', 71, 10),
  ('NAM', 'SP017', 88, 10),
  ('NAM', 'SP018', 105, 10),
  ('NAM', 'SP019', 32, 10),
  ('NAM', 'SP020', 10, 10),
  ('NAM', 'SP021', 66, 10),
  ('NAM', 'SP022', 83, 10),
  ('NAM', 'SP023', 100, 10),
  ('NAM', 'SP024', 117, 10),
  ('NAM', 'SP025', 44, 10),
  ('NAM', 'SP026', 61, 10),
  ('NAM', 'SP027', 78, 10),
  ('NAM', 'SP028', 95, 10),
  ('NAM', 'SP029', 112, 10),
  ('NAM', 'SP030', 39, 10)
ON CONFLICT DO NOTHING;

-- Đơn mẫu (order_id cố định); total_amount được tính lại từ các dòng bên dưới
INSERT INTO sales_order (order_id, store_id, customer_id, employee_id, order_date, total_amount, status) VALUES
  ('a3000000-0000-4000-8000-000000000001', 'NAM', 'NAM-C005', 'NAM-E03', now() - interval '8 days', 0, 'completed'),
  ('a3000000-0000-4000-8000-000000000002', 'NAM', 'NAM-C009', 'NAM-E02', now() - interval '1 days', 0, 'completed'),
  ('a3000000-0000-4000-8000-000000000003', 'NAM', 'NAM-C013', 'NAM-E03', now(), 0, 'pending'),
  ('a3000000-0000-4000-8000-000000000004', 'NAM', 'NAM-C017', 'NAM-E02', now() - interval '18 days', 0, 'completed')
ON CONFLICT DO NOTHING;

INSERT INTO order_item (order_id, line_no, product_id, quantity, unit_price, discount)
SELECT v.order_id::uuid, v.line_no, v.product_id, v.quantity, p.unit_price, 0
FROM (VALUES
    ('a3000000-0000-4000-8000-000000000001', 1, 'SP001', 6),
    ('a3000000-0000-4000-8000-000000000001', 2, 'SP024', 1),
    ('a3000000-0000-4000-8000-000000000002', 1, 'SP001', 4),
    ('a3000000-0000-4000-8000-000000000002', 2, 'SP007', 2),
    ('a3000000-0000-4000-8000-000000000003', 1, 'SP028', 3),
    ('a3000000-0000-4000-8000-000000000004', 1, 'SP030', 1),
    ('a3000000-0000-4000-8000-000000000004', 2, 'SP011', 1)
) AS v (order_id, line_no, product_id, quantity)
JOIN product p ON p.product_id = v.product_id
WHERE true
ON CONFLICT DO NOTHING;

UPDATE sales_order o
SET total_amount = t.total
FROM (
    SELECT order_id, SUM(quantity * unit_price - discount) AS total
    FROM order_item
    WHERE order_id::text LIKE 'a3000000-%'
    GROUP BY order_id
) t
WHERE o.order_id = t.order_id
  AND o.total_amount <> t.total;

COMMIT;
