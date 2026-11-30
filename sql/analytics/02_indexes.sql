-- 02_indexes.sql : chỉ mục cho schema analytics (database hq)
-- Khóa chính của các bảng analytics đã có chỉ mục; thêm chỉ mục cho báo cáo theo miền + thời gian.

\set ON_ERROR_STOP on

CREATE INDEX IF NOT EXISTS idx_fact_sales_order_region_date
    ON analytics.fact_sales_order (region_id, order_date);
