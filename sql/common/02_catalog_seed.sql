-- 02_catalog_seed.sql : dữ liệu danh mục dùng chung (HQ và 4 chi nhánh \ir file này)
-- 4 miền, 4 cửa hàng, 7 category, 5 supplier, 30 sản phẩm SP001-SP030, 3 promotion.
-- Chạy lại được (ON CONFLICT DO NOTHING).

\set ON_ERROR_STOP on

BEGIN;

INSERT INTO region (region_id, name) VALUES
  ('DONG', 'Miền Đông'),
  ('TAY', 'Miền Tây'),
  ('NAM', 'Miền Nam'),
  ('BAC', 'Miền Bắc')
ON CONFLICT DO NOTHING;

INSERT INTO store (store_id, region_id, name, address, phone, open_date) VALUES
  ('DONG', 'DONG', 'Cửa hàng Miền Đông', '12 Võ Văn Ngân, TP. Thủ Đức, TP.HCM', '028 3722 0001', '2023-03-01'),
  ('TAY', 'TAY', 'Cửa hàng Miền Tây', '45 Nguyễn Trãi, Q. Ninh Kiều, Cần Thơ', '0292 382 0002', '2023-06-15'),
  ('NAM', 'NAM', 'Cửa hàng Miền Nam', '88 Trần Hưng Đạo, TP. Cà Mau', '0290 383 0003', '2023-09-10'),
  ('BAC', 'BAC', 'Cửa hàng Miền Bắc', '21 Phố Huế, Q. Hai Bà Trưng, Hà Nội', '024 3944 0004', '2023-01-20')
ON CONFLICT DO NOTHING;

INSERT INTO category (category_id, parent_id, name) VALUES
  (1, NULL, 'Đồ chơi lắp ráp'),
  (2, NULL, 'Xe và mô hình'),
  (3, NULL, 'Búp bê và thú bông'),
  (4, NULL, 'Đồ chơi giáo dục'),
  (5, NULL, 'Board game và trí tuệ'),
  (6, NULL, 'Đồ chơi ngoài trời'),
  (7, 1, 'Xếp hình cao cấp')
ON CONFLICT DO NOTHING;

INSERT INTO supplier (supplier_id, name, contact, address) VALUES
  (1, 'Công ty Nhập khẩu Đồ chơi An Phát', 'Nguyễn Văn An - 0901 111 001', '15 Lê Lợi, Q.1, TP.HCM'),
  (2, 'Công ty TNHH Hoàng Gia Toys', 'Trần Thị Hoa - 0901 111 002', '77 Điện Biên Phủ, Q.3, TP.HCM'),
  (3, 'Công ty TNHH Bình Minh Kids', 'Lê Minh Quân - 0901 111 003', '9 Cầu Giấy, Hà Nội'),
  (4, 'Nhà phân phối Mega Kids', 'Phạm Thu Hà - 0901 111 004', '120 Nguyễn Văn Linh, Đà Nẵng'),
  (5, 'Xưởng Gấu Bông Việt', 'Võ Thanh Tùng - 0901 111 005', '33 Quang Trung, Biên Hòa, Đồng Nai')
ON CONFLICT DO NOTHING;

