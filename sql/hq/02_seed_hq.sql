-- 02_seed_hq.sql : dữ liệu mẫu cho database hq
-- HQ chỉ giữ danh mục (nguồn gốc) + region/store; dữ liệu giao dịch nằm ở 4 chi nhánh.

\set ON_ERROR_STOP on

\ir ../common/02_catalog_seed.sql
