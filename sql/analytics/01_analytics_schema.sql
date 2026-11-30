-- 01_analytics_schema.sql : schema analytics trong database hq (kho báo cáo toàn chuỗi)
-- 6 bảng theo thiết kế giữa kỳ (mục 3.4). Khóa chính đủ để ETL dùng UPSERT ON CONFLICT.
-- Dòng dữ liệu do ETL (TV2) nạp; ở đây chỉ tạo cấu trúc.

\set ON_ERROR_STOP on

CREATE SCHEMA IF NOT EXISTS analytics;

CREATE TABLE IF NOT EXISTS analytics.fact_sales_order (
    region_id    VARCHAR(10)   NOT NULL,
    order_id     UUID          NOT NULL,
    store_id     VARCHAR(10)   NOT NULL,
    customer_id  VARCHAR(20),
    employee_id  VARCHAR(20),
    order_date   TIMESTAMPTZ   NOT NULL,
    total_amount NUMERIC(14,0) NOT NULL,
    status       VARCHAR(20)   NOT NULL,
    loaded_at    TIMESTAMPTZ   NOT NULL DEFAULT now(),
    PRIMARY KEY (region_id, order_id)
);

CREATE TABLE IF NOT EXISTS analytics.fact_sales_item (
    region_id   VARCHAR(10)   NOT NULL,
    order_id    UUID          NOT NULL,
    line_no     INTEGER       NOT NULL,
    product_id  VARCHAR(10)   NOT NULL,
    quantity    INTEGER       NOT NULL,
    unit_price  NUMERIC(12,0) NOT NULL,
    discount    NUMERIC(12,0) NOT NULL DEFAULT 0,
    PRIMARY KEY (region_id, order_id, line_no),
    FOREIGN KEY (region_id, order_id)
        REFERENCES analytics.fact_sales_order (region_id, order_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS analytics.inventory_snapshot (
    region_id     VARCHAR(10) NOT NULL,
    product_id    VARCHAR(10) NOT NULL,
    snapshot_at   TIMESTAMPTZ NOT NULL,
    quantity      INTEGER     NOT NULL,
    reorder_level INTEGER     NOT NULL,
    PRIMARY KEY (region_id, product_id, snapshot_at)
);

CREATE TABLE IF NOT EXISTS analytics.dim_product_enrichment (
    product_id   VARCHAR(10)  PRIMARY KEY,
    product_name VARCHAR(150),
    toy_type     VARCHAR(50),
    min_age      INTEGER,
    tags         TEXT[],
    media_count  INTEGER      NOT NULL DEFAULT 0,
    avg_rating   NUMERIC(3,2),
    review_count INTEGER      NOT NULL DEFAULT 0,
    updated_at   TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS analytics.etl_run (
    run_id      BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    source      VARCHAR(40) NOT NULL,          -- DONG|TAY|NAM|BAC|MONGO|catalog_sync:DONG ...
    started_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    finished_at TIMESTAMPTZ,
    status      VARCHAR(10) NOT NULL DEFAULT 'running'
                CHECK (status IN ('running', 'success', 'failed')),
    rows_loaded INTEGER     NOT NULL DEFAULT 0,
    error       TEXT
);

CREATE TABLE IF NOT EXISTS analytics.etl_checkpoint (
    source          VARCHAR(40) PRIMARY KEY,
    last_updated_at TIMESTAMPTZ NOT NULL
);
