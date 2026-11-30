-- 02_seed_DONG.sql : dữ liệu mẫu cho database store_dong (miền DONG)
-- Danh mục (region, store, category, supplier, product, promotion) lấy từ common/02_catalog_seed.sql.
-- Dữ liệu giao dịch chỉ thuộc store_id = DONG.
-- SỐ VÀNG: tổng số lượng SP001 bán ở miền này = 20
-- (DONG 20, TAY 15, NAM 10, BAC 5 -> tổng 50). Dữ liệu sinh thêm (05_bulk_seed.sql) KHÔNG dùng SP001.
-- Chạy lại được (ON CONFLICT DO NOTHING).

\set ON_ERROR_STOP on

\ir ../common/02_catalog_seed.sql

BEGIN;

INSERT INTO employee (employee_id, store_id, full_name, role, hire_date) VALUES
  ('DONG-E01', 'DONG', 'Hoàng Hoài Mai', 'manager', '2024-01-11'),
  ('DONG-E02', 'DONG', 'Vũ Thị Tuấn', 'cashier', '2023-02-12'),
  ('DONG-E03', 'DONG', 'Nguyễn Hoài Giang', 'cashier', '2024-03-13'),
  ('DONG-E04', 'DONG', 'Phạm Thị Nam', 'stock_keeper', '2023-04-14')
ON CONFLICT DO NOTHING;

INSERT INTO customer (customer_id, home_store_id, full_name, phone, email, loyalty_tier) VALUES
  ('DONG-C001', 'DONG', 'Hoàng Gia Lan', '0910000001', 'kh001.dong@example.com', 'standard'),
  ('DONG-C002', 'DONG', 'Vũ Minh Thảo', '0910000002', 'kh002.dong@example.com', 'silver'),
  ('DONG-C003', 'DONG', 'Nguyễn Gia Châu', '0910000003', 'kh003.dong@example.com', 'standard'),
  ('DONG-C004', 'DONG', 'Phạm Minh Linh', '0910000004', 'kh004.dong@example.com', 'gold'),
  ('DONG-C005', 'DONG', 'Phan Gia Trang', '0910000005', 'kh005.dong@example.com', 'standard'),
  ('DONG-C006', 'DONG', 'Đặng Minh Dũng', '0910000006', 'kh006.dong@example.com', 'standard'),
  ('DONG-C007', 'DONG', 'Lê Gia Mai', '0910000007', 'kh007.dong@example.com', 'silver'),
  ('DONG-C008', 'DONG', 'Huỳnh Minh Tuấn', '0910000008', 'kh008.dong@example.com', 'standard'),
  ('DONG-C009', 'DONG', 'Võ Gia Giang', '0910000009', 'kh009.dong@example.com', 'gold'),
  ('DONG-C010', 'DONG', 'Trần Minh Nam', '0910000010', 'kh010.dong@example.com', 'standard'),
  ('DONG-C011', 'DONG', 'Hoàng Gia Uyên', '0910000011', 'kh011.dong@example.com', 'standard'),
  ('DONG-C012', 'DONG', 'Vũ Minh Hà', '0910000012', 'kh012.dong@example.com', 'silver'),
  ('DONG-C013', 'DONG', 'Nguyễn Gia Phúc', '0910000013', 'kh013.dong@example.com', 'standard'),
  ('DONG-C014', 'DONG', 'Phạm Minh Vy', '0910000014', 'kh014.dong@example.com', 'gold'),
  ('DONG-C015', 'DONG', 'Phan Gia Hiếu', '0910000015', 'kh015.dong@example.com', 'standard'),
  ('DONG-C016', 'DONG', 'Đặng Minh Quân', '0910000016', 'kh016.dong@example.com', 'standard'),
  ('DONG-C017', 'DONG', 'Lê Gia An', '0910000017', 'kh017.dong@example.com', 'silver'),
  ('DONG-C018', 'DONG', 'Huỳnh Minh Khoa', '0910000018', 'kh018.dong@example.com', 'standard'),
  ('DONG-C019', 'DONG', 'Võ Gia Sơn', '0910000019', 'kh019.dong@example.com', 'gold'),
  ('DONG-C020', 'DONG', 'Trần Minh Bình', '0910000020', 'kh020.dong@example.com', 'standard'),
  ('DONG-C021', 'DONG', 'Hoàng Gia Lan', '0910000021', 'kh021.dong@example.com', 'standard'),
  ('DONG-C022', 'DONG', 'Vũ Minh Thảo', '0910000022', 'kh022.dong@example.com', 'silver'),
  ('DONG-C023', 'DONG', 'Nguyễn Gia Châu', '0910000023', 'kh023.dong@example.com', 'standard'),
  ('DONG-C024', 'DONG', 'Phạm Minh Linh', '0910000024', 'kh024.dong@example.com', 'gold'),
  ('DONG-C025', 'DONG', 'Phan Gia Trang', '0910000025', 'kh025.dong@example.com', 'standard'),
  ('DONG-C026', 'DONG', 'Đặng Minh Dũng', '0910000026', 'kh026.dong@example.com', 'standard'),
  ('DONG-C027', 'DONG', 'Lê Gia Mai', '0910000027', 'kh027.dong@example.com', 'silver'),
  ('DONG-C028', 'DONG', 'Huỳnh Minh Tuấn', '0910000028', 'kh028.dong@example.com', 'standard'),
  ('DONG-C029', 'DONG', 'Võ Gia Giang', '0910000029', 'kh029.dong@example.com', 'gold'),
  ('DONG-C030', 'DONG', 'Trần Minh Nam', '0910000030', 'kh030.dong@example.com', 'standard')