INSERT INTO product (product_id, category_id, supplier_id, sku, name, brand, unit_price, status) VALUES
  ('SP001', 1, 1, 'SKU-SP001', 'LEGO City', 'LEGO', 1250000, 'active'),
  ('SP002', 7, 1, 'SKU-SP002', 'LEGO Technic Xe địa hình', 'LEGO', 1890000, 'active'),
  ('SP003', 1, 4, 'SKU-SP003', 'Mega Bloks Xe cứu hỏa', 'Mega Bloks', 650000, 'active'),
  ('SP004', 1, 1, 'SKU-SP004', 'Duplo Nông trại vui vẻ', 'LEGO', 950000, 'active'),
  ('SP005', 1, 3, 'SKU-SP005', 'Bộ khối gỗ xây dựng 100 chi tiết', 'Winwin Toys', 420000, 'active'),
  ('SP006', 7, 1, 'SKU-SP006', 'LEGO Architecture Tòa nhà nổi tiếng', 'LEGO', 2450000, 'active'),
  ('SP007', 2, 2, 'SKU-SP007', 'Hot Wheels Bộ 5 xe mô hình', 'Hot Wheels', 180000, 'active'),
  ('SP008', 2, 4, 'SKU-SP008', 'Xe điều khiển từ xa Off-road', 'Rastar', 780000, 'active'),
  ('SP009', 2, 2, 'SKU-SP009', 'Tàu hỏa điện Thomas', 'Thomas & Friends', 890000, 'active'),
  ('SP010', 2, 4, 'SKU-SP010', 'Máy bay mô hình Airbus A320', 'Daron', 540000, 'active'),
  ('SP011', 2, 2, 'SKU-SP011', 'Hot Wheels Đường đua Track', 'Hot Wheels', 1150000, 'active'),
  ('SP012', 3, 2, 'SKU-SP012', 'Búp bê Barbie nhà mơ ước', 'Barbie', 1450000, 'active'),
  ('SP013', 3, 5, 'SKU-SP013', 'Gấu bông Teddy 60cm', 'Gấu Bông Việt', 320000, 'active'),
  ('SP014', 3, 5, 'SKU-SP014', 'Thú bông Khủng long 45cm', 'Gấu Bông Việt', 280000, 'active'),
  ('SP015', 3, 3, 'SKU-SP015', 'Búp bê công chúa có nhạc', 'Winwin Toys', 360000, 'active'),
  ('SP016', 3, 3, 'SKU-SP016', 'Nhà búp bê gỗ 3 tầng', 'Winwin Toys', 980000, 'active'),
  ('SP017', 4, 3, 'SKU-SP017', 'Bộ khoa học STEM 50 thí nghiệm', 'Edu Kids', 520000, 'active'),
  ('SP018', 4, 3, 'SKU-SP018', 'Bảng chữ cái từ tính', 'Edu Kids', 150000, 'active'),
  ('SP019', 4, 3, 'SKU-SP019', 'Bộ ghép hình Montessori', 'Edu Kids', 290000, 'active'),
  ('SP020', 4, 3, 'SKU-SP020', 'Đồng hồ học số và giờ', 'Edu Kids', 135000, 'active'),
  ('SP021', 4, 3, 'SKU-SP021', 'Bộ xếp số gỗ 0-9', 'Edu Kids', 120000, 'active'),
  ('SP022', 5, 4, 'SKU-SP022', 'Cờ tỷ phú Việt Nam', 'Vina Games', 380000, 'active'),
  ('SP023', 5, 2, 'SKU-SP023', 'Bài Uno Classic', 'Mattel', 95000, 'active'),
  ('SP024', 5, 4, 'SKU-SP024', 'Puzzle 1000 mảnh phong cảnh', 'Ravensburger', 420000, 'active'),
  ('SP025', 5, 4, 'SKU-SP025', 'Rubik 3x3 tốc độ', 'Moyu', 110000, 'active'),
  ('SP026', 6, 4, 'SKU-SP026', 'Xe đạp trẻ em 16 inch', 'Thống Nhất', 1650000, 'active'),
  ('SP027', 6, 2, 'SKU-SP027', 'Bóng rổ mini', 'Spalding', 210000, 'active'),
  ('SP028', 6, 4, 'SKU-SP028', 'Súng nước áp lực', 'AquaPlay', 160000, 'active'),
  ('SP029', 6, 4, 'SKU-SP029', 'Xe scooter 3 bánh', 'Scooty', 890000, 'active'),
  ('SP030', 6, 3, 'SKU-SP030', 'Lều chơi công chúa', 'Winwin Toys', 450000, 'active')
ON CONFLICT DO NOTHING;

INSERT INTO promotion (promo_id, name, discount_percent, start_date, end_date) VALUES
  (1, 'Khuyến mãi mùa hè', 10, '2026-06-01', '2026-08-31'),
  (2, 'Khuyến mãi Trung thu', 20, '2026-09-01', '2026-09-30'),
  (3, 'Khuyến mãi Giáng sinh', 15, '2026-12-01', '2026-12-31')
ON CONFLICT DO NOTHING;

INSERT INTO promotion_product (promo_id, product_id) VALUES
  (1, 'SP007'),
  (1, 'SP027'),
  (1, 'SP028'),
  (1, 'SP029'),
  (2, 'SP013'),
  (2, 'SP014'),
  (2, 'SP015'),
  (2, 'SP030'),
  (3, 'SP001'),
  (3, 'SP002'),
  (3, 'SP003'),
  (3, 'SP004'),
  (3, 'SP006'),
  (3, 'SP012')
ON CONFLICT DO NOTHING;

COMMIT;
