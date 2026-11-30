-- 02_seed_TAY.sql : dữ liệu mẫu cho database store_tay (miền TAY)
-- Danh mục (region, store, category, supplier, product, promotion) lấy từ common/02_catalog_seed.sql.
-- Dữ liệu giao dịch chỉ thuộc store_id = TAY.
-- SỐ VÀNG: tổng số lượng SP001 bán ở miền này = 15
-- (DONG 20, TAY 15, NAM 10, BAC 5 -> tổng 50). Dữ liệu sinh thêm (05_bulk_seed.sql) KHÔNG dùng SP001.
-- Chạy lại được (ON CONFLICT DO NOTHING).

\set ON_ERROR_STOP on

\ir ../common/02_catalog_seed.sql

BEGIN;

INSERT INTO employee (employee_id, store_id, full_name, role, hire_date) VALUES
  ('TAY-E01', 'TAY', 'Huỳnh Gia Quân', 'manager', '2024-01-11'),
  ('TAY-E02', 'TAY', 'Võ Minh An', 'cashier', '2023-02-12'),
  ('TAY-E03', 'TAY', 'Trần Gia Khoa', 'cashier', '2024-03-13'),
  ('TAY-E04', 'TAY', 'Hoàng Minh Sơn', 'stock_keeper', '2023-04-14')
ON CONFLICT DO NOTHING;

INSERT INTO customer (customer_id, home_store_id, full_name, phone, email, loyalty_tier) VALUES
  ('TAY-C001', 'TAY', 'Huỳnh Kim Linh', '0920000001', 'kh001.tay@example.com', 'standard'),
  ('TAY-C002', 'TAY', 'Võ Quốc Trang', '0920000002', 'kh002.tay@example.com', 'silver'),
  ('TAY-C003', 'TAY', 'Trần Kim Dũng', '0920000003', 'kh003.tay@example.com', 'standard'),
  ('TAY-C004', 'TAY', 'Hoàng Quốc Mai', '0920000004', 'kh004.tay@example.com', 'gold'),
  ('TAY-C005', 'TAY', 'Vũ Kim Tuấn', '0920000005', 'kh005.tay@example.com', 'standard'),
  ('TAY-C006', 'TAY', 'Nguyễn Quốc Giang', '0920000006', 'kh006.tay@example.com', 'standard'),
  ('TAY-C007', 'TAY', 'Phạm Kim Nam', '0920000007', 'kh007.tay@example.com', 'silver'),
  ('TAY-C008', 'TAY', 'Phan Quốc Uyên', '0920000008', 'kh008.tay@example.com', 'standard'),
  ('TAY-C009', 'TAY', 'Đặng Kim Hà', '0920000009', 'kh009.tay@example.com', 'gold'),
  ('TAY-C010', 'TAY', 'Lê Quốc Phúc', '0920000010', 'kh010.tay@example.com', 'standard'),
  ('TAY-C011', 'TAY', 'Huỳnh Kim Vy', '0920000011', 'kh011.tay@example.com', 'standard'),
  ('TAY-C012', 'TAY', 'Võ Quốc Hiếu', '0920000012', 'kh012.tay@example.com', 'silver'),
  ('TAY-C013', 'TAY', 'Trần Kim Quân', '0920000013', 'kh013.tay@example.com', 'standard'),
  ('TAY-C014', 'TAY', 'Hoàng Quốc An', '0920000014', 'kh014.tay@example.com', 'gold'),
  ('TAY-C015', 'TAY', 'Vũ Kim Khoa', '0920000015', 'kh015.tay@example.com', 'standard'),
  ('TAY-C016', 'TAY', 'Nguyễn Quốc Sơn', '0920000016', 'kh016.tay@example.com', 'standard'),
  ('TAY-C017', 'TAY', 'Phạm Kim Bình', '0920000017', 'kh017.tay@example.com', 'silver'),
  ('TAY-C018', 'TAY', 'Phan Quốc Lan', '0920000018', 'kh018.tay@example.com', 'standard'),
  ('TAY-C019', 'TAY', 'Đặng Kim Thảo', '0920000019', 'kh019.tay@example.com', 'gold'),
  ('TAY-C020', 'TAY', 'Lê Quốc Châu', '0920000020', 'kh020.tay@example.com', 'standard'),
  ('TAY-C021', 'TAY', 'Huỳnh Kim Linh', '0920000021', 'kh021.tay@example.com', 'standard'),
  ('TAY-C022', 'TAY', 'Võ Quốc Trang', '0920000022', 'kh022.tay@example.com', 'silver'),
  ('TAY-C023', 'TAY', 'Trần Kim Dũng', '0920000023', 'kh023.tay@example.com', 'standard'),
  ('TAY-C024', 'TAY', 'Hoàng Quốc Mai', '0920000024', 'kh024.tay@example.com', 'gold'),
  ('TAY-C025', 'TAY', 'Vũ Kim Tuấn', '0920000025', 'kh025.tay@example.com', 'standard'),
  ('TAY-C026', 'TAY', 'Nguyễn Quốc Giang', '0920000026', 'kh026.tay@example.com', 'standard'),
  ('TAY-C027', 'TAY', 'Phạm Kim Nam', '0920000027', 'kh027.tay@example.com', 'silver'),
  ('TAY-C028', 'TAY', 'Phan Quốc Uyên', '0920000028', 'kh028.tay@example.com', 'standard'),
  ('TAY-C029', 'TAY', 'Đặng Kim Hà', '0920000029', 'kh029.tay@example.com', 'gold'),
  ('TAY-C030', 'TAY', 'Lê Quốc Phúc', '0920000030', 'kh030.tay@example.com', 'standard')
