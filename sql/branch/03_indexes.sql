-- 03_indexes.sql : chỉ mục PostgreSQL theo Bảng 5.1 giữa kỳ (cho 4 chi nhánh)
-- Khóa chính và UNIQUE(sku) đã tự tạo chỉ mục nên không tạo trùng.
-- Chạy sau 05_bulk_seed.sql (nạp dữ liệu lớn trước, tạo chỉ mục sau cho nhanh).

\set ON_ERROR_STOP on

-- Doanh thu theo cửa hàng + khoảng ngày
CREATE INDEX IF NOT EXISTS idx_sales_order_store_date
    ON sales_order (store_id, order_date);

-- Lịch sử mua hàng của khách
CREATE INDEX IF NOT EXISTS idx_sales_order_customer
    ON sales_order (customer_id);

-- Truy vết sản phẩm bán trong các đơn
CREATE INDEX IF NOT EXISTS idx_order_item_product
    ON order_item (product_id);

-- Hàng sắp hết (partial index: chỉ các dòng quantity <= reorder_level)
CREATE INDEX IF NOT EXISTS idx_inventory_low
    ON inventory (store_id) WHERE quantity <= reorder_level;

-- Duyệt sản phẩm theo loại + trạng thái
CREATE INDEX IF NOT EXISTS idx_product_category_status
    ON product (category_id, status);

-- Tra cứu khách theo số điện thoại
CREATE INDEX IF NOT EXISTS idx_customer_phone
    ON customer (phone);

ANALYZE;
