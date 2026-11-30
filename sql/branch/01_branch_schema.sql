-- 01_branch_schema.sql : schema 14 bảng cho 4 chi nhánh (store_dong, store_tay, store_nam, store_bac)
-- Đúng thiết kế giữa kỳ. Không thêm cột/bảng/trigger ngoài thiết kế.
-- Chạy lại được nhiều lần (CREATE TABLE IF NOT EXISTS).
--
-- Quy ước:
--   * Tiền tệ VND, kiểu NUMERIC(14,0).
--   * order_item.discount = SỐ TIỀN giảm của dòng (VND).
--     Thành tiền dòng = quantity * unit_price - discount.
--     sales_order.total_amount = tổng thành tiền các dòng.
--   * region/store là bản sao nhỏ (4 miền, 4 cửa hàng) để khóa ngoại cục bộ chạy được;
--     category, supplier, product, promotion, promotion_product là bản sao chỉ đọc từ HQ.
--   * Ràng buộc "nhân viên thuộc đúng cửa hàng lập đơn" do API kiểm tra trong giao dịch tạo đơn.

\set ON_ERROR_STOP on

CREATE TABLE IF NOT EXISTS region (
    region_id   VARCHAR(10)  PRIMARY KEY,
    name        VARCHAR(50)  NOT NULL
);

CREATE TABLE IF NOT EXISTS store (
    store_id    VARCHAR(10)  PRIMARY KEY,
    region_id   VARCHAR(10)  NOT NULL REFERENCES region (region_id),
    name        VARCHAR(100) NOT NULL,
    address     VARCHAR(200),
    phone       VARCHAR(20),
    open_date   DATE
);

CREATE TABLE IF NOT EXISTS employee (
    employee_id VARCHAR(20)  PRIMARY KEY,
    store_id    VARCHAR(10)  NOT NULL REFERENCES store (store_id),
    full_name   VARCHAR(100) NOT NULL,
    role        VARCHAR(30)  NOT NULL
                CHECK (role IN ('manager', 'cashier', 'stock_keeper')),
    hire_date   DATE
);

CREATE TABLE IF NOT EXISTS category (
    category_id INTEGER      PRIMARY KEY,
    parent_id   INTEGER      REFERENCES category (category_id),
    name        VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS supplier (
    supplier_id INTEGER      PRIMARY KEY,
    name        VARCHAR(150) NOT NULL,
    contact     VARCHAR(100),
    address     VARCHAR(200)
);

CREATE TABLE IF NOT EXISTS product (
    product_id  VARCHAR(10)   PRIMARY KEY,                -- SP001..SP030
    category_id INTEGER       NOT NULL REFERENCES category (category_id),
    supplier_id INTEGER       NOT NULL REFERENCES supplier (supplier_id),
    sku         VARCHAR(30)   NOT NULL UNIQUE,
    name        VARCHAR(150)  NOT NULL,
    brand       VARCHAR(80),
    unit_price  NUMERIC(14,0) NOT NULL CHECK (unit_price >= 0),
    status      VARCHAR(20)   NOT NULL DEFAULT 'active'
                CHECK (status IN ('active', 'inactive'))
);

CREATE TABLE IF NOT EXISTS promotion (
    promo_id         INTEGER      PRIMARY KEY,
    name             VARCHAR(150) NOT NULL,
    discount_percent NUMERIC(5,2) NOT NULL
                     CHECK (discount_percent >= 0 AND discount_percent <= 100),
    start_date       DATE         NOT NULL,
    end_date         DATE         NOT NULL,
    CHECK (end_date >= start_date)
);

CREATE TABLE IF NOT EXISTS promotion_product (
    promo_id    INTEGER     NOT NULL REFERENCES promotion (promo_id),
    product_id  VARCHAR(10) NOT NULL REFERENCES product (product_id),
    PRIMARY KEY (promo_id, product_id)
);

CREATE TABLE IF NOT EXISTS customer (
    customer_id   VARCHAR(20)  PRIMARY KEY,
    home_store_id VARCHAR(10)  NOT NULL REFERENCES store (store_id),
    full_name     VARCHAR(100) NOT NULL,
    phone         VARCHAR(20),
    email         VARCHAR(100),
    loyalty_tier  VARCHAR(20)  NOT NULL DEFAULT 'standard'
                  CHECK (loyalty_tier IN ('standard', 'silver', 'gold'))
);

CREATE TABLE IF NOT EXISTS sales_order (
    order_id     UUID          PRIMARY KEY,
    store_id     VARCHAR(10)   NOT NULL REFERENCES store (store_id),
    customer_id  VARCHAR(20)   REFERENCES customer (customer_id),
    employee_id  VARCHAR(20)   NOT NULL REFERENCES employee (employee_id),
    order_date   TIMESTAMPTZ   NOT NULL DEFAULT now(),
    total_amount NUMERIC(14,0) NOT NULL DEFAULT 0 CHECK (total_amount >= 0),
    status       VARCHAR(20)   NOT NULL DEFAULT 'completed'
                 CHECK (status IN ('pending', 'completed', 'cancelled'))
);

CREATE TABLE IF NOT EXISTS order_item (
    order_id    UUID          NOT NULL REFERENCES sales_order (order_id) ON DELETE CASCADE,
    line_no     INTEGER       NOT NULL CHECK (line_no > 0),
    product_id  VARCHAR(10)   NOT NULL REFERENCES product (product_id),
    quantity    INTEGER       NOT NULL CHECK (quantity > 0),
    unit_price  NUMERIC(12,0) NOT NULL CHECK (unit_price >= 0),   -- giá tại thời điểm bán
    discount    NUMERIC(12,0) NOT NULL DEFAULT 0 CHECK (discount >= 0),
    PRIMARY KEY (order_id, line_no),
    CHECK (discount <= quantity * unit_price)
);

CREATE TABLE IF NOT EXISTS inventory (
    store_id      VARCHAR(10) NOT NULL REFERENCES store (store_id),
    product_id    VARCHAR(10) NOT NULL REFERENCES product (product_id),
    quantity      INTEGER     NOT NULL CHECK (quantity >= 0),
    reorder_level INTEGER     NOT NULL DEFAULT 10 CHECK (reorder_level >= 0),
    PRIMARY KEY (store_id, product_id)
);

CREATE TABLE IF NOT EXISTS purchase_order (
    po_id       UUID          PRIMARY KEY,
    store_id    VARCHAR(10)   NOT NULL REFERENCES store (store_id),
    supplier_id INTEGER       NOT NULL REFERENCES supplier (supplier_id),
    order_date  TIMESTAMPTZ   NOT NULL DEFAULT now(),
    status      VARCHAR(20)   NOT NULL DEFAULT 'draft'
                CHECK (status IN ('draft', 'ordered', 'received', 'cancelled')),
    total_cost  NUMERIC(14,0) NOT NULL DEFAULT 0 CHECK (total_cost >= 0)
);

CREATE TABLE IF NOT EXISTS stock_transfer (
    transfer_id   UUID        PRIMARY KEY,
    from_store_id VARCHAR(10) NOT NULL REFERENCES store (store_id),
    to_store_id   VARCHAR(10) NOT NULL REFERENCES store (store_id),
    product_id    VARCHAR(10) NOT NULL REFERENCES product (product_id),
    quantity      INTEGER     NOT NULL CHECK (quantity > 0),
    transfer_date TIMESTAMPTZ NOT NULL DEFAULT now(),
    status        VARCHAR(20) NOT NULL DEFAULT 'requested'
                  CHECK (status IN ('requested', 'in_transit', 'received', 'cancelled')),
    CHECK (from_store_id <> to_store_id)
);