ON CONFLICT DO NOTHING;

-- Tồn kho khởi tạo cho cả 30 sản phẩm (SP005, SP010, SP020 <= mức đặt lại để có hàng sắp hết)
INSERT INTO inventory (store_id, product_id, quantity, reorder_level) VALUES
  ('TAY', 'SP001', 150, 10),
  ('TAY', 'SP002', 90, 10),
  ('TAY', 'SP003', 107, 10),
  ('TAY', 'SP004', 34, 10),
  ('TAY', 'SP005', 5, 10),
  ('TAY', 'SP006', 68, 10),
  ('TAY', 'SP007', 85, 10),
  ('TAY', 'SP008', 102, 10),
  ('TAY', 'SP009', 119, 10),
  ('TAY', 'SP010', 8, 10),
  ('TAY', 'SP011', 63, 10),
  ('TAY', 'SP012', 80, 10),
  ('TAY', 'SP013', 97, 10),
  ('TAY', 'SP014', 114, 10),
  ('TAY', 'SP015', 41, 10),
  ('TAY', 'SP016', 58, 10),
  ('TAY', 'SP017', 75, 10),
  ('TAY', 'SP018', 92, 10),
  ('TAY', 'SP019', 109, 10),
  ('TAY', 'SP020', 10, 10),
  ('TAY', 'SP021', 53, 10),
  ('TAY', 'SP022', 70, 10),
  ('TAY', 'SP023', 87, 10),
  ('TAY', 'SP024', 104, 10),
  ('TAY', 'SP025', 31, 10),
  ('TAY', 'SP026', 48, 10),
  ('TAY', 'SP027', 65, 10),
  ('TAY', 'SP028', 82, 10),
  ('TAY', 'SP029', 99, 10),
  ('TAY', 'SP030', 116, 10)
ON CONFLICT DO NOTHING;

-- Đơn mẫu (order_id cố định); total_amount được tính lại từ các dòng bên dưới
INSERT INTO sales_order (order_id, store_id, customer_id, employee_id, order_date, total_amount, status) VALUES
  ('a2000000-0000-4000-8000-000000000001', 'TAY', 'TAY-C005', 'TAY-E03', now() - interval '12 days', 0, 'completed'),
  ('a2000000-0000-4000-8000-000000000002', 'TAY', 'TAY-C009', 'TAY-E02', now() - interval '3 days', 0, 'completed'),
  ('a2000000-0000-4000-8000-000000000003', 'TAY', 'TAY-C013', 'TAY-E03', now(), 0, 'pending'),
  ('a2000000-0000-4000-8000-000000000004', 'TAY', 'TAY-C017', 'TAY-E02', now() - interval '15 days', 0, 'completed')
ON CONFLICT DO NOTHING;

INSERT INTO order_item (order_id, line_no, product_id, quantity, unit_price, discount)
SELECT v.order_id::uuid, v.line_no, v.product_id, v.quantity, p.unit_price, 0
FROM (VALUES
    ('a2000000-0000-4000-8000-000000000001', 1, 'SP001', 10),
    ('a2000000-0000-4000-8000-000000000001', 2, 'SP009', 1),
    ('a2000000-0000-4000-8000-000000000002', 1, 'SP001', 5),
    ('a2000000-0000-4000-8000-000000000002', 2, 'SP025', 3),
    ('a2000000-0000-4000-8000-000000000003', 1, 'SP017', 1),
    ('a2000000-0000-4000-8000-000000000003', 2, 'SP013', 2),
    ('a2000000-0000-4000-8000-000000000004', 1, 'SP019', 2)
) AS v (order_id, line_no, product_id, quantity)
JOIN product p ON p.product_id = v.product_id
WHERE true
ON CONFLICT DO NOTHING;

UPDATE sales_order o
SET total_amount = t.total
FROM (
    SELECT order_id, SUM(quantity * unit_price - discount) AS total
    FROM order_item
    WHERE order_id::text LIKE 'a2000000-%'
    GROUP BY order_id
) t
WHERE o.order_id = t.order_id
  AND o.total_amount <> t.total;

COMMIT;
