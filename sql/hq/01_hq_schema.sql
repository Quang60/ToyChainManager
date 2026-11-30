-- 01_hq_schema.sql : database hq - nơi GHI CHÍNH của danh mục
-- Gồm region, store và 5 bảng danh mục (category, supplier, product, promotion, promotion_product).
-- Định nghĩa các bảng này giống hệt bản sao ở chi nhánh (sql/branch/01_branch_schema.sql).
-- Không thêm cột/bảng/trigger ngoài thiết kế giữa kỳ.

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
    product_id  VARCHAR(10)   PRIMARY KEY,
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
