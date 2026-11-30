-- 02_seed_BAC.sql : dữ liệu mẫu cho database store_bac (miền BAC)
-- Danh mục (region, store, category, supplier, product, promotion) lấy từ common/02_catalog_seed.sql.
-- Dữ liệu giao dịch chỉ thuộc store_id = BAC.
-- SỐ VÀNG: tổng số lượng SP001 bán ở miền này = 5
-- (DONG 20, TAY 15, NAM 10, BAC 5 -> tổng 50). Dữ liệu sinh thêm (05_bulk_seed.sql) KHÔNG dùng SP001.
-- Chạy lại được (ON CONFLICT DO NOTHING).

\set ON_ERROR_STOP on

\ir ../common/02_catalog_seed.sql

BEGIN;

INSERT INTO employee (employee_id, store_id, full_name, role, hire_date) VALUES
  ('BAC-E01', 'BAC', 'Vũ Kim Vy', 'manager', '2024-01-11'),
  ('BAC-E02', 'BAC', 'Nguyễn Quốc Hiếu', 'cashier', '2023-02-12'),
  ('BAC-E03', 'BAC', 'Phạm Kim Quân', 'cashier', '2024-03-13'),
  ('BAC-E04', 'BAC', 'Phan Quốc An', 'stock_keeper', '2023-04-14')
ON CONFLICT DO NOTHING;

INSERT INTO customer (customer_id, home_store_id, full_name, phone, email, loyalty_tier) VALUES
  ('BAC-C001', 'BAC', 'Vũ Ngọc Nam', '0940000001', 'kh001.bac@example.com', 'standard'),
  ('BAC-C002', 'BAC', 'Nguyễn Anh Uyên', '0940000002', 'kh002.bac@example.com', 'silver'),
  ('BAC-C003', 'BAC', 'Phạm Ngọc Hà', '0940000003', 'kh003.bac@example.com', 'standard'),
  ('BAC-C004', 'BAC', 'Phan Anh Phúc', '0940000004', 'kh004.bac@example.com', 'gold'),
  ('BAC-C005', 'BAC', 'Đặng Ngọc Vy', '0940000005', 'kh005.bac@example.com', 'standard'),
  ('BAC-C006', 'BAC', 'Lê Anh Hiếu', '0940000006', 'kh006.bac@example.com', 'standard'),
  ('BAC-C007', 'BAC', 'Huỳnh Ngọc Quân', '0940000007', 'kh007.bac@example.com', 'silver'),
  ('BAC-C008', 'BAC', 'Võ Anh An', '0940000008', 'kh008.bac@example.com', 'standard'),
  ('BAC-C009', 'BAC', 'Trần Ngọc Khoa', '0940000009', 'kh009.bac@example.com', 'gold'),
  ('BAC-C010', 'BAC', 'Hoàng Anh Sơn', '0940000010', 'kh010.bac@example.com', 'standard'),
  ('BAC-C011', 'BAC', 'Vũ Ngọc Bình', '0940000011', 'kh011.bac@example.com', 'standard'),
  ('BAC-C012', 'BAC', 'Nguyễn Anh Lan', '0940000012', 'kh012.bac@example.com', 'silver'),
  ('BAC-C013', 'BAC', 'Phạm Ngọc Thảo', '0940000013', 'kh013.bac@example.com', 'standard'),
  ('BAC-C014', 'BAC', 'Phan Anh Châu', '0940000014', 'kh014.bac@example.com', 'gold'),
  ('BAC-C015', 'BAC', 'Đặng Ngọc Linh', '0940000015', 'kh015.bac@example.com', 'standard'),
  ('BAC-C016', 'BAC', 'Lê Anh Trang', '0940000016', 'kh016.bac@example.com', 'standard'),
  ('BAC-C017', 'BAC', 'Huỳnh Ngọc Dũng', '0940000017', 'kh017.bac@example.com', 'silver'),
  ('BAC-C018', 'BAC', 'Võ Anh Mai', '0940000018', 'kh018.bac@example.com', 'standard'),
  ('BAC-C019', 'BAC', 'Trần Ngọc Tuấn', '0940000019', 'kh019.bac@example.com', 'gold'),
  ('BAC-C020', 'BAC', 'Hoàng Anh Giang', '0940000020', 'kh020.bac@example.com', 'standard'),
  ('BAC-C021', 'BAC', 'Vũ Ngọc Nam', '0940000021', 'kh021.bac@example.com', 'standard'),
  ('BAC-C022', 'BAC', 'Nguyễn Anh Uyên', '0940000022', 'kh022.bac@example.com', 'silver'),
  ('BAC-C023', 'BAC', 'Phạm Ngọc Hà', '0940000023', 'kh023.bac@example.com', 'standard'),
  ('BAC-C024', 'BAC', 'Phan Anh Phúc', '0940000024', 'kh024.bac@example.com', 'gold'),
  ('BAC-C025', 'BAC', 'Đặng Ngọc Vy', '0940000025', 'kh025.bac@example.com', 'standard'),
  ('BAC-C026', 'BAC', 'Lê Anh Hiếu', '0940000026', 'kh026.bac@example.com', 'standard'),
  ('BAC-C027', 'BAC', 'Huỳnh Ngọc Quân', '0940000027', 'kh027.bac@example.com', 'silver'),
  ('BAC-C028', 'BAC', 'Võ Anh An', '0940000028', 'kh028.bac@example.com', 'standard'),
  ('BAC-C029', 'BAC', 'Trần Ngọc Khoa', '0940000029', 'kh029.bac@example.com', 'gold'),
  ('BAC-C030', 'BAC', 'Hoàng Anh Sơn', '0940000030', 'kh030.bac@example.com', 'standard')