ON CONFLICT DO NOTHING;

-- Tồn kho khởi tạo cho cả 30 sản phẩm (SP005, SP010, SP020 <= mức đặt lại để có hàng sắp hết)
INSERT INTO inventory (store_id, product_id, quantity, reorder_level) VALUES
  ('DONG', 'SP001', 150, 10),
  ('DONG', 'SP002', 77, 10),
  ('DONG', 'SP003', 94, 10),
  ('DONG', 'SP004', 111, 10),
  ('DONG', 'SP005', 5, 10),
  ('DONG', 'SP006', 55, 10),
  ('DONG', 'SP007', 72, 10),
  ('DONG', 'SP008', 89, 10),
  ('DONG', 'SP009', 106, 10),
  ('DONG', 'SP010', 8, 10),
  ('DONG', 'SP011', 50, 10),
  ('DONG', 'SP012', 67, 10),
  ('DONG', 'SP013', 84, 10),
  ('DONG', 'SP014', 101, 10),
  ('DONG', 'SP015', 118, 10),
  ('DONG', 'SP016', 45, 10),
  ('DONG', 'SP017', 62, 10),
  ('DONG', 'SP018', 79, 10),
  ('DONG', 'SP019', 96, 10),
  ('DONG', 'SP020', 10, 10),
  ('DONG', 'SP021', 40, 10),
  ('DONG', 'SP022', 57, 10),
  ('DONG', 'SP023', 74, 10),
  ('DONG', 'SP024', 91, 10),
  ('DONG', 'SP025', 108, 10),
  ('DONG', 'SP026', 35, 10),
  ('DONG', 'SP027', 52, 10),
  ('DONG', 'SP028', 69, 10),
  ('DONG', 'SP029', 86, 10),
  ('DONG', 'SP030', 103, 10)
ON CONFLICT DO NOTHING;

-- Đơn mẫu (order_id cố định); total_amount được tính lại từ các dòng bên dưới
INSERT INTO sales_order (order_id, store_id, customer_id, employee_id, order_date, total_amount, status) VALUES
  ('a1000000-0000-4000-8000-000000000001', 'DONG', 'DONG-C005', 'DONG-E03', now() - interval '10 days', 0, 'completed'),
  ('a1000000-0000-4000-8000-000000000002', 'DONG', 'DONG-C009', 'DONG-E02', now() - interval '5 days', 0, 'completed'),
  ('a1000000-0000-4000-8000-000000000003', 'DONG', 'DONG-C013', 'DONG-E03', now() - interval '2 days', 0, 'completed'),
  ('a1000000-0000-4000-8000-000000000004', 'DONG', 'DONG-C017', 'DONG-E02', now(), 0, 'pending'),
  ('a1000000-0000-4000-8000-000000000005', 'DONG', 'DONG-C021', 'DONG-E03', now() - interval '20 days', 0, 'completed')
ON CONFLICT DO NOTHING;

INSERT INTO order_item (order_id, line_no, product_id, quantity, unit_price, discount)
SELECT v.order_id::uuid, v.line_no, v.product_id, v.quantity, p.unit_price, 0
FROM (VALUES
    ('a1000000-0000-4000-8000-000000000001', 1, 'SP001', 8),
    ('a1000000-0000-4000-8000-000000000001', 2, 'SP007', 2),
    ('a1000000-0000-4000-8000-000000000002', 1, 'SP001', 7),
    ('a1000000-0000-4000-8000-000000000002', 2, 'SP013', 1),
    ('a1000000-0000-4000-8000-000000000002', 3, 'SP022', 1),
    ('a1000000-0000-4000-8000-000000000003', 1, 'SP001', 5),
    ('a1000000-0000-4000-8000-000000000003', 2, 'SP018', 2),
    ('a1000000-0000-4000-8000-000000000004', 1, 'SP012', 1),
    ('a1000000-0000-4000-8000-000000000004', 2, 'SP023', 2),
    ('a1000000-0000-4000-8000-000000000005', 1, 'SP026', 1),
    ('a1000000-0000-4000-8000-000000000005', 2, 'SP008', 1)
) AS v (order_id, line_no, product_id, quantity)
JOIN product p ON p.product_id = v.product_id
WHERE true
ON CONFLICT DO NOTHING;

UPDATE sales_order o
SET total_amount = t.total
FROM (
    SELECT order_id, SUM(quantity * unit_price - discount) AS total
    FROM order_item
    WHERE order_id::text LIKE 'a1000000-%'
    GROUP BY order_id
) t
WHERE o.order_id = t.order_id
  AND o.total_amount <> t.total;

COMMIT;