ON CONFLICT DO NOTHING;

-- Tồn kho khởi tạo cho cả 30 sản phẩm (SP005, SP010, SP020 <= mức đặt lại để có hàng sắp hết)
INSERT INTO inventory (store_id, product_id, quantity, reorder_level) VALUES
  ('BAC', 'SP001', 150, 10),
  ('BAC', 'SP002', 116, 10),
  ('BAC', 'SP003', 43, 10),
  ('BAC', 'SP004', 60, 10),
  ('BAC', 'SP005', 5, 10),
  ('BAC', 'SP006', 94, 10),
  ('BAC', 'SP007', 111, 10),
  ('BAC', 'SP008', 38, 10),
  ('BAC', 'SP009', 55, 10),
  ('BAC', 'SP010', 8, 10),
  ('BAC', 'SP011', 89, 10),
  ('BAC', 'SP012', 106, 10),
  ('BAC', 'SP013', 33, 10),
  ('BAC', 'SP014', 50, 10),
  ('BAC', 'SP015', 67, 10),
  ('BAC', 'SP016', 84, 10),
  ('BAC', 'SP017', 101, 10),
  ('BAC', 'SP018', 118, 10),
  ('BAC', 'SP019', 45, 10),
  ('BAC', 'SP020', 10, 10),
  ('BAC', 'SP021', 79, 10),
  ('BAC', 'SP022', 96, 10),
  ('BAC', 'SP023', 113, 10),
  ('BAC', 'SP024', 40, 10),
  ('BAC', 'SP025', 57, 10),
  ('BAC', 'SP026', 74, 10),
  ('BAC', 'SP027', 91, 10),
  ('BAC', 'SP028', 108, 10),
  ('BAC', 'SP029', 35, 10),
  ('BAC', 'SP030', 52, 10)
ON CONFLICT DO NOTHING;

-- Đơn mẫu (order_id cố định); total_amount được tính lại từ các dòng bên dưới
INSERT INTO sales_order (order_id, store_id, customer_id, employee_id, order_date, total_amount, status) VALUES
  ('a4000000-0000-4000-8000-000000000001', 'BAC', 'BAC-C005', 'BAC-E03', now() - interval '4 days', 0, 'completed'),
  ('a4000000-0000-4000-8000-000000000002', 'BAC', 'BAC-C009', 'BAC-E02', now() - interval '9 days', 0, 'completed'),
  ('a4000000-0000-4000-8000-000000000003', 'BAC', 'BAC-C013', 'BAC-E03', now(), 0, 'pending'),
  ('a4000000-0000-4000-8000-000000000004', 'BAC', 'BAC-C017', 'BAC-E02', now() - interval '22 days', 0, 'completed')
ON CONFLICT DO NOTHING;

INSERT INTO order_item (order_id, line_no, product_id, quantity, unit_price, discount)
SELECT v.order_id::uuid, v.line_no, v.product_id, v.quantity, p.unit_price, 0
FROM (VALUES
    ('a4000000-0000-4000-8000-000000000001', 1, 'SP001', 5),
    ('a4000000-0000-4000-8000-000000000001', 2, 'SP016', 1),
    ('a4000000-0000-4000-8000-000000000002', 1, 'SP021', 2),
    ('a4000000-0000-4000-8000-000000000002', 2, 'SP003', 1),
    ('a4000000-0000-4000-8000-000000000003', 1, 'SP020', 1),
    ('a4000000-0000-4000-8000-000000000004', 1, 'SP027', 2)
) AS v (order_id, line_no, product_id, quantity)
JOIN product p ON p.product_id = v.product_id
WHERE true
ON CONFLICT DO NOTHING;

UPDATE sales_order o
SET total_amount = t.total
FROM (
    SELECT order_id, SUM(quantity * unit_price - discount) AS total
    FROM order_item
    WHERE order_id::text LIKE 'a4000000-%'
    GROUP BY order_id
) t
WHERE o.order_id = t.order_id
  AND o.total_amount <> t.total;

COMMIT;
